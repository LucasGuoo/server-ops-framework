# 策略：容器化部署（docker-compose）

> 适用：常驻 API / Web 服务、数据库 / 缓存、监控 Exporter。
> 优点：依赖隔离、镜像 tag 可回滚、重启自恢复。
> 前提：已过 `../README.md` 选型判断 + `05-deploy-review.md` 部署审查。

## 标准流程

```bash
# 部署前：打快照（新项目必须）

# 1. 建目录
mkdir -p /opt/projects/<name> && cd /opt/projects/<name>

# 2. clone
git clone git@<host>:<owner>/<repo>.git .

# 3. 配置 .env（从密钥库获取，不放仓库）
cp .env.example .env && vi .env
chmod 600 .env

# 4. 启动
docker compose up -d

# 5. 验证
docker compose ps
curl -fsS http://127.0.0.1:<port>/health

# 6. reboot 验证自恢复
reboot
# 重连后：
docker compose ps

# 7. 同步文档：projects/<name>.md + projects/README.md + network/README.md + data/README.md
```

## 回滚

- 应用回滚：切回旧镜像 tag → `docker compose up -d`
- 配置回滚：恢复 `.env.bak` / `docker-compose.yml.bak` → 重启
- 兜底：回滚系统快照

## 注意事项

- **数据卷必须挂载**（`volumes:`），否则容器删除数据全丢；挂载路径登记到 `data/README.md`
- 常驻服务加 `restart: unless-stopped`，否则重启不自恢复
- 端口映射按暴露级别控制：L3 项目绑 `127.0.0.1:<port>:<port>` 或内网 IP，别 `0.0.0.0` 裸奔
- 注意 docker 会绕过部分本机防火墙（直接写 iptables NAT 链）；云控制台安全组不受影响，但依赖本机 firewalld/ufw 时要单独验证
- 资源大户加 `mem_limit` / `cpus`，避免拖垮整机
