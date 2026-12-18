# SETUP — 模板初始化清单

> 本文件仅用于把模板变成一个真实服务器的档案。**初始化完成后可以删除本文件。**
> 原则：一台服务器一个仓库副本。多台机器不要塞进同一个仓库。

## 1. 建仓

下载公开模板的 ZIP，解压到新目录。确认目录中没有已有的 Git 历史，再在该目录运行 `git init`。需要同步时，只关联自己的私有远程仓库，提交前用 `git remote -v` 检查目标。

## 2. 填资产卡（必做，第一件事）

编辑 `ASSET.md`，把所有 `<...>` 占位符换成真实值，并把 `last-verified` 填成实际完成核验的日期。
真实值来源：云厂商控制台 + 在服务器上跑 `bash scripts/verify-ops.sh`。

> 注意：`ASSET.md` 会包含 IP、实例 ID 等信息。若仓库要公开，请先确认这些信息的敏感度。
> **任何情况下都不要把密钥、密码、token 的真实值写进任何文档。**

## 3. 逐域填充（按优先级）

| 顺序 | 文件 | 做什么 |
|---|---|---|
| 1 | `baseline/README.md` | 跑 `verify-ops.sh`，把 OS / 运行时版本填进表 |
| 2 | `network/README.md` | 跑 `ss -lntp`，登记全部监听端口 + 控制台防火墙规则 |
| 3 | `projects/README.md` | 清点机器上已跑的项目，每个项目复制 `_TEMPLATE.md` 建详情文档 |
| 4 | `integrations/README.md` | 登记代码托管账号、云厂商、域名证书、第三方 API |
| 5 | `data/README.md` | 登记「重置会丢」的数据与备份方式（最容易漏，最致命） |

## 4. 定制护栏

`docs/constitution.md` 第 1 节的禁止项按发行版调整（`apt` 系 vs `yum`/`dnf` 系）。
`README.md` 末尾的「AI 操作护栏」段落同步调整后，作为 prompt 前缀发给任何 AI。

## 5. 打基线快照

在控制台打一个「出厂快照」，把日期记进 `ASSET.md` 的「快照状态」。
这是后续所有高危操作的兜底。

## 6. 收尾

- [ ] `ASSET.md` 无 `<...>` 残留
- [ ] 五个 T2 域 README 已填，`last-verified` 为当天
- [ ] 已打出厂快照并记录
- [ ] `git log` 中无密钥（`git grep -iE "(api[_-]?key|secret|token|password)\s*[:=]"` 无真实值命中）
- [ ] 删除本文件 `SETUP.md`
