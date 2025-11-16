# Claude Code Agent 故障排除指南

## API 错误：Invalid URL (POST /v1/v1/messages)

### 问题描述
错误信息：`API Error: 404 {"error":{"message":"Invalid URL (POST /v1/v1/messages)","type":"invalid_request_error"}}`

这个错误表明 API base_url 配置中包含了 `/v1`，但 SDK 又自动添加了 `/v1`，导致路径重复。

### 解决方案

#### 1. 检查环境变量
```bash
# 检查是否有设置错误的 base_url
printenv | grep -E "ANTHROPIC|OPENAI|API.*BASE|BASE.*URL"
```

如果发现环境变量，确保 URL 中**不包含** `/v1`：
- ❌ 错误：`https://api.example.com/v1`
- ✅ 正确：`https://api.example.com`

#### 2. 检查 Claude Code 配置
```bash
# 查看配置文件
cat ~/.claude.json | python3 -m json.tool | grep -i "base\|url\|endpoint"
```

#### 3. 检查 MCP 服务器配置
某些 MCP 服务器可能配置了错误的 base_url。检查 MCP 配置：
```bash
export PATH="$HOME/.npm-global/bin:$PATH"
claude mcp list
```

#### 4. 快速修复脚本
项目提供了修复脚本（位于 `scripts/` 目录）：
```bash
./scripts/fix_api_config.sh
```

这个脚本会：
- 自动清除缓存
- 检查登录状态
- 提供详细的修复步骤

#### 5. 手动修复步骤
如果问题持续，按以下步骤操作：

**步骤 1：清除缓存**
```bash
rm -rf ~/.claude/debug/*
```

**步骤 2：重新登录 Claude Code**
1. 启动 Claude Code：`./start_claude.sh`
2. 在 Claude Code 中输入：`/login`
3. **重要**：登录时如果提示输入 API endpoint，确保：
   - 如果使用官方 Anthropic API，直接使用默认配置
   - 如果使用自定义 API endpoint，确保 URL 中**不包含** `/v1`
   - ✅ 正确：`https://api.example.com`
   - ❌ 错误：`https://api.example.com/v1`

**步骤 3：检查 .env 文件（如果使用自定义 endpoint）**
如果项目中有 `.env` 文件，检查是否有类似配置：
```bash
# 检查 .env 文件
grep -i "base_url\|endpoint" .env
```
确保所有 URL 都不包含 `/v1`。

**重要**：`start_claude.sh` 脚本已自动加载 `.env` 文件中的环境变量。如果你的 `.env` 文件包含：
```bash
ANTHROPIC_BASE_URL=https://yunwu.ai
ANTHROPIC_AUTH_TOKEN=sk-...
```
这些环境变量会在启动时自动加载。确保 `ANTHROPIC_BASE_URL` 不包含 `/v1`。

**步骤 4：重启 Claude Code**
完全退出 Claude Code，然后重新运行：
```bash
./start_claude.sh
```

## 中文输出配置

### 已配置
所有 agent 的提示词中已添加：
- **语言要求**：所有回复必须使用简体中文

### 验证
启动 Claude Code 后，测试任意 agent 是否使用中文回复：
```bash
./start_claude.sh
# 然后输入：/news-hao 帮我搜索游戏行业资讯
```

### 如果仍然使用英文
1. 检查 agent 配置文件是否正确加载
2. 在对话开始时明确说明："请使用中文回复"
3. 检查 Claude Code 的系统语言设置

## 常见问题

### Q: Agent 没有响应
- 检查 agent 配置文件是否存在：`ls -la .claude/agents/`
- 验证 agent 配置格式：检查 `.claude/agents/*.md` 文件的 frontmatter 格式
- 查看启动日志中的错误信息

### Q: MCP 服务器连接失败
- 检查网络连接
- 验证 MCP 服务器 URL 是否正确
- 查看 MCP 状态：`claude mcp list`

### Q: Agent 提示词不生效
- 确保 agent 文件格式正确（Markdown frontmatter）
- 重启 Claude Code 以重新加载配置
- 检查文件编码是否为 UTF-8

