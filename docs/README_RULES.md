# 规则管理说明

## 概述

本项目使用统一的 `.cursorrules` 文件来管理所有 AI 助手（Cursor AI 和 Claude Code）的执行规则。

## 规则文件位置

```
.cursorrules
```

## 规则结构

### 1. 通用规则（适用于所有 AI 助手）
- 学习和改进机制
- 任务规划方法
- Scratchpad 使用规范

### 2. Claude Code 特定规则
- 语言要求：所有回复使用简体中文
- 工作原则：先规划再执行、避免过度工程
- 代码规范：JavaScript（camelCase）、Python（驼峰）、前端（TailwindCSS）
- 文件操作：先读后改
- Git 操作：多行消息处理
- 测试要求：pytest 100% 通过

### 3. 工具使用指南
- Python 环境
- LLM API
- Web 浏览器
- 搜索引擎

### 4. 经验教训记录
- 用户指定的经验教训
- Cursor 学到的经验教训

### 5. Scratchpad
- 当前任务跟踪
- 进度记录
- 里程碑反思

## 如何让 Claude Code 遵循规则

### 方法 1：在 Agent 配置中引用（已实现）

关键 agent（如 `router-hao`）的配置中已经添加了对 `.cursorrules` 的引用：

```markdown
**重要**：你必须遵循项目根目录的 `.cursorrules` 文件中的所有规则，特别是"Claude Code 特定规则"部分。
```

### 方法 2：在对话开始时明确说明

启动 Claude Code 后，可以在对话开始时提醒：

```
请遵循项目根目录的 .cursorrules 文件中的所有规则。
```

### 方法 3：通过 router-hao 自动应用

使用 `/router-hao` 时，它会自动遵循 `.cursorrules` 中的规则，并将这些规则传递给其他被调用的 agent。

## 更新规则

### 添加新规则

1. 编辑 `.cursorrules` 文件
2. 根据规则的性质，添加到对应的部分：
   - 通用规则 → "通用规则" 部分
   - Claude Code 专用 → "Claude Code 特定规则" 部分
   - 技术经验 → "Lessons" 部分

### 更新经验教训

当遇到新的问题或学到新的解决方案时：

1. 编辑 `.cursorrules` 文件
2. 在 `Lessons` 部分添加新的条目
3. 说明问题和解决方案

### 更新 Scratchpad

1. 每次开始新任务时，清理旧任务记录
2. 记录当前任务的进度
3. 完成里程碑时反思和总结

## 最佳实践

1. **保持规则简洁**：避免过于详细的规则，保持高层次的指导原则
2. **及时更新**：遇到新问题时及时记录经验教训
3. **定期清理**：定期清理 Scratchpad 中的旧任务记录
4. **统一维护**：所有规则集中在 `.cursorrules` 文件中，避免分散

## 示例：添加新规则

假设你发现了一个新的最佳实践，想要添加到规则中：

```bash
# 1. 编辑 .cursorrules 文件
vim .cursorrules

# 2. 在 "Claude Code 特定规则" 部分添加新规则
# 或在 "Lessons" 部分添加经验教训

# 3. 保存并提交
git add .cursorrules
git commit -m "[Cursor] Add new rule: ..."
```

## 查看当前规则

```bash
# 查看完整规则文件
cat .cursorrules

# 查看特定部分
grep -A 20 "Claude Code 特定规则" .cursorrules
```

## 常见问题

### Q: Claude Code 没有遵循规则怎么办？

1. 确认 agent 配置中有引用 `.cursorrules`
2. 在对话开始时明确提醒遵循规则
3. 使用 `/router-hao` 进行路由，它会自动应用规则

### Q: 规则太多，如何管理？

1. 保持规则高层次和原则性
2. 将具体的技术细节放在 "Lessons" 部分
3. 定期审查和清理过时的规则

### Q: 如何确保新 agent 也遵循规则？

创建新 agent 时，在配置文件中添加对 `.cursorrules` 的引用：

```markdown
**重要**：你必须遵循项目根目录的 `.cursorrules` 文件中的所有规则。
```

## 相关文档

- [Agent 配置说明](README_AGENTS.md)
- [Router-Hao 使用指南](README_ROUTER.md)
- [使用指南](README_USAGE.md)

