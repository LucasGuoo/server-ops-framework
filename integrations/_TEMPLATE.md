# Integration 契约模板

> 复制为 `integrations/<name>.md` 填写，并在 `integrations/README.md` 加索引。
> 仅当集成复杂度高（多账号 / 多 webhook / 有回调）才单建，否则写进 `integrations/README.md` 表格。

## Overview

它是什么、服务器为什么依赖它、哪些项目在用。

## 认证

- 方式：SSH key / API key / OAuth / mTLS
- 凭据位置：（**不写真实值**，只写文件路径或环境变量名）
- 获取方式：谁能签发、在哪个后台申请
- 权限范围：这把凭据能做什么、不能做什么
- 轮换策略：多久换一次、换的步骤

## 接入点

- 地址 / API base / webhook URL（不含 token）
- 出站方向：服务器主动调它，需放行哪些出站
- 入站方向：它回调服务器，需放行哪些入站源 IP
- 限流 / 配额

## 故障影响

这个集成挂了，哪些项目会受影响、降级行为是什么。

## 验证

| 事实 | 当前值 | 验证命令 | last-verified |
|---|---|---|---|
| 连通性 | | \<`ssh -T ...` / `curl -fsS ...`\> | 待验证 |
| 凭据有效期 | | | 待验证 |
