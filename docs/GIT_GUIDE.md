# Git 上传指南（零基础版）

## 📚 什么是 Git 和 GitHub？

- **Git**：一个版本控制工具，帮你记录代码的修改历史
- **GitHub**：一个在线平台，用来存储和分享你的代码

## 🚀 上传步骤（共 3 步）

### 第 1 步：准备 GitHub 账号

1. 打开浏览器，访问 [https://github.com](https://github.com)
2. 点击右上角的 **Sign up**（注册）按钮
3. 按照提示完成注册（需要邮箱验证）
4. 登录你的 GitHub 账号

### 第 2 步：在 GitHub 上创建一个新仓库

1. 登录 GitHub 后，点击右上角的 **+** 号
2. 选择 **New repository**（新建仓库）
3. 填写以下信息：
   - **Repository name**（仓库名称）：`claudecode-agents`（或者你喜欢的名字）
   - **Description**（描述）：可选，比如"我的 Claude Code 智能助手项目"
   - **Public/Private**（公开/私有）：
     - 选 **Private**（私有）如果你不想让别人看到
     - 选 **Public**（公开）如果你想分享给大家
   - ⚠️ **不要勾选** "Add a README file"、"Add .gitignore"、"Choose a license"（我们已经有这些文件了）
4. 点击 **Create repository**（创建仓库）按钮
5. **重要**：复制页面上显示的仓库地址，格式类似：
   ```
   https://github.com/你的用户名/claudecode-agents.git
   ```

### 第 3 步：运行上传脚本

回到你的电脑终端（Terminal），运行以下命令：

```bash
cd /Users/chenhao_macbook/Downloads/cursortmp/claudecode——agents
bash upload_to_git.sh
```

脚本会提示你输入：
1. 你的 GitHub 用户名
2. 你的邮箱（GitHub 注册时用的邮箱）
3. 你在第 2 步创建的仓库地址

然后脚本会自动完成所有操作！

## 🔐 关于密码验证

GitHub 现在不再支持用密码推送代码，需要使用 **Personal Access Token**（个人访问令牌）：

### 创建 Personal Access Token

1. 登录 GitHub，点击右上角头像
2. 选择 **Settings**（设置）
3. 在左侧菜单最底部，点击 **Developer settings**（开发者设置）
4. 点击 **Personal access tokens** → **Tokens (classic)**
5. 点击 **Generate new token** → **Generate new token (classic)**
6. 填写信息：
   - **Note**（备注）：比如"Upload from Mac"
   - **Expiration**（过期时间）：选择 **No expiration**（永不过期）或你需要的时间
   - **Select scopes**（权限）：勾选 **repo**（仓库相关权限）
7. 点击页面底部的 **Generate token**（生成令牌）
8. **重要**：复制生成的令牌（只显示一次！）并保存到安全的地方

### 使用 Token 推送代码

当脚本提示输入密码时，**不要输入 GitHub 密码**，而是输入刚才复制的 **Token**。

## ✅ 完成后

上传成功后，你可以：
1. 在浏览器打开你的 GitHub 仓库地址
2. 看到所有的代码文件都在上面了
3. 以后修改代码后，可以再次运行脚本更新

## 🆘 遇到问题？

如果遇到任何问题，可以查看以下文件：
- `git_upload.log`：详细的操作日志
- `docs/TROUBLESHOOTING.md`：常见问题解决方案

或者直接问 Cursor AI："我在上传 Git 时遇到了 [具体错误]，怎么解决？"

