# AGENTS.md — 单服务器运维档案（server-ops）

> **本仓库 = 一台服务器**，采用「文档即镜像」模式：服务器是真相，文档是它的可验证镜像。
> 任何 AI agent 操作本仓库或这台服务器前，**必须**按本文件入口协议执行。

## 这是什么

围绕**单台服务器**的全生命周期运维档案，覆盖资产、系统环境、项目、外部集成、网络、数据、事故、策略 8 个域。
本仓库**不生成服务器**（非 IaC），只记录与验证服务器真实状态。

## Entry Protocol（按顺序执行）

1. 读 `README.md` — 导览与护栏
2. 读 `docs/constitution.md` — 不可违反的硬约束
3. 读 `docs/doc-lifecycle.md` — 文档分层与同步规则（防漂移核心）
4. 按任务类型读对应域的 `README.md`：
   - 动服务器 / 部署 → `projects/README.md` + 对应 `projects/<name>.md`
   - 动网络 / 端口 / 防火墙 → `network/README.md`
   - 动外部账号 / 密钥 / 依赖 → `integrations/README.md`
   - 动备份 / 数据 → `data/README.md`
   - 动系统运行时 → `baseline/README.md`

> 本会话已读过则跳过对应文件，但**每次动服务器前必须重新确认 T2 文档的 `last-verified`**。

## Announce 约定

开始任何项目动作前，先说一句话让 skill 生效**可观测**：

> Using server-ops framework to \<purpose\>

例如：`Using server-ops framework to deploy <project> and sync its project doc.`

## 铁律速记（完整版见 docs/constitution.md）

- 动服务器前先读仓库；AI 操作必须带护栏
- 动 T2 文档（服务器状态镜像）→ 必须同步更新并刷新 `last-verified`
- 事故 24h 内补 `incidents/`；变更必留 `changes/`
- 单一事实单一权威位置，其他地方只能链接不能复述
- 密钥 / `.env` 不进 Git，文档只写变量名与获取方式
