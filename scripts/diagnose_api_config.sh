#!/bin/bash
# 诊断 API 配置问题：检查可能导致 /v1/v1/messages 错误的配置
# 注意：此脚本需要从项目根目录运行

# 切换到项目根目录（如果从 scripts/ 目录运行）
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$PROJECT_ROOT" || exit 1

echo "=== Claude Code API 配置诊断 ==="
echo ""

# 1. 检查环境变量
echo "1. 检查环境变量："
echo "----------------------------------------"
ENV_VARS=$(printenv | grep -E "ANTHROPIC|OPENAI|API.*BASE|BASE.*URL" || echo "未找到相关环境变量")
echo "$ENV_VARS"
echo ""

# 2. 检查 .env 文件
echo "2. 检查 .env 文件："
echo "----------------------------------------"
if [ -f ".env" ]; then
    echo "找到 .env 文件，检查包含 /v1 的配置："
    grep -i "base_url\|endpoint\|api.*url" .env 2>/dev/null | grep -i "/v1" || echo "未发现包含 /v1 的配置"
else
    echo ".env 文件不存在"
fi
echo ""

# 3. 检查 Claude Code 配置文件
echo "3. 检查 Claude Code 配置文件 (~/.claude.json)："
echo "----------------------------------------"
if [ -f ~/.claude.json ]; then
    echo "检查配置文件中是否包含 base_url 或 endpoint："
    cat ~/.claude.json | python3 -m json.tool 2>/dev/null | grep -i "base\|url\|endpoint" || echo "未发现相关配置"
else
    echo "~/.claude.json 不存在"
fi
echo ""

# 4. 检查 MCP 服务器配置
echo "4. 检查 MCP 服务器配置："
echo "----------------------------------------"
export PATH="$HOME/.npm-global/bin:$PATH"
if command -v claude &> /dev/null; then
    echo "MCP 服务器列表："
    claude mcp list 2>&1 | grep -i "url\|endpoint" || echo "未发现包含 /v1 的 URL"
else
    echo "claude 命令未找到"
fi
echo ""

# 5. 检查 Claude Code 登录状态
echo "5. 检查 Claude Code 登录状态："
echo "----------------------------------------"
export PATH="$HOME/.npm-global/bin:$PATH"
if command -v claude &> /dev/null; then
    claude config get 2>&1 | head -5 || echo "无法获取配置信息（可能需要登录）"
else
    echo "claude 命令未找到"
fi
echo ""

# 6. 总结和建议
echo "=== 诊断总结 ==="
echo ""
echo "如果发现包含 /v1 的 base_url 配置，请："
echo "1. 移除 URL 中的 /v1 部分"
echo "2. 清除缓存：rm -rf ~/.claude/debug/*"
echo "3. 重新登录：在 Claude Code 中运行 /login"
echo "4. 重启 Claude Code"
echo ""
echo "如果问题仍然存在，可能需要："
echo "- 检查 Claude Code 的 API 密钥配置"
echo "- 确认使用的是官方 Anthropic API 还是自定义 API endpoint"

