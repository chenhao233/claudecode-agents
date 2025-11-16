#!/bin/bash
# 启动 Claude Code
# Agents 会自动从 .claude/agents/ 目录加载

export PATH="$HOME/.npm-global/bin:$PATH"

# 加载 .env 文件中的环境变量（如果存在）
if [ -f ".env" ]; then
    echo "✓ 加载 .env 文件中的环境变量"
    set -a
    source .env
    set +a
fi

# 检查 agents 目录是否存在
if [ ! -d ".claude/agents" ]; then
    echo "✗ 错误: .claude/agents 目录不存在"
    exit 1
fi

# 统计 agent 数量
AGENT_COUNT=$(ls -1 .claude/agents/*.md 2>/dev/null | wc -l | tr -d ' ')
if [ "$AGENT_COUNT" -eq 0 ]; then
    echo "⚠ 警告: .claude/agents 目录中没有找到 agent 文件"
else
    echo "✓ 找到 $AGENT_COUNT 个 agent 配置"
fi

# 启动 Claude Code
# Agents 会自动从 .claude/agents/ 目录加载
# 推荐使用 /router-hao 进行智能路由
echo "✓ 启动 Claude Code"
echo "💡 提示：使用 /router-hao 进行智能路由，或直接使用 /agent-name 调用特定 agent"
claude "$@"
