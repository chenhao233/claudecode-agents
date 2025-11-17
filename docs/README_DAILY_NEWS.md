# 每日新闻自动推送配置指南

## 功能说明

每天早上 8:00 自动收集 AI 和游戏行业新闻，并发送到飞书。

## 文件说明

- `daily_news.sh` - Shell 脚本入口，负责环境检查和日志记录
- `daily_news_auto.py` - Python 脚本，负责新闻收集和飞书发送
- `com.chenhao.dailynews.plist` - macOS launchd 配置文件
- `setup_daily_news.sh` - 自动安装脚本

## 快速开始

### 1. 配置环境变量

确保 `.env` 文件中配置了以下变量：

```bash
# 飞书应用配置
FEISHU_APP_ID=your_app_id
FEISHU_APP_SECRET=your_app_secret
FEISHU_USER_OPEN_ID=your_open_id
```

### 2. 安装定时任务

```bash
./setup_daily_news.sh
```

这个脚本会：
- ✅ 将 plist 文件复制到 `~/Library/LaunchAgents/`
- ✅ 使用 launchd 加载定时任务
- ✅ 配置每天早上 8:00 自动执行

### 3. 验证安装

检查任务是否已加载：

```bash
launchctl list | grep com.chenhao.dailynews
```

如果看到输出，说明任务已成功加载。

### 4. 手动测试

不用等到早上 8 点，可以立即测试：

```bash
./daily_news.sh
```

查看日志：

```bash
# Python 脚本日志
cat logs/daily_news_python.log

# Shell 脚本日志  
cat logs/daily_news.log

# 标准输出/错误
cat logs/daily_news_stdout.log
cat logs/daily_news_stderr.log
```

## 卸载定时任务

如果需要停止自动推送：

```bash
launchctl unload ~/Library/LaunchAgents/com.chenhao.dailynews.plist
rm ~/Library/LaunchAgents/com.chenhao.dailynews.plist
```

## 常见问题

### 1. 权限问题（Operation not permitted）

macOS 对脚本执行有严格限制。解决方法：

**方法 1：授予终端完全磁盘访问权限**
1. 打开"系统设置" > "隐私与安全性" > "完全磁盘访问权限"
2. 添加 `/bin/bash` 和 `/usr/bin/python3`

**方法 2：使用 launchd（推荐）**
- launchd 是系统级服务，权限更高
- 已在 `setup_daily_news.sh` 中配置

### 2. 任务未执行

检查步骤：
1. 确认任务已加载：`launchctl list | grep dailynews`
2. 查看错误日志：`cat logs/daily_news_stderr.log`
3. 手动测试脚本：`./daily_news.sh`
4. 检查 `.env` 文件是否存在并配置正确

### 3. 飞书发送失败

检查：
1. `.env` 中的飞书配置是否正确
2. 网络是否正常
3. 查看 `logs/daily_news_python.log` 的错误信息

## 功能特性

✅ **完全自动化的每日新闻推送系统** (当前版本：v3.1)

> 📝 **版本历史**：详细的更新日志请查看 [CHANGELOG.md](../CHANGELOG.md#每日新闻功能改进)

### 核心功能
1. ✅ 集成 DuckDuckGo 搜索引擎（收集原始新闻）
2. ✅ 调用 **news-hao agent** 智能处理和翻译新闻
3. ✅ 新闻去重逻辑（基于历史记录）
4. ✅ 时间过滤（只推送最近的新闻）
5. ✅ 分类整理（AI 资讯、游戏资讯各最多 3 条）
6. ✅ 飞书富文本消息格式（支持链接跳转）
7. ✅ 自动化定时推送（每天早上 8:00）
8. ✅ 全中文输出（标题和摘要）

### 工作流程
```
DuckDuckGo 搜索
    ↓
收集原始新闻（英文/中文混合）
    ↓
调用 news-hao agent
    ├─ 智能翻译标题
    ├─ 提炼精炼摘要
    └─ 输出结构化 JSON
    ↓
格式化飞书消息
    ↓
发送到飞书
```

**搜索关键词（v3.0 优化）**：
- **AI 行业**（聚焦具体事件）：
  - OpenAI GPT announcement（产品发布）
  - Anthropic Claude release（产品发布）
  - AI regulation policy（政策法规）
  - large language model breakthrough（技术突破）
  - AI industry funding acquisition（投融资）
  - AI gaming game development（AI+游戏融合 ⭐）

- **游戏行业**（聚焦宏观和AI融合）：
  - game industry trends market（产业趋势）
  - gaming market revenue report（市场报告）
  - game development AI tools（AI+游戏融合 ⭐）
  - procedural generation AI gaming（AI+游戏融合 ⭐）
  - 游戏产业政策 市场趋势（政策和趋势）

**过滤规则（v3.1 强化）**：
- ⏰ **时间限制**：只保留最近 3 天内的新闻
- ❌ 过滤掉：新闻聚合网站、导航类页面
- ❌ 过滤掉：具体单个游戏的新闻
- ✅ 只保留：具体事件、产业宏观、AI+游戏融合

## 技术栈

- **Shell**：任务调度和环境管理
- **Python 3**：新闻收集和飞书 API 调用
- **DuckDuckGo Search**：原始新闻搜索引擎
- **news-hao agent**：新闻智能处理和翻译（Claude 3.5 Sonnet）
- **Anthropic API**：调用 Claude 模型
- **launchd**：macOS 定时任务（比 cron 更稳定）
- **飞书开放平台**：消息推送

## 架构

```
定时触发 (launchd - 每天 8:00)
    ↓
daily_news.sh (环境检查)
    ↓
daily_news_auto.py (主逻辑)
    ├─ 步骤1: DuckDuckGo 搜索原始新闻
    ├─ 步骤2: 去重处理（历史记录对比）
    ├─ 步骤3: 调用 news-hao agent
    │   ├─ 翻译标题为中文
    │   ├─ 提炼精炼摘要
    │   └─ 返回结构化 JSON
    ├─ 步骤4: 格式化飞书消息
    └─ 步骤5: 发送到飞书
    ↓
日志记录 (logs/) + 历史记录 (news_history.json)
```

## 日志位置

| 日志文件 | 用途 |
|---------|------|
| `logs/daily_news.log` | Shell 脚本执行记录 |
| `logs/daily_news_python.log` | Python 脚本详细日志 |
| `logs/daily_news_stdout.log` | 标准输出 |
| `logs/daily_news_stderr.log` | 错误输出 |
| `news_history.json` | 已发送新闻历史（去重用） |

## 相关文档

- [飞书开放平台文档](https://open.feishu.cn/document/)
- [macOS launchd 文档](https://developer.apple.com/library/archive/documentation/MacOSX/Conceptual/BPSystemStartup/Chapters/CreatingLaunchdJobs.html)

