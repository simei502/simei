#!/bin/sh
# 一键部署：把定制修复全部应用到本机路由器
# 用法（在路由器上）：sh scripts/install-all.sh
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"

echo "== 1/4 安装自愈脚本 =="
cp -f "$HERE/fix-nodedns.sh" /usr/bin/dsh-fix-nodedns.sh
chmod +x /usr/bin/dsh-fix-nodedns.sh
echo "   -> /usr/bin/dsh-fix-nodedns.sh"

echo "== 2/4 安装定时任务 =="
sh "$HERE/install-cron.sh"

echo "== 3/4 立即执行一次修复 =="
/usr/bin/dsh-fix-nodedns.sh
echo "   （日志：logread -e dsh-nodedns）"

echo "== 4/4 发布频道清单 =="
sh "$HERE/apply-channels.sh"

echo ""
echo "完成。建议随后手动执行一次内核重启让 DNS 配置完全生效："
echo "  /opt/open-box/openwrt/bin/open-box restart"
echo ""
echo "可选：如果 IPTV 面板需要走代理，再执行"
echo "  sh $HERE/iptv-proxy.sh"
