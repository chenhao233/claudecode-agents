#!/bin/bash

# 每日新闻发送脚本
# 作用：每天早上8点自动调用 news-hao 整理新闻并发送到飞书

# 获取脚本所在目录
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR" || exit 1

# 加载环境变量
if [ -f ".env" ]; then
    set -a
    source .env
    set +a
else
    echo "错误：未找到 .env 文件，请复制 env.example 为 .env 并配置"
    exit 1
fi

# 检查必需的环境变量
if [ -z "$FEISHU_APP_ID" ] || [ -z "$FEISHU_APP_SECRET" ] || [ -z "$FEISHU_USER_OPEN_ID" ]; then
    echo "错误：请在 .env 文件中配置飞书相关环境变量"
    exit 1
fi

# 设置日志文件
LOG_FILE="$SCRIPT_DIR/logs/daily_news.log"
mkdir -p "$(dirname "$LOG_FILE")"

# 记录执行时间
echo "========================================" >> "$LOG_FILE"
echo "执行时间: $(date '+%Y-%m-%d %H:%M:%S')" >> "$LOG_FILE"

# 调用 Python 脚本执行新闻收集和发送
"$SCRIPT_DIR/venv/bin/python3" "$SCRIPT_DIR/daily_news_auto.py" >> "$LOG_FILE" 2>&1

echo "执行完成" >> "$LOG_FILE"
echo "" >> "$LOG_FILE"
