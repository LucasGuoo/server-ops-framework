# 文档生命周期管理

> 核心立场：**能交给命令验证的，不靠散文同步**。防漂移的手段是「减少需同步的文档量」，而非「加更多同步要求」。

## 分层模型（Tier）

| Tier | 内容 | 维护力度 | 能否改 |
|---|---|---|---|
| **T0 冻结** | `incidents/`、`changes/archive/` | 写完即封存，历史事实 | **禁止修改** |
| **T1 机会式** | `strategy/playbooks/`、`runbooks/`、`baseline/` | 用到发现不对才改，不强制 | 可改 |
| **T2 镜像层** | `ASSET.md`、`projects/*`、`network/`、`data/`、`integrations/` | **动服务器必同步**，带 `last-verified` | 必须随现实更新 |
| **T3 决策层** | `strategy/adr/` | 追加新 ADR，旧篇只翻 `status` | 旧篇正文不改，只翻状态 |

### 为什么这么分

- 这里的「代码」= 服务器状态，文档是它的镜像。**T2 是唯一会随服务器改变而失真的层，也是唯一强制同步点。**
- 给每类文档都加同步义务，会让 agent 每次变更背负「更新四处散文」的负担——那恰恰是漂移高发区。把强制同步压到 T2，义务与风险同步下降。
- T0 反过来要**禁止改**：事故 / 归档变更被后人「优化」过就失去留痕价值。

## 同步触发矩阵

| 动作 | 触发 |
|---|---|
| 动服务器（装 / 卸 / 改配置 / 改端口） | 同步对应 T2 文档 + 刷新 `last-verified` |
| 引入外部依赖 / 账号 / 密钥 | `integrations/` 建契约（T2） |
| 架构 / 安全决策 | 新 `strategy/adr/`（T3） |
| 推翻旧决策 | 新 ADR + 旧 ADR `status: Superseded`（正文不改） |
| 事故 | `incidents/`（T0）24h 内 |
| 任何动过服务器的操作 | `changes/`（留痕） |
| 某操作做了第二次且步骤易忘 | 提炼成 `runbooks/`（T1） |

## `last-verified` 规范（仅 T2）

- 每条「事实」在文档中以表格呈现：`| 事实 | 当前值 | 验证命令 | last-verified |`
- 动过对应服务器事实后，刷新 `last-verified` 为当天日期。
- agent 接手时，对超过 30 天未验证的 T2 事实应提示「已 X 天未核对，建议运行验证命令」，不直接信任旧值。

## 单一权威位置

每个事实只有一个权威位置，其他地方只能**链接**不能**复述**：

| 事实类型 | 权威位置 |
|---|---|
| 机器本身（IP / 规格 / 账号 / 快照） | `ASSET.md` |
| 项目状态清单 | `projects/README.md` |
| 项目细节 | `projects/<name>.md` |
| 端口 / 防火墙 / 域名 / 暴露面 | `network/README.md` |
| 外部账号 / 密钥 / 集成 | `integrations/README.md` |
| 数据位置 / 备份 / 恢复 | `data/README.md` |
| 系统环境 / 基础运行时 | `baseline/README.md` |
| 决策理由 | `strategy/adr/` |
| 事故 | `incidents/` |

## 防漂移三道闸

1. **闸 1（最重要）**：T2 文档写「验证命令」而非「结论」——任何 agent 能自己核对。
2. **闸 2**：`last-verified` 时间戳，仅 T2，让不确定性可见。
3. **闸 3**：`scripts/verify-ops.sh` 汇总所有 T2 验证命令，跑一遍输出实际值供比对。

> 纪律不依赖 LLM 自觉：`docs/rules/` 红线摘要 + `AGENTS.md` 入口协议强制读取 + `skills/` 护栏 skill 三重兜底。
