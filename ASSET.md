# 资产卡：\<服务器名称\>

> T2 镜像层。本卡是**机器全貌的单一权威位置**。项目状态、事故等不在此复述，只链接。
> 动过机器（换 IP / 改账号 / 重装重置）后必须同步此处并刷新 `last-verified`。

## 机器信息

| 项 | 值 | 验证命令 | last-verified |
|---|---|---|---|
| 云厂商 / 区域 | \<厂商\> / \<region\> | 控制台 | 待验证 |
| 产品类型 | \<云主机 / 物理机 / 虚拟机\> | 控制台 | 待验证 |
| 规格 | \<xC / xG\> | `nproc && free -h` | 待验证 |
| 系统盘 | \<xxG\> | `df -h /` | 待验证 |
| 公网 IP | \<公网 IP\> | `curl -s ifconfig.me` | 待验证 |
| 内网 IP | \<内网 IP\> | `hostname -I` | 待验证 |
| SSH 别名（本机） | \<alias\>（\<user\>，\<密钥类型\>） | `ssh <alias> echo ok` | 待验证 |
| 系统 | \<发行版 + 版本\> | `cat /etc/os-release` | 待验证 |
| 实例 ID | \<实例 ID\> | 控制台 | 待验证 |
| 镜像预装 | \<预装的服务，无则填「无」\> | `ss -lntp` | 待验证 |

## 账号体系

| 用户 | UID | 权限 | 说明 |
|---|---|---|---|
| root | 0 | 超级用户 | \<是否允许直接 SSH 登录\> |
| \<普通用户\> | \<uid\> | \<sudo 策略\> | \<用途\> |

## 外部账号 / 密钥

> 完整清单与密钥位置见 `integrations/README.md`（T2）。此处只列最关键的入口凭据引用。

| 用途 | 账号 | 凭据位置（**不写真实值**） |
|---|---|---|
| \<服务器访问代码托管\> | \<account\> | `~/.ssh/<keyfile>` |
| \<本机访问服务器\> | \<account\> | 本机 `~/.ssh/<keyfile>` |

## 部署的项目

> **单一权威位置见 `projects/README.md`**，本卡不复述项目状态。

- 当前项目清单：[`projects/README.md`](./projects/README.md)
- 部署方式策略：[`strategy/README.md`](./strategy/README.md)

## 快照状态

- 最近快照：\<日期 / 待确认\>
- 快照策略：**部署新项目前必打一次**；日常操作不用打
- 操作留痕：[`changes/`](./changes/README.md)

## 历史事故

> **单一权威位置见 `incidents/`**（T0 冻结）。

- 事故清单：[`incidents/README.md`](./incidents/README.md)
- 最近：\<无 / 日期 + 一句话\>
