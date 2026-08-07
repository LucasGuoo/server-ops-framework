# Baseline — 系统环境与基础运行时

> T1 机会式层。记录服务器的系统版本、全局运行时（容器 / 语言 / 包管理）、全局配置。
> 原则：**只记录「重建这台机器需要的」**，不记项目级依赖（那在 `projects/<name>.md`）。

## 系统信息

| 项 | 值 | 验证命令 |
|---|---|---|
| OS | \<发行版 + 版本\> | `cat /etc/os-release \| grep PRETTY_NAME` |
| 内核 | 待补充 | `uname -r` |
| 包管理器 | \<apt / dnf / yum / apk\> | — |
| 时区 | 待补充 | `timedatectl \| grep "Time zone"` |

## 基础运行时

| 运行时 | 版本 | 安装方式 | 验证命令 | last-verified |
|---|---|---|---|---|
| docker | 待补充 | \<系统包 / 官方脚本\> | `docker --version` | 待验证 |
| docker compose | 待补充 | plugin | `docker compose version` | 待验证 |
| node | 待补充 | 待补充 | `node --version` | 待验证 |
| python3 | 待补充 | 系统 | `python3 --version` | 待验证 |
| nginx | 待补充 | 系统包 | `nginx -v` | 待验证 |

> 没装的运行时直接删行，别留「未安装」占位。

## 全局配置

| 配置 | 说明 | 位置 |
|---|---|---|
| SSH 客户端配置 | 服务器出站访问代码托管所用密钥 | `~/.ssh/config` |
| sudoers | \<提权策略\> | `/etc/sudoers.d/` |
| 防火墙 | \<云控制台 / firewalld / ufw / iptables\> | 见 `network/README.md` |

## 使用说明

- 新增全局运行时 → 补上表 + 验证命令 + `last-verified`
- 本域随系统演进，**用到发现不对才改**，不强制每次同步
- 某运行时细节多且跨多项目共享时，才复制 `_TEMPLATE.md` 单建文件
