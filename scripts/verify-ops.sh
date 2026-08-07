#!/usr/bin/env bash
# verify-ops.sh — T2 文档验证命令汇总
#
# 作用：一次性输出服务器真实状态，与各 T2 文档表格中的「当前值」逐条比对，防止文档漂移。
# 用法：在**被运维的服务器上**执行（不是在放这个仓库的开发机上）
#         bash scripts/verify-ops.sh
#         bash scripts/verify-ops.sh > /tmp/verify-$(date +%F).txt
#
# 维护约定：
#   - 每新增一个 T2 事实（端口 / 运行时 / 集成 / 数据），就在下面对应 section 加一行检查
#   - 检查命令要与文档表格里的「验证命令」列**保持一致**，否则两边会各说各话
#   - 本脚本只读，不修改任何系统状态

set -u

echo "===== server-ops verify @ $(date -u +%Y-%m-%dT%H:%M:%SZ) ====="
echo "host: $(hostname)"

section() { echo; echo "----- $1 -----"; }
try()     { eval "$@" 2>/dev/null || echo "n/a"; }

# ============================================================
# ASSET.md — 机器信息
# ============================================================
section "asset: os"
try "grep -E '^(NAME|VERSION)=' /etc/os-release"

section "asset: kernel"
try "uname -r"

section "asset: cpu / memory"
try "nproc"
try "free -h | awk 'NR<=2'"

section "asset: disk"
try "df -h / /var /opt 2>/dev/null | sort -u"

section "asset: internal ip"
try "hostname -I"

section "asset: public ip (出站视角，需与控制台核对)"
try "curl -fsS --max-time 5 ifconfig.me"

section "asset: uptime"
try "uptime -p"

# ============================================================
# baseline/README.md — 基础运行时
# ============================================================
section "baseline: runtimes"
for c in "docker --version" "docker compose version" "nginx -v" \
         "node --version" "python3 --version" "git --version"; do
  printf '%-28s ' "${c%% *}:"
  eval "$c" 2>&1 | head -1 || echo "not installed"
done

# ============================================================
# network/README.md — 监听端口与防火墙
# ============================================================
section "network: 全部监听端口（与 network/README.md 端口表比对）"
try "ss -lntp | awk 'NR==1 || \$1 ~ /LISTEN/'"

section "network: 本机防火墙（云控制台规则需另行核对）"
if command -v firewall-cmd >/dev/null 2>&1; then
  try "firewall-cmd --list-all"
elif command -v ufw >/dev/null 2>&1; then
  try "ufw status verbose"
else
  echo "无本机防火墙工具；请核对云厂商控制台安全组 / 防火墙规则"
fi

# ============================================================
# projects/ — 各项目存活状态
# ============================================================
section "projects: systemd 服务（按需在此列出本机项目的 unit 名）"
# 用法：把 projects/README.md 中 systemd 类项目的 unit 名填进下面这行，空格分隔
UNITS="${UNITS:-}"
if [ -z "$UNITS" ]; then
  echo "未配置：编辑本脚本 UNITS 变量，填入 projects/README.md 中 systemd 类项目的 unit 名"
else
  for u in $UNITS; do
    printf '%-28s active=%s enabled=%s\n' "$u" \
      "$(systemctl is-active "$u" 2>/dev/null || echo n/a)" \
      "$(systemctl is-enabled "$u" 2>/dev/null || echo n/a)"
  done
fi

section "projects: docker 容器"
docker ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}' 2>/dev/null || echo "n/a"

section "projects: crontab（root）"
try "crontab -l"

# ============================================================
# integrations/README.md — 外部集成连通性
# ============================================================
section "integrations: SSH 密钥存在性（只查存在，不打印内容）"
try "ls -l ~/.ssh/ | grep -vE 'known_hosts|authorized_keys|^total'"

section "integrations: 出站连通性（按需补充本机实际依赖的外部端点）"
# 示例：try "ssh -o BatchMode=yes -o ConnectTimeout=5 -T git@<host>"
echo "未配置：按 integrations/README.md 的「验证命令」列在此补充"

# ============================================================
# data/README.md — 数据与备份
# ============================================================
section "data: 备份目录状态（按需修改路径）"
# 示例：try "ls -lht /var/backups/ | head -10"
echo "未配置：按 data/README.md 的备份目标位置在此补充检查"

# ============================================================
section "安全自检：仓库内是否误存真实密钥（仅在仓库根目录执行时生效）"
if command -v git >/dev/null 2>&1 && [ -d .git ]; then
  git grep -inE '(api[_-]?key|secret|token|password)[[:space:]]*[:=][[:space:]]*[^<[:space:]]' \
    -- '*.md' 2>/dev/null | grep -v '_TEMPLATE\|template.md' || echo "未发现疑似明文凭据"
else
  echo "skip（非 git 仓库或未安装 git）"
fi

echo
echo "===== 比对说明 ====="
echo "1. 将上述实际值与各 T2 文档表格中的「当前值」逐条核对"
echo "2. 不一致 → 更新文档并把 last-verified 刷新为今天：$(date +%F)"
echo "3. 文档里有、实际没有的服务 → 确认是否已下线，同步清理端口表与防火墙规则"
