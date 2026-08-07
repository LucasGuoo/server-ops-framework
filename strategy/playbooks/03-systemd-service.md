# 策略：systemd 服务（长驻二进制 / 官方包）

> 适用：内网穿透 / 隧道、探针、代理、其他长驻二进制服务。
> 优点：常驻且开机自启，官方维护最稳，systemd 统一管理与日志。
> 前提：已过 `../README.md` 选型判断 + `05-deploy-review.md` 部署审查。

## 标准流程

```bash
# 部署前：打快照（新项目必须）

# 1. 按官方方式安装二进制到 /usr/local/<name>

# 2. 配置文件先备份再改
cp /etc/<name>/config.toml /etc/<name>/config.toml.bak

# 3. 写 unit：/etc/systemd/system/<name>.service
```

```ini
[Unit]
Description=<name>
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
ExecStart=/usr/local/<name>/<binary> -c /etc/<name>/config.toml
Restart=always
RestartSec=3
User=<非 root 用户，能不用 root 就不用>
# 最小权限加固
NoNewPrivileges=true
PrivateTmp=true
ProtectSystem=strict
ProtectHome=true
ReadWritePaths=/var/lib/<name>

[Install]
WantedBy=multi-user.target
```

```bash
# 4. 启用并启动
systemctl daemon-reload
systemctl enable --now <name>
systemctl status <name>

# 5. 验证
journalctl -u <name> -n 50 --no-pager
ss -lntp | grep <port>

# 6. reboot 验证自恢复
reboot
# 重连后：
systemctl is-active <name> && systemctl is-enabled <name>

# 7. 同步文档：projects/<name>.md + projects/README.md + network/README.md
```

## 回滚

- `systemctl disable --now <name>`，恢复配置备份，装回旧版本二进制
- 兜底：回滚系统快照

## 注意事项

- **配置先备份**再改（`cp x x.bak`），改完 `systemctl restart` 前先跑一次配置校验（多数程序有 `-t` / `verify` 子命令）
- **监听地址按暴露级别控制**：L3 项目监听 `127.0.0.1` 或内网 IP，别 `0.0.0.0` 裸奔（见 `05-deploy-review.md`）
- **能不用 root 就不用**：建专用系统用户，unit 里指定 `User=`
- 密钥 / token 放独立配置文件，`chmod 600`，owner 设为服务运行用户
- 用户级服务（`systemctl --user`）需要 `loginctl enable-linger <user>` 才能开机自启，否则 reboot 后不起
