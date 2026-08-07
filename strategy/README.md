# 部署策略（strategy）

> 针对不同项目形态，选择最合适的部署运维方式。
> 本目录分两部分：**`playbooks/`**（部署方式 SOP，T1 机会式）与 **`adr/`**（架构 / 安全决策留痕，T3 决策层）。
> 原则：**够用就好，别过度工程化**。单机资源有限，能裸进程跑的别硬上容器。

## 选型判断：看项目形态（3 个问题）

部署前先回答 3 个问题，答案组合决定部署方式：

1. **常驻还是任务型？** —— 常驻（API / Web / 隧道）需要守护进程；任务型（爬虫 / 脚本）定时触发即可
2. **有没有状态 / 数据？** —— 有状态必须考虑持久化与备份（登记到 `data/README.md`）；无状态随便重建
3. **更新频率高不高？** —— 高频迭代用容器镜像 tag 方便回滚；低频稳定装系统包即可

## 部署方式矩阵

| 项目形态 | 典型例子 | 推荐方式 | Playbook |
|---------|---------|---------|---------|
| **常驻 API / Web 服务** | 自建 API、机器人、后台 | docker-compose | [`01-docker-compose.md`](./playbooks/01-docker-compose.md) |
| **静态页面 / 落地页** | 文档站、大屏、单页应用 | nginx 直接托管 | [`04-nginx-static-site.md`](./playbooks/04-nginx-static-site.md) |
| **爬虫 / 数据管道** | 定时采集、ETL | 裸进程 + crontab | [`02-bare-process-cron.md`](./playbooks/02-bare-process-cron.md) |
| **定时脚本** | 通知、日志清理、巡检 | crontab + 日志重定向 | [`02-bare-process-cron.md`](./playbooks/02-bare-process-cron.md) |
| **长驻二进制 / 官方包** | 隧道、探针、代理 | 官方包 + systemd | [`03-systemd-service.md`](./playbooks/03-systemd-service.md) |
| **数据库 / 缓存** | 关系库、Redis | docker 容器 + 数据卷 | [`01-docker-compose.md`](./playbooks/01-docker-compose.md) |
| **监控 / Exporter** | node-exporter 等 | docker 容器 | [`01-docker-compose.md`](./playbooks/01-docker-compose.md) |

**所有项目部署前，无论哪种方式，必须过 [`05-deploy-review.md`](./playbooks/05-deploy-review.md) 的部署审查。**

## 架构决策记录（ADR）

重大架构 / 安全决策在此留痕，避免「当时为什么这样」失传。
推翻决策时**追加新 ADR**，旧篇只翻 `status: Superseded`，正文不改。

| 编号 | 标题 | 状态 | 日期 |
|---|---|---|---|
| — | 尚无 ADR，新增时复制 `adr/_TEMPLATE.md` | — | — |

## 部署前后铁律（每个项目必走）

```
部署前：部署审查（05） → 打快照 → 建 projects/<name>.md → 定部署方式
部署中：按对应 playbook 标准流程执行，一次一步
部署后：功能验证 → reboot 验证自恢复 → 同步 T2 文档（projects/network/data）→ 留 changes/ 记录
```

## 特殊说明

- **敏感配置**：`.env`、密钥一律不进 Git，放 `/opt/projects/<name>/.env`（`chmod 600`），文档只记录变量名。集成类凭据见 `integrations/`。
- **数据持久化**：容器数据卷、系统盘之外的持久化路径，都要登记到 `data/README.md`。
- **单机资源红线**：按机器规格设一条明确的上限并写在这里（例：常驻容器不超过 N 个；内存大户加 `mem_limit`；批处理任务避开常驻服务高峰）。
