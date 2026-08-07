# 红线摘要（Red Lines）

> 给 agent 的速查版硬约束。完整版见 `../constitution.md`。违反任一条立即停下报告。

1. **动系统层高危命令（fstab / 分区 / grub / 删系统目录 / 卸载包）→ 一律停下问人**
2. **动服务器 → 同步 T2 文档并刷新 `last-verified`**
3. **引入外部依赖 / 账号 / 密钥 → 在 `integrations/` 建契约**
4. **推翻决策 → 新 ADR 标记旧篇 `Superseded`，旧篇正文不改**
5. **增删文档 → 必须更新对应域 `README.md` 索引**
6. **事故 24h 内补 `incidents/`；动过服务器必留 `changes/`**
7. **密钥 / `.env` 不进 Git**，文档只写变量名与获取方式
8. **公网暴露 → 过 `strategy/playbooks/05-deploy-review.md` 审查**
