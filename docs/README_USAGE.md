# 使用指南：无需前缀的自然语言输入

## 快速开始

### 1. 配置环境变量

在启动前，请先配置环境变量：

```bash
# 复制环境变量模板
cp env.example .env

# 编辑 .env 文件，填入实际值
# 注意：ANTHROPIC_BASE_URL 不要包含 /v1
```

### 2. 启动 Claude Code

现在你可以**直接输入自然语言**，无需任何前缀（如 `/router-hao`），系统会自动路由到合适的 agent！

```bash
./start_claude.sh
```

启动后，你会看到：
```
✓ 找到 11 个 agent 配置
✓ 使用 router-hao 作为默认助手（可直接输入自然语言，无需前缀）
```

### 使用示例

启动 Claude Code 后，直接输入你的问题：

```
30人的游戏研发团队，要加入第一个 pm，应该如何协作？
```

Router-Hao 会自动：
1. 🔍 分析问题类型（项目管理）
2. 📍 路由到合适的 agent（pm-hao）
3. ✅ 提供专业回答
4. 💾 自动记录到 memory-hao

## 工作原理

1. **启动脚本**：`start_claude.sh` 会自动将 router-hao 的提示词设置为默认系统提示词
2. **智能路由**：Router-Hao 分析你的问题，自动选择最合适的 agent
3. **自动记录**：有价值的信息会自动记录到 memory-hao

## 常见问题

### Q: 如果遇到 API 错误 `/v1/v1/messages` 怎么办？

这个错误通常是因为 API base_url 配置中包含了 `/v1`，但 SDK 又自动添加了 `/v1`。

**解决方法：**

1. **检查环境变量**：
```bash
printenv | grep -E "ANTHROPIC|OPENAI|API.*BASE|BASE.*URL"
```

2. **如果发现包含 `/v1` 的 URL**，移除 `/v1` 部分：
   - ❌ 错误：`https://api.example.com/v1`
   - ✅ 正确：`https://api.example.com`

3. **如果使用第三方 API（.env 文件）**：
   - `start_claude.sh` 已自动加载 `.env` 文件
   - 确保 `.env` 中的 `ANTHROPIC_BASE_URL` 不包含 `/v1`
   - 例如：`ANTHROPIC_BASE_URL=https://yunwu.ai` ✅
   - 错误：`ANTHROPIC_BASE_URL=https://yunwu.ai/v1` ❌

4. **清除缓存并重启**：
```bash
rm -rf ~/.claude/debug/*
./start_claude.sh
```

5. **重新登录**（如果问题仍然存在）：
   - 在 Claude Code 中输入：`/login`
   - 确保使用正确的 API endpoint（不包含 `/v1`）

### Q: 如何直接使用特定的 agent？

如果你想直接使用某个 agent，仍然可以使用前缀：
```
/pm-hao 帮我制定版本计划
/engine-hao UE5性能优化建议
```

### Q: Router-Hao 如何调用其他 agent？

Router-Hao 会：
1. 分析你的问题
2. 识别最合适的 agent
3. 告诉你应该使用哪个 agent（如：`/pm-hao`）
4. 或者，如果问题简单，直接回答

## 更多信息

- **Agent 列表和配置**：查看 [README_AGENTS.md](README_AGENTS.md)
- **Router-Hao 详细说明**：查看 [README_ROUTER.md](README_ROUTER.md)
- **路由规则**：查看 [README_ROUTER.md](README_ROUTER.md) 中的路由规则表

## 故障排除

如果遇到问题：

1. **检查 agent 配置**：
```bash
ls -la .claude/agents/
```

2. **查看 agent 列表**：
```bash
ls .claude/agents/*.md | xargs -n1 basename | sed 's/.md$//'
```

3. **查看详细文档**：
   - [README_ROUTER.md](README_ROUTER.md) - Router-Hao 详细说明
   - [TROUBLESHOOTING.md](TROUBLESHOOTING.md) - 故障排除指南

