# 策略：裸进程 + crontab（任务型 / 定时任务）

> 适用：爬虫 / 数据管道、定时脚本（通知、清理、巡检）。
> 优点：非长驻，定时触发，不占常驻资源；比容器更省。
> 前提：已过 `../README.md` 选型判断 + `05-deploy-review.md` 部署审查。

## 标准流程

```bash
# 部署前：打快照（新项目必须）

# 1. 建目录 + 依赖隔离
mkdir -p /opt/projects/<name> && cd /opt/projects/<name>
git clone git@<host>:<owner>/<repo>.git .
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt
mkdir -p logs

# 2. 先手动跑一次，确认能跑通
.venv/bin/python main.py

# 3. crontab 注册（注意日志重定向，否则排障没日志）
crontab -e
# */5 * * * * cd /opt/projects/<name> && .venv/bin/python main.py >> logs/run.log 2>&1

# 4. 验证：等一个周期，看日志
tail -50 /opt/projects/<name>/logs/run.log

# 5. 同步文档：projects/<name>.md + projects/README.md
```

## 回滚

- 停任务：`crontab -e` 注释掉对应行
- 代码回滚：Git 切回旧 commit + 重装依赖
- 兜底：回滚系统快照

## 注意事项

- **日志必须重定向**到文件（`>> logs/run.log 2>&1`），否则排障无据
- **cron 环境变量极简**，不继承登录 shell 的 PATH / 语言环境。脚本里用绝对路径，需要环境变量就在命令前显式 `export` 或在脚本内 `load_dotenv`
- **加防重入**：任务可能跑超一个周期，用 `flock` 防止叠加
  ```
  */5 * * * * /usr/bin/flock -n /tmp/<name>.lock -c 'cd /opt/projects/<name> && .venv/bin/python main.py >> logs/run.log 2>&1'
  ```
- **日志轮转**：加 `/etc/logrotate.d/<name>`，否则日志撑爆磁盘
- 敏感配置放 `.env`（`chmod 600`），代码里读环境变量
- 涉及写数据的任务，先确认 `data/README.md` 里有备份方案
- 任务失败要有感知：至少把失败退出码写进日志，最好接一个通知
