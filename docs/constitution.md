# Constitution — 运维硬约束

> 本文件是不可推翻的护栏。除非显式走 ADR 流程推翻，否则**任何操作不得违反**。
> 违反任一条，AI 必须停下并报告，不得「先做了再说」。

## 1. 系统级不可逆操作（绝对禁止，除非人明确授权）

1. 禁止修改 `/etc/fstab`；挂载磁盘前先 `blkid` 确认 UUID 并备份原文件
2. 禁止 `fdisk`/`parted`/`mkfs`/`resize2fs`/`lvm` 等磁盘分区、格式化、扩容命令
3. 禁止 `grub-install`/`grub2-mkconfig`/`update-grub`，禁止改 `/etc/default/grub`
4. 禁止删除 `/boot`、`/usr`、`/lib`、`/etc` 下任何文件
5. 禁止 `apt autoremove`/`apt purge`/`yum remove`/`dnf remove`（连带卸载不可控）

## 2. 操作纪律

6. 改任何配置前先备份（`cp xxx xxx.bak`）
7. 一次一步，每步汇报，人确认后再继续
8. 系统层变更前提醒人先打快照
9. 完成后必须 `reboot` 验证系统能自恢复
10. AI 动服务器前必须先读本仓库（见 `AGENTS.md` Entry Protocol）

## 3. 文档纪律（防漂移）

11. 动服务器 → 必查并同步 T2 文档（`ASSET.md` / `projects/*` / `network/` / `data/` / `integrations/`），刷新 `last-verified`
12. 引入外部依赖 / 账号 / 密钥 → 在 `integrations/` 建契约
13. 推翻架构 / 安全决策 → 新 ADR 标记旧篇 `Superseded`，旧篇正文不改
14. 增删任何文档 → 必须更新对应域 `README.md` 索引
15. 事故 24h 内补 `incidents/`；任何「动过服务器」的操作必留 `changes/`

## 4. 安全

16. 密钥 / `.env` 一律不进 Git；文档只记录变量名与获取方式
17. 公网暴露服务必须过 `strategy/playbooks/05-deploy-review.md` 审查

## 修订

本文件属治理层，修订需在 `strategy/adr/` 留一篇 ADR 说明理由，并在下表登记。

| 日期 | 修订内容 | 关联 ADR |
|---|---|---|
| — | 初始版本 | — |
