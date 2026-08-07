# 策略：nginx 静态站点托管

> 适用：静态页面 / 落地页、文档站、大屏、前端构建产物。
> 优点：零依赖、性能最好、更新 = 替换文件。
> 前提：已过 `../README.md` 选型判断 + **`05-deploy-review.md` 部署审查（定暴露级别）**。
> 建议：首次按本文走通后，把实际命令沉淀成 `runbooks/nginx-add-site.md`（复制 `runbooks/_TEMPLATE.md`），后续加站点直接照手册执行。

## 站点区分方式：先选一种

| 方式 | 条件 | 做法 |
|---|---|---|
| **按域名** | 有域名（推荐） | 一个 80/443 入口，靠 `server_name` 分流，配 TLS |
| **按端口** | 无域名，Host 头都是 IP，`server_name` 无法区分 | 每站一个端口 |
| **按路径** | 有域名但不想加子域 | 同 server 下 `location /<app>/`，注意前端 base path |

下文以**按端口**为例（无域名场景最常见）。有域名时把 `listen <port>` 换成 `listen 443 ssl` + `server_name <域名>` 即可。

## 端口分配规则

- 80 / 443 留给主入口
- 其他静态站统一走 **8080–8099**，新站从 8080 起顺序分配，避免与未来的数据库 / 隧道端口冲突
- 分配后同步更新 `network/README.md` 端口表和 `projects/README.md`

## server block 模板

`/etc/nginx/conf.d/<项目名>.conf`：

```nginx
server {
    listen 8080;               # 唯一变化：端口
    server_name _;             # 无域名统一用 _

    root /var/www/<项目名>;
    index index.html;

    # 静态资源缓存（带 hash 的构建产物可放长；html 不缓存）
    location ~* \.(css|js|png|jpg|jpeg|gif|svg|ico|woff2?)$ {
        expires 7d;
        add_header Cache-Control "public";
    }
    location ~* \.html$ {
        add_header Cache-Control "no-cache";
    }

    location / {
        try_files $uri $uri/ =404;
        # 单页应用改为：try_files $uri $uri/ /index.html;
    }

    # 基础安全头
    add_header X-Content-Type-Options nosniff;
    add_header X-Frame-Options SAMEORIGIN;
}
```

L2 项目加认证见 `05-deploy-review.md` 的 basic auth 示例。注意 L2 有两个子形态：

- **L2-auth**：nginx basic auth（适合有人值守、需要密码门的场景）
- **L2-net**：仅靠防火墙限源 IP、应用层零认证（适合无人值守 kiosk / 固定出口 IP 的内部大屏）

选 L2-net 时**必须写一篇 ADR** 说明为什么不加应用层认证。

## 部署流程

```bash
# 部署前：打快照（新项目必须）

# 1. 建站点目录
mkdir -p /var/www/<项目名>

# 2. 传文件（构建产物）
rsync -av --delete ./dist/ /var/www/<项目名>/

# 3. 写 conf
vim /etc/nginx/conf.d/<项目名>.conf

# 4. 校验 + 重载（nginx -t 必须通过再 reload）
nginx -t && systemctl reload nginx

# 5. 本机验证
curl -fsS http://127.0.0.1:<端口>/ -o /dev/null -w "%{http_code}\n"

# 6. 防火墙按暴露级别放行（L1 放行公网 / L2 放行公网+限源 / L3 不放行）

# 7. 同步文档：projects/README.md + network/README.md
```

## 回滚

- 配置问题：恢复 `.bak` 或直接删掉 conf → `nginx -t && systemctl reload nginx`
- 内容问题：替换回上一版站点文件（发布前先 `cp -r /var/www/<项目名> /var/www/<项目名>.bak.<日期>`）
- 兜底：回滚系统快照

## 安全注意

- `autoindex off`（nginx 默认关闭，保持默认，别手贱打开）
- 站点文件权限 `root:root`，目录 755 / 文件 644；静态站只读，不给 nginx worker 写权限
- 部署前扫硬编码密钥：`grep -rIiE "(api[_-]?key|secret|token|password)" /var/www/<项目名>`
  （前端构建产物最容易把后端密钥打进 bundle）
- 端口下线后及时在防火墙移除规则
- **每个站点部署前必须过 `05-deploy-review.md`，不能一律公网直开**
