# 机器可读事实

这里保存项目和网络事实的结构化版本，供脚本和 CI 校验。

- `projects.json`：项目 ID、部署状态和最近核验日期
- `network.json`：监听端口、暴露级别和最近核验日期

Markdown 文档仍负责背景、操作步骤、验证命令、恢复方式和决策说明；新增或变更项目、端口时，同时更新对应 JSON 与 Markdown。

本地校验：

```bash
python3 scripts/validate-ops.py
```

服务器实际状态仍需在目标服务器执行：

```bash
bash scripts/verify-ops.sh
```

## 最小记录格式

项目：

```json
{
  "id": "project-name",
  "status": "deployed",
  "last_verified": "2026-08-09"
}
```

端口：

```json
{
  "port": 8080,
  "service": "project-name",
  "bind": "127.0.0.1",
  "exposure": "L3",
  "last_verified": "2026-08-09"
}
```

日期使用 `YYYY-MM-DD`；未知事实使用 `null`，不要编造日期或状态。
