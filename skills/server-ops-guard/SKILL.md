---
name: server-ops-guard
description: 单服务器运维档案的护栏与文档同步 skill。当 AI 要操作 server-ops 仓库对应的服务器（部署、改配置、改端口、加依赖、动账号密钥、备份恢复），或要修改本仓库 T2 文档（ASSET / projects / network / data / integrations）时使用。触发词：部署、动服务器、改配置、加项目、加依赖、接外部服务、备份、恢复、端口、防火墙、暴露、更新项目文档、快照。
---

# server-ops-guard

运维护栏 + 文档同步守卫。确保「动服务器」与「改文档」成对发生，防止文档漂移。

## Announce

开始任何动作前先说一句，让 skill 生效可观测：

> Using server-ops framework to \<purpose\>

## 入口协议（必须执行）

1. 读 `AGENTS.md` → `docs/constitution.md` → `docs/doc-lifecycle.md`
2. 按任务类型读对应域 `README.md`（见 `AGENTS.md` Entry Protocol）
3. 检查相关 T2 事实的 `last-verified`：超过 30 天的不要直接信任，先跑验证命令

## 守卫逻辑

### 动服务器前

- [ ] 已按 Entry Protocol 读过仓库？
- [ ] 命令是否命中 `constitution.md` 第 1 节禁止项（fstab / 分区 / grub / 删系统目录 / 卸载包）？命中则**停下问人**
- [ ] 系统层变更是否已提醒人打快照？
- [ ] 涉及公网暴露？→ 先过 `strategy/playbooks/05-deploy-review.md` 审查清单
- [ ] 改配置前是否已备份（`cp x x.bak`）？

### 执行中

- [ ] 一次一步，每步汇报，等人确认
- [ ] 配置类变更先 validate 再 reload（如 `nginx -t && systemctl reload nginx`）

### 动服务器后（强制）

- [ ] 功能验证通过
- [ ] `reboot` 验证自恢复（部署类必做）
- [ ] 同步对应 T2 文档，把「结论」写成「验证命令 + last-verified」
- [ ] `last-verified` 刷新为当天
- [ ] `changes/` 留痕（复制 `changes/template.md`）
- [ ] 更新 `projects/README.md` 总览（若涉及项目）
- [ ] 更新 `network/README.md` 端口与防火墙表（若涉及端口）
- [ ] 登记 `data/README.md`（若产生了「重置会丢」的数据）

### 引入外部依赖 / 账号 / 密钥

- [ ] 先在 `integrations/` 建契约（T2，带 last-verified），再动手
- [ ] 密钥不进 Git，文档只记变量名与获取方式
- [ ] 提交前自查：`git grep -inE "(api[_-]?key|secret|token|password)\s*[:=]\s*\S"`

### 推翻决策

- [ ] 在 `strategy/adr/` 追加新 ADR（复制 `_TEMPLATE.md`）
- [ ] 旧 ADR 状态翻 `Superseded by ADR-XXX`，**正文不改**
- [ ] 更新 `strategy/README.md` 与 `strategy/adr/README.md` 的索引表

### 事故

- [ ] 24h 内补 `incidents/<YYYY-MM-DD>-<slug>.md`（复制 `_TEMPLATE.md`）
- [ ] T0 冻结：**写完不再修改**
- [ ] 教训落到护栏：需要时修订 `docs/constitution.md` 或新增 runbook

## 反漂移提醒

接手任务时扫一遍相关 T2 文档，对 `last-verified` 超过 30 天的事实提示：

> \<事实\> 已 N 天未核对，建议运行其验证命令再决策。

不直接信任旧值。整机核对可跑 `scripts/verify-ops.sh`。

## 反面清单（不要做）

- 不要在文档里写密钥、密码、token 的真实值
- 不要在多处复述同一个事实——单一权威位置，其他地方只能链接
- 不要修改 T0 层（`incidents/`、`changes/archive/`）
- 不要只写「结论」不写「验证命令」——那是漂移的源头
- 不要在没打快照的情况下做系统层高危操作
