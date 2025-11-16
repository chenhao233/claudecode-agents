#!/bin/bash
# 验证 .env 文件配置是否正确
# 注意：此脚本需要从项目根目录运行

# 切换到项目根目录（如果从 scripts/ 目录运行）
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$PROJECT_ROOT" || exit 1

echo "=== 验证 .env 配置 ==="
echo ""

if [ ! -f ".env" ]; then
    echo "✗ .env 文件不存在"
    exit 1
fi

echo "1. 检查 .env 文件内容："
echo "----------------------------------------"
grep -E "ANTHROPIC.*BASE|ANTHROPIC.*URL|ANTHROPIC.*TOKEN" .env | sed 's/=.*/=***/' || echo "未找到 ANTHROPIC 相关配置"
echo ""

echo "2. 检查 base_url 是否包含 /v1："
echo "----------------------------------------"
BASE_URL=$(grep -i "ANTHROPIC.*BASE_URL\|ANTHROPIC.*URL" .env | cut -d'=' -f2 | tr -d '"' | tr -d "'")
if [ -z "$BASE_URL" ]; then
    echo "⚠ 未找到 ANTHROPIC_BASE_URL 配置"
elif echo "$BASE_URL" | grep -q "/v1"; then
    echo "✗ 错误：base_url 包含 /v1"
    echo "   当前值：$BASE_URL"
    echo "   应该改为：$(echo "$BASE_URL" | sed 's|/v1$||' | sed 's|/v1/|/|g')"
    exit 1
else
    echo "✓ base_url 配置正确：$BASE_URL"
fi
echo ""

echo "3. 测试环境变量加载："
echo "----------------------------------------"
set -a
source .env
set +a

if [ -n "$ANTHROPIC_BASE_URL" ]; then
    echo "✓ ANTHROPIC_BASE_URL 已加载：$ANTHROPIC_BASE_URL"
    if echo "$ANTHROPIC_BASE_URL" | grep -q "/v1"; then
        echo "✗ 警告：加载的 base_url 包含 /v1，这会导致 /v1/v1/messages 错误"
        exit 1
    fi
else
    echo "⚠ ANTHROPIC_BASE_URL 未设置"
fi

if [ -n "$ANTHROPIC_AUTH_TOKEN" ]; then
    echo "✓ ANTHROPIC_AUTH_TOKEN 已加载（已隐藏）"
else
    echo "⚠ ANTHROPIC_AUTH_TOKEN 未设置"
fi
echo ""

echo "=== 验证完成 ==="
echo ""
echo "如果配置正确，请："
echo "1. 清除缓存：rm -rf ~/.claude/debug/*"
echo "2. 重新启动：./start_claude.sh"
echo "3. 如果问题仍然存在，在 Claude Code 中运行：/login"

