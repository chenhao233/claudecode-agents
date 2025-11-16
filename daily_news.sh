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

# 当前日期（用于过滤新闻）
TODAY=$(date '+%Y-%m-%d')
THREE_DAYS_AGO=$(date -v-3d '+%Y-%m-%d')

# 历史记录文件（用于去重）- 使用 JSON 格式
HISTORY_FILE="$SCRIPT_DIR/news_history.json"
touch "$HISTORY_FILE"

# 调用 Claude Code 执行新闻收集任务
# 注意：这里需要 Claude Code CLI 支持非交互式调用
# 如果 Claude Code 不支持，需要改用 Python 脚本直接调用 API

# 临时方案：创建一个提示文件
PROMPT_FILE="/tmp/news_prompt_$$.txt"
cat > "$PROMPT_FILE" << 'EOF'
使用 news-hao agent 整理今天的新闻并发送到飞书。

要求：
1. 只要最近3天内的新闻（2025-11-14 到 2025-11-16）
2. AI资讯和游戏资讯各最多3条，找不到就不凑数
3. 避免重复之前发送过的新闻
4. 使用 DuckDuckGo、Brave、Exa 等搜索引擎
5. 聚焦产业层面的新闻
6. 发送到飞书用户 open_id: ou_bdbe5ad7e56a1d55f32d0d0ae7d37757
EOF

echo "提示文件已创建: $PROMPT_FILE" >> "$LOG_FILE"

# 调用 Python 脚本执行新闻收集和发送
python3 "$SCRIPT_DIR/daily_news_auto.py" >> "$LOG_FILE" 2>&1

# 清理临时文件
rm -f "$PROMPT_FILE"

echo "执行完成" >> "$LOG_FILE"
echo "" >> "$LOG_FILE"
