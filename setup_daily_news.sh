#!/bin/bash

# 每日新闻定时任务安装脚本
# 作用：在 macOS 上设置 launchd 定时任务

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLIST_FILE="$SCRIPT_DIR/com.chenhao.dailynews.plist"
LAUNCH_AGENTS_DIR="$HOME/Library/LaunchAgents"

echo "========================================"
echo "每日新闻定时任务安装"
echo "========================================"
echo ""

# 1. 检查 plist 文件
if [ ! -f "$PLIST_FILE" ]; then
    echo "❌ 错误：未找到 plist 文件"
    exit 1
fi

# 2. 确保 LaunchAgents 目录存在
mkdir -p "$LAUNCH_AGENTS_DIR"

# 3. 复制 plist 文件
DEST_PLIST="$LAUNCH_AGENTS_DIR/com.chenhao.dailynews.plist"
echo "📋 复制 plist 文件到 $DEST_PLIST"
cp "$PLIST_FILE" "$DEST_PLIST"

# 4. 卸载旧任务（如果存在）
echo "🔄 卸载旧任务（如果存在）..."
launchctl unload "$DEST_PLIST" 2>/dev/null || true

# 5. 加载新任务
echo "✅ 加载新任务..."
launchctl load "$DEST_PLIST"

# 6. 检查任务状态
echo ""
echo "========================================"
echo "任务状态检查"
echo "========================================"
launchctl list | grep com.chenhao.dailynews

echo ""
echo "✅ 定时任务安装完成！"
echo ""
echo "⏰ 任务将在每天早上 8:00 自动执行"
echo "📝 日志位置："
echo "   - stdout: $SCRIPT_DIR/logs/daily_news_stdout.log"
echo "   - stderr: $SCRIPT_DIR/logs/daily_news_stderr.log"
echo "   - python: $SCRIPT_DIR/logs/daily_news_python.log"
echo ""
echo "🧪 测试命令："
echo "   bash $SCRIPT_DIR/daily_news.sh"
echo ""
echo "❌ 卸载任务："
echo "   launchctl unload $DEST_PLIST"
echo "   rm $DEST_PLIST"
echo ""

