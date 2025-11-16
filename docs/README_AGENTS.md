# Agent 配置说明

## Agent 文件位置
所有 agent 配置文件位于 `.claude/agents/` 目录中，每个 agent 一个 Markdown 文件。

## 使用方法

使用启动脚本启动（推荐）：
```bash
./start_claude.sh
```

或者直接启动 Claude Code：
```bash
export PATH="$HOME/.npm-global/bin:$PATH"
claude
```

Claude Code 会自动从 `.claude/agents/` 目录加载所有 agent 配置。详细使用说明请查看 [使用指南](README_USAGE.md)。

## 查看 Agents

启动 Claude Code 后，在界面中输入 `/agents` 或点击 Agents 菜单，即可看到所有配置的 agents。

## 包含的 Agents

1. **router-hao** - 智能路由助手（推荐使用，自动路由到其他agent）
2. **news-hao** - 行业资讯助手
3. **pm-hao** - 游戏研发项目管理专家
4. **version-hao** - 版本管理专家（P4&UE5）
5. **art-pm-hao** - 美术制作管理专家
6. **whitebox-hao** - 白盒测试专家
7. **blackbox-hao** - 黑盒测试专家
8. **engine-hao** - 游戏引擎研发专家
9. **server-hao** - 游戏服务器研发专家
10. **reflection-hao** - 导师式复盘助手
11. **memory-hao** - 知识库管理中枢

## 快速开始

推荐使用 router-hao 作为默认助手，它会自动路由到合适的 agent。详细使用说明请查看 [README_USAGE.md](README_USAGE.md) 和 [README_ROUTER.md](README_ROUTER.md)。

## 配置格式

每个 agent 包含：
- `description`: 简短描述
- `prompt`: 详细的系统提示词

## 验证配置

```bash
# 检查 agent 配置文件
ls -la .claude/agents/

# 查看 agent 列表
ls .claude/agents/*.md | xargs -n1 basename | sed 's/.md$//'

# 查看特定 agent 的配置
cat .claude/agents/router-hao.md
```

