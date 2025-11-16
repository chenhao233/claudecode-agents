#!/bin/bash

# Git 上传脚本（零基础版）
# 这个脚本会帮你自动完成 Git 初始化和上传到 GitHub

set -e  # 遇到错误时停止

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 日志文件
LOG_FILE="git_upload.log"

# 打印带颜色的消息
print_message() {
    local color=$1
    local message=$2
    echo -e "${color}${message}${NC}"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] ${message}" >> "$LOG_FILE"
}

print_message "$BLUE" "========================================="
print_message "$BLUE" "   Git 上传助手（零基础版）"
print_message "$BLUE" "========================================="
echo ""

# 检查是否已读指南
print_message "$YELLOW" "⚠️  在开始之前，请确认："
echo "1. 你已经注册了 GitHub 账号"
echo "2. 你已经在 GitHub 上创建了一个新仓库（repository）"
echo "3. 你已经复制了仓库的 HTTPS 地址（类似 https://github.com/用户名/仓库名.git）"
echo ""
read -p "如果都准备好了，按 [Enter] 继续，或按 Ctrl+C 退出..."

# 1. 配置 Git 用户信息
print_message "$BLUE" "\n📝 步骤 1/5：配置 Git 用户信息"
echo ""

read -p "请输入你的 GitHub 用户名: " git_username
read -p "请输入你的邮箱（GitHub 注册邮箱）: " git_email

git config --global user.name "$git_username"
git config --global user.email "$git_email"

print_message "$GREEN" "✓ Git 用户信息配置完成"

# 2. 初始化 Git 仓库
print_message "$BLUE" "\n📦 步骤 2/5：初始化 Git 仓库"

if [ -d ".git" ]; then
    print_message "$YELLOW" "⚠️  检测到已有 Git 仓库，跳过初始化"
else
    git init
    print_message "$GREEN" "✓ Git 仓库初始化完成"
fi

# 3. 添加文件到 Git
print_message "$BLUE" "\n📂 步骤 3/5：添加文件到 Git"

git add .

# 显示将要提交的文件
print_message "$YELLOW" "将要上传的文件："
git status --short

print_message "$GREEN" "✓ 文件添加完成"

# 4. 创建第一次提交
print_message "$BLUE" "\n💾 步骤 4/5：创建提交记录"

commit_message="Initial commit: Claude Code 智能助手项目

这是第一次提交，包含：
- 10 个智能助手配置
- 工具脚本和文档
- 自动化新闻推送功能
"

# 写入临时文件
echo "$commit_message" > .git_commit_msg_tmp

git commit -F .git_commit_msg_tmp

# 删除临时文件
rm .git_commit_msg_tmp

print_message "$GREEN" "✓ 提交记录创建完成"

# 5. 连接远程仓库并推送
print_message "$BLUE" "\n🚀 步骤 5/5：上传到 GitHub"
echo ""

read -p "请输入你的 GitHub 仓库地址（HTTPS 格式）: " repo_url

# 检查是否已有 remote
if git remote get-url origin &> /dev/null; then
    print_message "$YELLOW" "⚠️  检测到已有远程仓库配置，更新为新地址"
    git remote set-url origin "$repo_url"
else
    git remote add origin "$repo_url"
fi

print_message "$YELLOW" "正在上传到 GitHub..."
print_message "$YELLOW" "⚠️  如果提示输入密码，请输入你的 Personal Access Token（不是 GitHub 密码）"
echo ""

# 推送到 GitHub
if git push -u origin main 2>&1 | tee -a "$LOG_FILE"; then
    print_message "$GREEN" "✓ 上传成功！"
else
    # 如果 main 分支不存在，尝试 master
    print_message "$YELLOW" "尝试使用 master 分支..."
    git branch -M main
    git push -u origin main 2>&1 | tee -a "$LOG_FILE"
    print_message "$GREEN" "✓ 上传成功！"
fi

# 完成
print_message "$GREEN" "\n========================================="
print_message "$GREEN" "   🎉 恭喜！上传完成！"
print_message "$GREEN" "========================================="
echo ""
echo "你现在可以："
echo "1. 在浏览器中打开：$repo_url"
echo "2. 查看你的所有代码文件"
echo "3. 与他人分享这个仓库"
echo ""
echo "详细日志已保存到：$LOG_FILE"
echo ""
print_message "$BLUE" "提示：如果以后修改了代码，想再次上传，运行以下命令："
echo "  git add ."
echo "  git commit -m \"更新说明\""
echo "  git push"

