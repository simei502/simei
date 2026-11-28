#!/bin/sh
# 从 GitHub 拉取本仓库并一键部署（在路由器上执行）
#
# 用法（路由器上）：
#   sh -c "$(curl -fsSL https://raw.githubusercontent.com/simei502/simei/main/scripts/install-remote.sh)"
#
# 或先下载再跑：
#   curl -fsSL -o /tmp/ir.sh https://raw.githubusercontent.com/simei502/simei/main/scripts/install-remote.sh
#   sh /tmp/ir.sh
set -e

BASE='https://raw.githubusercontent.com/simei502/simei/main'
DIR=/tmp/openbox-custom

FILES='README.md
channels/iptv-tv.m3u
config/my-playlist-config.json
docs/known-issues.md
scripts/apply-channels.sh
scripts/fix-nodedns.sh
scripts/install-all.sh
scripts/install-cron.sh
scripts/iptv-proxy.sh'

echo "== 拉取仓库文件 =="
rm -rf "$DIR"
mkdir -p "$DIR"
for f in $FILES; do
  mkdir -p "$DIR/$(dirname "$f")"
  if curl -fsSL --max-time 40 -o "$DIR/$f" "$BASE/$f" 2>/dev/null; then
    echo "  OK   $f"
  else
    echo "  FAIL $f"
  fi
done

count=$(find "$DIR" -type f | wc -l)
echo "共 $count 个文件"
[ "$count" -ge 9 ] || { echo '文件不完整，中止'; exit 1; }

echo ""
echo "== 开始部署 =="
sh "$DIR/scripts/install-all.sh"
