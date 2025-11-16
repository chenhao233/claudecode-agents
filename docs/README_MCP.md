# Agent MCP 协议查看指南

## 快速查看

### 查看所有 MCP 服务器
```bash
export PATH="$HOME/.npm-global/bin:$PATH"
claude mcp list
```

### 查看特定 MCP 服务器详情
```bash
claude mcp get <mcp-name>
```

### 使用查看工具（推荐）
```bash
./scripts/check_agent_mcp.sh
```

## 当前配置的 MCP 服务器

1. **game-trends** (HTTP)
   - 游戏趋势分析 MCP 服务器
   - 状态: ✓ Connected

2. **mem0-memory** (HTTP)
   - 记忆管理 MCP 服务器
   - 状态: ✓ Connected

3. **aas-ee-open-websearch** (HTTP)
   - 开放网络搜索 MCP 服务器
   - 状态: ✓ Connected

4. **lark-mcp** (stdio)
   - 飞书集成 MCP 服务器
   - 状态: ✓ Connected

## Agent 与 MCP 的关系

### 默认行为
- **默认情况下，所有 agent 可以使用所有配置的 MCP 服务器**
- 这意味着每个 agent 都可以访问上述 4 个 MCP 服务器的功能

### 限制 Agent 的 MCP 访问

如果需要在 agent 配置中限制可用的 MCP，可以在 agent 的 Markdown 文件中添加配置：

```markdown
---
name: agent-name
description: Agent description
tools:
  - mcp:game-trends
  - mcp:mem0-memory
---
```

或者使用 `allowedTools` 字段：

```markdown
---
name: agent-name
description: Agent description
allowedTools:
  - mcp:game-trends
  - mcp:lark-mcp
---
```

## 查看 Agent 可用的 MCP

### 方法 1：使用查看工具
```bash
./scripts/check_agent_mcp.sh
```

### 方法 2：手动检查
1. 查看所有 MCP：`claude mcp list`
2. 检查 agent 配置文件：`cat .claude/agents/<agent-name>.md`
3. 如果配置文件中没有 `tools` 或 `allowedTools` 字段，则默认使用所有 MCP

### 方法 3：在 Claude Code 中查看
1. 启动 Claude Code
2. 输入 `/agents` 查看 agent 列表
3. 选择特定 agent 查看其配置和可用工具

## MCP 功能说明

### game-trends
- 提供游戏行业趋势分析功能
- 可用于 news-hao 获取行业资讯

### mem0-memory
- 提供记忆存储和检索功能
- 可用于 memory-hao 管理知识库

### aas-ee-open-websearch
- 提供网络搜索功能
- 可用于 news-hao 搜索行业资讯

### lark-mcp
- 提供飞书集成功能
- 可用于 news-hao 发送资讯到飞书
- 可用于 pm-hao 管理项目任务

## 常用命令

```bash
# 列出所有 MCP
claude mcp list

# 查看特定 MCP 详情
claude mcp get game-trends

# 添加新的 MCP
claude mcp add --transport http <name> <url>

# 移除 MCP
claude mcp remove <name>

# 查看 agent MCP 配置
./scripts/check_agent_mcp.sh
```

