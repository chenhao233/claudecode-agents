#!/bin/bash
# 查看 agent 可用的 MCP 协议
# 注意：此脚本需要从项目根目录运行

# 切换到项目根目录（如果从 scripts/ 目录运行）
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$PROJECT_ROOT" || exit 1

export PATH="$HOME/.npm-global/bin:$PATH"

echo "=========================================="
echo "Agent MCP 协议查看工具"
echo "=========================================="
echo ""

# 获取所有配置的 MCP 服务器
echo "📡 当前配置的 MCP 服务器："
echo ""
claude mcp list 2>&1 | grep -E "^[a-zA-Z]" | while read line; do
    name=$(echo "$line" | cut -d: -f1 | xargs)
    if [ -n "$name" ] && [ "$name" != "Checking" ]; then
        status=$(echo "$line" | grep -oE "(✓|✗|⚠)" | head -1)
        if echo "$line" | grep -q "HTTP"; then
            type="HTTP"
        elif echo "$line" | grep -q "stdio"; then
            type="stdio"
        else
            type="unknown"
        fi
        echo "  $status $name ($type)"
    fi
done

echo ""
echo "=========================================="
echo "Agent 配置位置："
echo "=========================================="
echo ""

if [ -d ".claude/agents" ]; then
    AGENT_COUNT=$(ls -1 .claude/agents/*.md 2>/dev/null | wc -l | tr -d ' ')
    echo "✓ 找到 $AGENT_COUNT 个 agent 配置"
    echo ""
    echo "Agent 列表："
    ls -1 .claude/agents/*.md 2>/dev/null | while read file; do
        name=$(basename "$file" .md)
        desc=$(grep -E "^description:" "$file" | cut -d: -f2- | xargs)
        echo "  - $name: $desc"
    done
else
    echo "✗ .claude/agents 目录不存在"
fi

echo ""
echo "=========================================="
echo "查看 Agent 配置中的 MCP 设置："
echo "=========================================="
echo ""

# 检查每个 agent 文件中是否有 MCP 相关配置
ls -1 .claude/agents/*.md 2>/dev/null | while read file; do
    name=$(basename "$file" .md)
    echo "📄 $name.md:"
    
    # 检查是否有 tools 或 mcp 相关配置
    if grep -qiE "(tools|mcp|allowedTools)" "$file"; then
        echo "  ✓ 包含工具/MCP 配置："
        grep -iE "(tools|mcp|allowedTools)" "$file" | sed 's/^/    /'
    else
        echo "  ⚠ 未指定 MCP 配置（默认使用所有可用的 MCP）"
    fi
    echo ""
done

echo "=========================================="
echo "MCP 服务器详细信息："
echo "=========================================="
echo ""

# 列出所有 MCP 服务器的详细信息
for name in game-trends mem0-memory aas-ee-open-websearch lark-mcp; do
    echo "📡 $name:"
    claude mcp get "$name" 2>&1 | grep -v "^$name:" | sed 's/^/  /'
    echo ""
done

echo "=========================================="
echo "提示："
echo "=========================================="
echo "1. 默认情况下，所有 agent 可以使用所有配置的 MCP 服务器"
echo "2. 如需限制某个 agent 只能使用特定的 MCP，请在 agent 的 .md 文件中添加配置"
echo "3. 查看 MCP 详细信息：claude mcp get <mcp-name>"
echo "4. 查看所有 MCP：claude mcp list"
echo ""

