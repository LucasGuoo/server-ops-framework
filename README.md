**中文** · [English](README.en.md) · [MIT 许可证](LICENSE)

# Server Ops Framework

几个月后再接手一台服务器，哪些服务还在运行？哪个端口对外开放？上次备份放在哪里？

用一个 Git 仓库记录一台 Linux 服务器。把配置、核验命令和上次确认的日期放在一起，方便自己或接手的人重新检查。

## 先在本地试用

1. 下载本仓库的 ZIP 并解压。在根目录运行 `python3 scripts/validate-ops.py`（Windows 可用 `py -X utf8 scripts/validate-ops.py`）。空白模板会提示尚未填写的占位符。
2. 选一个服务，对照[项目模板](projects/_TEMPLATE.md)、[网络清单](ops/network.json)和[恢复手册](runbooks/_TEMPLATE.md)，看看能否从服务名找到端口和恢复步骤。
3. 正式使用时，按[初始化清单](SETUP.md)创建独立的私有副本。真实资产信息留在私有仓库，密钥只记录获取方式。

本地检查只验证档案内容。要核对实际状态，请先读 [AGENTS.md](AGENTS.md) 和[运维约束](docs/constitution.md)，经授权后在目标机器上运行[核验脚本](scripts/verify-ops.sh)。只为已核实的内容更新 `last-verified`。

## 用一条记录试试校验

在刚解压的空白副本里，把下面的内容放进 [ops/projects.json](ops/projects.json)。虚构的日报服务 `digest` 还在计划中，所以核验时间留空。

```json
{
  "version": 1,
  "projects": [
    {"id": "digest", "status": "planned", "last_verified": null}
  ]
}
```

运行上面的检查，最后一行应为 `ops validation passed`。在数组里再加一条相同记录，重新检查会看到 `duplicate digest`。这一步能发现重复登记。要判断日报今天有没有跑，还得去看实际的调度记录。

[其他字段示例](ops/README.md) · [项目清单](projects/README.md)

## 这个仓库是什么

围绕**单台服务器**的全生命周期运维档案，覆盖 8 个域：

| 域 | 目录 | 层 | 看什么 |
|---|---|---|---|
| 资产 | `ASSET.md` | T2 | 机器全貌（IP / 规格 / 账号） |
| 系统环境 | `baseline/` | T1 | OS 版本 / 容器 / 语言运行时等基础运行时 |
| 项目 | `projects/` | T2 | 部署的项目清单与详情 |
| 外部集成 | `integrations/` | T2 | 代码托管 / 云厂商 / 域名 / 证书 / 第三方 API |
| 网络 | `network/` | T2 | 端口 / 防火墙 / 域名 / 暴露面 |
| 数据 | `data/` | T2 | 数据位置 / 备份 / 恢复 |
| 事故 | `incidents/` | T0 | 故障记录（冻结不可改） |
| 策略 | `strategy/` | T1/T3 | 部署方式 SOP + ADR 决策 |

本仓库**不生成服务器**（非 IaC），只记录与验证服务器的真实状态。多台机器 = 多个仓库副本。

## 入口（agent / 人）

1. `AGENTS.md` — agent 入口协议（单一真相源）
2. `docs/constitution.md` — 不可违反的硬约束
3. `docs/doc-lifecycle.md` — 文档分层（T0~T3）与防漂移规则

## 目录结构

```
server-ops/
├── README.md              # 本文件：导览 + 护栏
├── SETUP.md               # 模板初始化清单（用完可删）
├── AGENTS.md              # agent 入口协议（单一真相源）
├── ASSET.md               # 资产卡：机器全貌（T2）
├── docs/
│   ├── constitution.md    # 硬约束（护栏 + 铁律）
│   ├── doc-lifecycle.md   # 文档分层 + 同步规则（防漂移核心）
│   └── rules/README.md    # 红线速查（agent 用）
├── baseline/              # 系统环境与基础运行时（T1）
├── projects/              # 项目清单与详情（T2）
│   ├── README.md          #   总览表（唯一项目清单）
│   └── _TEMPLATE.md
├── integrations/          # 外部集成与账号（T2）
├── network/               # 端口 / 防火墙 / 域名（T2）
├── data/                  # 数据资产 / 备份 / 恢复（T2）
├── strategy/
│   ├── README.md          #   部署方式选型矩阵
│   ├── playbooks/         #   部署方式 SOP（T1）
│   └── adr/               #   架构 / 安全决策留痕（T3，追加式）
├── incidents/             # 事故记录（T0 冻结）
├── runbooks/              # 可复用操作手册 SOP（T1）
├── changes/               # 变更留痕
├── skills/                # agent 护栏 skill
│   └── server-ops-guard/SKILL.md
├── ops/
│   ├── README.md           # 结构化事实的格式和使用说明
│   ├── projects.json      # 项目机器事实的校验源
│   └── network.json       # 网络机器事实的校验源
└── scripts/
    ├── verify-ops.sh      # T2 验证命令汇总（在被运维的服务器上跑）
    └── validate-ops.py    # 仓库内容校验（本地 / CI 跑）
```

## 运维规矩（精简版）

1. **部署新项目前，打一次快照**（日常操作不用打，别过度）
2. **项目文档先行**：上线前先按 `projects/_TEMPLATE.md` 建文档
3. **AI 操作带护栏**：动服务器前先读本仓库（`AGENTS.md`）
4. **部署完必 reboot 验证**，确认自恢复再收工
5. **事故 24h 内补 `incidents/`；任何动过服务器的操作留 `changes/`**
6. **动服务器 → 同步 T2 文档并刷新 `last-verified`**（防漂移核心）

## 自动校验

`python3 scripts/validate-ops.py` 检查结构化事实、重复端口、日期格式、Markdown 链接和疑似凭据；
GitHub Actions 会在 push / pull request 时自动执行。它只检查仓库内容，不代替在目标服务器上运行 `scripts/verify-ops.sh`。

`ops/projects.json` 与 `ops/network.json` 是项目和网络机器事实的机器校验源；Markdown 文档用于解释背景、步骤、决策和恢复方式。

## AI 操作护栏（粘贴给任何 AI 再派任务）

```
你是服务器运维助手，操作对象是一台生产 Linux 服务器（具备 root 权限）。
操作前必须先阅读本仓库 AGENTS.md、docs/constitution.md、projects/README.md，了解环境全貌。
【硬性安全规则，违反任何一条立即停下并报告】：
1. 禁止修改 /etc/fstab；挂载磁盘前先 blkid 确认 UUID 并备份原文件
2. 禁止 fdisk/parted/mkfs/resize2fs/lvm 等磁盘分区、格式化、扩容命令
3. 禁止 grub-install/grub2-mkconfig/update-grub，禁止改 /etc/default/grub
4. 禁止删除 /boot、/usr、/lib、/etc 下任何文件
5. 禁止 apt autoremove/apt purge/yum remove/dnf remove
6. 改任何配置前先备份（cp xxx xxx.bak）
7. 一次一步，每步汇报，我确认后再继续
8. 系统层变更前提醒我先打快照
9. 完成后必须 reboot 验证系统能自恢复
```

## 快速导航

- 项目总览：`projects/README.md`
- 部署策略：`strategy/README.md`
- 网络暴露面：`network/README.md`
- 外部集成：`integrations/README.md`
- 数据备份：`data/README.md`
- 事故记录：`incidents/README.md`
- 防漂移机制：`docs/doc-lifecycle.md`
