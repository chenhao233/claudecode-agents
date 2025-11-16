#!/bin/bash
# 修复 API 配置问题：解决 /v1/v1/messages 错误
# 注意：此脚本需要从项目根目录运行

# 切换到项目根目录（如果从 scripts/ 目录运行）
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$PROJECT_ROOT" || exit 1

echo "=== 修复 Claude Code API 配置问题 ==="
echo ""

# 1. 清除缓存
echo "1. 清除 Claude Code 缓存..."
if [ -d ~/.claude/debug ]; then
    rm -rf ~/.claude/debug/*
    echo "✓ 缓存已清除"
else
    echo "⚠ debug 目录不存在，跳过"
fi
echo ""

# 2. 检查并提示重新登录
echo "2. 登录状态检查："
export PATH="$HOME/.npm-global/bin:$PATH"
if command -v claude &> /dev/null; then
    LOGIN_STATUS=$(claude config get 2>&1)
    if echo "$LOGIN_STATUS" | grep -q "Invalid API key\|Please run /login"; then
        echo "⚠ 检测到需要重新登录"
        echo ""
        echo "请按照以下步骤操作："
        echo "1. 启动 Claude Code："
        echo "   ./start_claude.sh"
        echo ""
        echo "2. 在 Claude Code 中运行："
        echo "   /login"
        echo ""
        echo "3. 重要：登录时如果提示输入 API endpoint，请确保："
        echo "   - 如果使用官方 Anthropic API，直接使用默认配置"
        echo "   - 如果使用自定义 API endpoint，确保 URL 中不包含 /v1"
        echo "   - 正确示例：https://api.example.com"
        echo "   - 错误示例：https://api.example.com/v1"
    else
        echo "✓ 登录状态正常"
    fi
else
    echo "⚠ claude 命令未找到，请确保已安装 Claude Code"
fi
echo ""

# 3. 检查 .env 文件
echo "3. 检查 .env 文件配置："
if [ -f ".env" ]; then
    echo "✓ 找到 .env 文件"
    BASE_URL=$(grep -i "ANTHROPIC.*BASE_URL\|ANTHROPIC.*URL" .env | cut -d'=' -f2 | tr -d '"' | tr -d "'" | head -1)
    if [ -n "$BASE_URL" ]; then
        echo "   ANTHROPIC_BASE_URL: $BASE_URL"
        if echo "$BASE_URL" | grep -q "/v1"; then
            echo "   ✗ 错误：base_url 包含 /v1，这会导致 /v1/v1/messages 错误"
            echo "   请修改 .env 文件，移除 URL 中的 /v1"
        else
            echo "   ✓ base_url 配置正确（不包含 /v1）"
        fi
    else
        echo "   ⚠ 未找到 ANTHROPIC_BASE_URL 配置"
    fi
    echo ""
    echo "   注意：start_claude.sh 会自动加载 .env 文件中的环境变量"
else
    echo "⚠ .env 文件不存在"
fi
echo ""

# 4. 检查环境变量
echo "4. 检查当前环境变量："
ENV_VARS=$(printenv | grep -E "ANTHROPIC.*BASE|ANTHROPIC.*URL|ANTHROPIC.*ENDPOINT" || echo "")
if [ -n "$ENV_VARS" ]; then
    echo "发现环境变量："
    echo "$ENV_VARS" | sed 's/=.*/=***/'
    echo ""
    echo "请检查这些环境变量，确保 URL 中不包含 /v1"
else
    echo "✓ 未发现相关环境变量（将使用 .env 文件中的配置）"
fi
echo ""

# 5. 总结
echo "=== 修复步骤总结 ==="
echo ""
echo "如果问题仍然存在，请按以下步骤操作："
echo ""
echo "步骤 1：清除缓存（已完成）"
echo "步骤 2：重新登录 Claude Code"
echo "   - 运行：./start_claude.sh"
echo "   - 在 Claude Code 中输入：/login"
echo "   - 确保 API endpoint 不包含 /v1"
echo ""
echo "步骤 3：如果使用自定义 API endpoint"
echo "   - 检查 .env 文件中的配置"
echo "   - 确保 base_url 不包含 /v1"
echo ""
echo "步骤 4：重启 Claude Code"
echo "   - 完全退出 Claude Code"
echo "   - 重新运行：./start_claude.sh"
echo ""

