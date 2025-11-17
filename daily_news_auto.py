#!/usr/bin/env python3
"""
每日新闻自动发送脚本
功能：自动收集 AI 和游戏行业新闻，通过 news-hao agent 整理并发送到飞书

版本：v3.1
作者：Claude Code
最后更新：2025-11-17
"""

import os
import sys
import json
import requests
from datetime import datetime, timedelta
import logging
from pathlib import Path
from typing import List, Dict, Optional
from dotenv import load_dotenv
from duckduckgo_search import DDGS
import time
import re
from anthropic import Anthropic

# ==================== 配置常量 ====================

# Claude API 配置
CLAUDE_MODEL = "claude-3-5-sonnet-20241022"
CLAUDE_MAX_TOKENS = 2000

# 新闻收集配置
MAX_SEARCH_RESULTS = 5  # 每个关键词搜索结果数
MAX_RAW_NEWS = 5  # 收集的原始新闻数量
MAX_PROCESSED_NEWS = 3  # news-hao 筛选后的新闻数量
NEWS_SUMMARY_LENGTH = 300  # 新闻摘要长度
TIME_RANGE_DAYS = 3  # 时间范围（天）

# 历史记录配置
MAX_HISTORY_SIZE = 100  # 保留的历史记录数量

# 搜索延迟配置
SEARCH_DELAY = 1  # 搜索请求间隔（秒）

# AI 新闻搜索关键词
AI_NEWS_QUERIES = [
    "OpenAI GPT announcement",
    "Anthropic Claude release",
    "AI regulation policy",
    "large language model breakthrough",
    "AI industry funding acquisition",
    "AI gaming game development",  # AI+游戏融合
]

# 游戏新闻搜索关键词
GAME_NEWS_QUERIES = [
    "game industry trends market",
    "gaming market revenue report",
    "game development AI tools",  # AI+游戏融合
    "procedural generation AI gaming",  # AI+游戏融合
    "游戏产业政策 市场趋势",
]

# 获取脚本所在目录
SCRIPT_DIR = Path(__file__).resolve().parent
os.chdir(SCRIPT_DIR)

# 加载环境变量
load_dotenv()

# 配置日志
log_dir = SCRIPT_DIR / "logs"
os.makedirs(log_dir, exist_ok=True)
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler(log_dir / "daily_news_python.log"),
        logging.StreamHandler()
    ]
)

# 飞书配置 - 从环境变量读取
FEISHU_APP_ID = os.getenv("FEISHU_APP_ID")
FEISHU_APP_SECRET = os.getenv("FEISHU_APP_SECRET")
FEISHU_USER_OPEN_ID = os.getenv("FEISHU_USER_OPEN_ID")

# Anthropic API 配置
ANTHROPIC_API_KEY = os.getenv("ANTHROPIC_AUTH_TOKEN") or os.getenv("ANTHROPIC_API_KEY")
ANTHROPIC_BASE_URL = os.getenv("ANTHROPIC_BASE_URL", "https://api.anthropic.com")

# 检查必需的环境变量
if not all([FEISHU_APP_ID, FEISHU_APP_SECRET, FEISHU_USER_OPEN_ID]):
    logging.error("错误：请在 .env 文件中配置飞书相关环境变量")
    logging.error("需要的变量：FEISHU_APP_ID, FEISHU_APP_SECRET, FEISHU_USER_OPEN_ID")
    sys.exit(1)

if not ANTHROPIC_API_KEY:
    logging.error("错误：请在 .env 文件中配置 ANTHROPIC_AUTH_TOKEN 或 ANTHROPIC_API_KEY")
    sys.exit(1)

# 历史记录文件
HISTORY_FILE = SCRIPT_DIR / "news_history.json"

def get_feishu_tenant_access_token():
    """获取飞书 tenant_access_token"""
    url = "https://open.feishu.cn/open-apis/auth/v3/tenant_access_token/internal"
    payload = {
        "app_id": FEISHU_APP_ID,
        "app_secret": FEISHU_APP_SECRET
    }

    try:
        response = requests.post(url, json=payload)
        response.raise_for_status()
        data = response.json()

        if data.get("code") == 0:
            return data["tenant_access_token"]
        else:
            logging.error(f"获取 token 失败: {data}")
            return None
    except Exception as e:
        logging.error(f"获取 token 异常: {e}")
        return None

def send_to_feishu(token, content):
    """发送消息到飞书"""
    url = "https://open.feishu.cn/open-apis/im/v1/messages"
    params = {"receive_id_type": "open_id"}
    headers = {
        "Authorization": f"Bearer {token}",
        "Content-Type": "application/json"
    }
    payload = {
        "receive_id": FEISHU_USER_OPEN_ID,
        "msg_type": "post",
        "content": content
    }

    try:
        response = requests.post(url, params=params, headers=headers, json=payload)
        response.raise_for_status()
        data = response.json()

        if data.get("code") == 0:
            logging.info("消息发送成功")
            return True
        else:
            logging.error(f"消息发送失败: {data}")
            return False
    except Exception as e:
        logging.error(f"消息发送异常: {e}")
        return False

def load_history():
    """加载已发送新闻历史"""
    if os.path.exists(HISTORY_FILE):
        try:
            with open(HISTORY_FILE, 'r', encoding='utf-8') as f:
                return json.load(f)
        except:
            return {"sent_news": []}
    return {"sent_news": []}

def save_history(history):
    """保存新闻历史"""
    with open(HISTORY_FILE, 'w', encoding='utf-8') as f:
        json.dump(history, f, ensure_ascii=False, indent=2)

def is_news_sent(title, history):
    """检查新闻是否已发送"""
    return title in history.get("sent_news", [])

def mark_news_sent(title: str, history: Dict) -> None:
    """
    标记新闻为已发送
    
    Args:
        title: 新闻标题
        history: 历史记录字典
    """
    if "sent_news" not in history:
        history["sent_news"] = []
    history["sent_news"].append(title)
    # 只保留最近的历史记录
    history["sent_news"] = history["sent_news"][-MAX_HISTORY_SIZE:]

def search_news(query, max_results=10):
    """使用 DuckDuckGo 搜索新闻"""
    try:
        with DDGS() as ddgs:
            results = list(ddgs.text(query, max_results=max_results))
            logging.info(f"搜索 '{query}' 找到 {len(results)} 条结果")
            return results
    except Exception as e:
        logging.error(f"搜索失败 '{query}': {e}")
        return []

def extract_date_from_text(text):
    """从文本中提取日期"""
    # 匹配常见日期格式
    patterns = [
        r'202[3-5][-/年](?:0?[1-9]|1[0-2])[-/月](?:0?[1-9]|[12][0-9]|3[01])[日号]?',  # 2025-11-17, 2025年11月17日
        r'(?:0?[1-9]|1[0-2])[-/](?:0?[1-9]|[12][0-9]|3[01])[-/]202[3-5]',  # 11/17/2025
        r'(?:今天|昨天|前天)',  # 相对日期
    ]
    
    for pattern in patterns:
        match = re.search(pattern, text)
        if match:
            return match.group(0)
    return None

def is_recent_news(news_item, days=3):
    """判断新闻是否在最近N天内"""
    # 简单判断：如果标题或摘要包含时间相关词汇
    text = (news_item.get('title', '') + ' ' + news_item.get('body', '')).lower()
    
    # 时间关键词
    recent_keywords = ['today', 'yesterday', '今天', '昨天', '前天', '小时前', 'hours ago', 
                      'days ago', '天前', 'this week', '本周', '最新', 'latest', 'breaking']
    
    # 如果包含最近的时间词汇，认为是最近的新闻
    if any(keyword in text for keyword in recent_keywords):
        return True
    
    # 提取日期
    date_str = extract_date_from_text(text)
    if date_str:
        # 如果找到明确日期，进一步判断（这里简化处理，认为是最近的）
        return True
    
    # 默认认为搜索结果都是比较新的
    return True

def filter_and_deduplicate_news(news_list, history, max_count=3):
    """过滤和去重新闻"""
    filtered = []
    seen_titles = set()
    
    for news in news_list:
        title = news.get('title', '').strip()
        
        # 跳过空标题
        if not title:
            continue
        
        # 去重：标题相似度检查
        title_lower = title.lower()
        if title_lower in seen_titles:
            continue
        
        # 检查是否已发送
        if is_news_sent(title, history):
            logging.info(f"跳过已发送新闻: {title}")
            continue
        
        # 检查是否是最近的新闻
        if not is_recent_news(news):
            logging.info(f"跳过非最近新闻: {title}")
            continue
        
        seen_titles.add(title_lower)
        filtered.append(news)
        
        # 达到最大数量
        if len(filtered) >= max_count:
            break
    
    return filtered

def collect_ai_news(history: Dict) -> List[Dict]:
    """
    收集 AI 行业新闻 - 聚焦具体事件和产业动态
    
    Args:
        history: 历史记录字典
        
    Returns:
        过滤后的新闻列表
    """
    all_news = []
    for query in AI_NEWS_QUERIES:
        results = search_news(query, max_results=MAX_SEARCH_RESULTS)
        all_news.extend(results)
        time.sleep(SEARCH_DELAY)  # 避免请求过快
    
    return filter_and_deduplicate_news(all_news, history, max_count=MAX_RAW_NEWS)

def collect_game_news(history: Dict) -> List[Dict]:
    """
    收集游戏行业新闻 - 聚焦产业宏观和AI融合
    
    Args:
        history: 历史记录字典
        
    Returns:
        过滤后的新闻列表
    """
    all_news = []
    for query in GAME_NEWS_QUERIES:
        results = search_news(query, max_results=MAX_SEARCH_RESULTS)
        all_news.extend(results)
        time.sleep(SEARCH_DELAY)  # 避免请求过快
    
    return filter_and_deduplicate_news(all_news, history, max_count=MAX_RAW_NEWS)

def call_news_hao_to_process(raw_news_list: List[Dict], news_type: str = "ai") -> List[Dict]:
    """
    调用 news-hao agent 来处理和翻译新闻
    
    Args:
        raw_news_list: 原始新闻列表，每条包含 title, href, body
        news_type: 新闻类型，"ai" 或 "game"
    
    Returns:
        处理后的新闻列表（中文标题和摘要）
    """
    if not raw_news_list:
        return []
    
    try:
        # 创建 Anthropic 客户端
        client = Anthropic(api_key=ANTHROPIC_API_KEY, base_url=ANTHROPIC_BASE_URL)
        
        # 构建新闻数据
        news_data = []
        for i, news in enumerate(raw_news_list, 1):
            news_data.append({
                "序号": i,
                "原始标题": news.get('title', ''),
                "链接": news.get('href', ''),
                "摘要": news.get('body', '')[:NEWS_SUMMARY_LENGTH]  # 使用配置常量
            })
        
        # 获取当前日期和N天前的日期
        today = datetime.now().strftime("%Y年%m月%d日")
        days_ago = (datetime.now() - timedelta(days=TIME_RANGE_DAYS)).strftime("%Y年%m月%d日")
        
        # 根据新闻类型定制要求
        if news_type == "game":
            specific_requirements = f"""
特别要求（游戏行业）：
- **时间要求**：只保留 {days_ago} 到 {today} 这{TIME_RANGE_DAYS}天内的新闻，过滤掉更早的新闻
- 必须过滤掉具体单个游戏的新闻（如某个游戏的更新、DLC等）
- 只保留产业宏观层面的新闻：市场趋势、政策变化、技术突破、商业模式创新
- 重点关注：AI在游戏开发中的应用、游戏产业并购、平台政策、市场数据报告
- 如果是AI与游戏融合的新闻，优先保留"""
        else:
            specific_requirements = f"""
特别要求（AI行业）：
- **时间要求**：只保留 {days_ago} 到 {today} 这{TIME_RANGE_DAYS}天内的新闻，过滤掉更早的新闻
- 只保留具体的产品发布、技术突破、政策法规、投融资等实质性新闻
- 重点关注：大模型进展、AI应用落地、AI监管政策、AI公司动态
- 如果是AI与游戏融合的新闻，优先保留"""
        
        # 构建 prompt
        prompt = f"""请帮我筛选和整理以下新闻，只保留有价值的具体新闻事件。

原始新闻数据：
{json.dumps(news_data, ensure_ascii=False, indent=2)}

{specific_requirements}

请以 JSON 格式返回筛选后的新闻（最多{MAX_PROCESSED_NEWS}条最有价值的）：
[
  {{
    "title": "中文标题（翻译或优化）",
    "url": "原始链接",
    "summary": "50字以内的精炼摘要，突出核心价值"
  }}
]

严格过滤规则：
1. **时间要求（最重要）**：必须是 {days_ago} 到 {today} 这{TIME_RANGE_DAYS}天内的新闻
   - 从标题、摘要中判断发布时间
   - 如果无法确定时间，优先选择包含"latest"、"今天"、"最新"等词汇的
   - 果断过滤掉明显是旧闻的内容
2. **必须过滤掉**：新闻聚合网站（如"XX日报"、"XX资讯"、"新闻中心"等）
3. **必须过滤掉**：导航类、列表类页面
4. **只保留**：具体的新闻事件，有明确时间、主体、事件的报道
5. 标题必须翻译成简体中文
6. 摘要要突出"为什么重要"、"有什么影响"
7. 只返回 JSON 数组，不要其他文字"""
        
        # 调用 news-hao（通过 system prompt 指定身份）
        system_prompt = """你是新闻hao，专业的行业资讯分析师。专注于AI和游戏行业的深度洞察与趋势追踪。

你的职责：
- 信息采集：筛选行业最新动态，覆盖技术突破、市场变化、产品发布
- 内容分析：从海量信息中提炼关键洞察
- 结构化输出：生成清晰的资讯报告

所有回复必须使用简体中文。"""
        
        logging.info("调用 news-hao 处理新闻...")
        response = client.messages.create(
            model=CLAUDE_MODEL,
            max_tokens=CLAUDE_MAX_TOKENS,
            system=system_prompt,
            messages=[{
                "role": "user",
                "content": prompt
            }]
        )
        
        # 解析响应
        content = response.content[0].text.strip()
        logging.info(f"news-hao 响应：{content[:200]}...")
        
        # 提取 JSON（可能包含在 ```json ``` 代码块中）
        if '```json' in content:
            content = content.split('```json')[1].split('```')[0].strip()
        elif '```' in content:
            content = content.split('```')[1].split('```')[0].strip()
        
        processed_news = json.loads(content)
        logging.info(f"news-hao 成功处理 {len(processed_news)} 条新闻")
        
        return processed_news
        
    except Exception as e:
        logging.error(f"调用 news-hao 失败: {e}")
        # 如果失败，返回原始新闻（不翻译）
        return [{
            "title": news.get('title', ''),
            "url": news.get('href', ''),
            "summary": news.get('body', '')[:100] + '...'
        } for news in raw_news_list]

def format_news_for_feishu(ai_news, game_news):
    """
    格式化新闻为飞书消息格式
    
    Args:
        ai_news: AI 新闻列表，每条包含 title, url, summary（已是中文）
        game_news: 游戏新闻列表，每条包含 title, url, summary（已是中文）
    """
    today = datetime.now().strftime("%Y年%m月%d日")
    
    # 注意：不要在 content 中重复标题，因为 title 字段会单独显示
    content_lines = []
    
    # AI 新闻部分
    if ai_news:
        content_lines.append([{"tag": "text", "text": "🤖 AI行业资讯", "style": ["bold"]}])
        content_lines.append([{"tag": "text", "text": ""}])
        
        for i, news in enumerate(ai_news, 1):
            title = news.get('title', '无标题')
            url = news.get('url', '')
            summary = news.get('summary', '')
            
            content_lines.append([
                {"tag": "text", "text": f"{i}. "},
                {"tag": "a", "text": title, "href": url}
            ])
            if summary:
                content_lines.append([{"tag": "text", "text": f"   {summary}"}])
            content_lines.append([{"tag": "text", "text": ""}])
    else:
        content_lines.append([{"tag": "text", "text": "🤖 AI行业资讯：暂无最新资讯"}])
        content_lines.append([{"tag": "text", "text": ""}])
    
    # 游戏新闻部分
    if game_news:
        content_lines.append([{"tag": "text", "text": "🎮 游戏行业资讯", "style": ["bold"]}])
        content_lines.append([{"tag": "text", "text": ""}])
        
        for i, news in enumerate(game_news, 1):
            title = news.get('title', '无标题')
            url = news.get('url', '')
            summary = news.get('summary', '')
            
            content_lines.append([
                {"tag": "text", "text": f"{i}. "},
                {"tag": "a", "text": title, "href": url}
            ])
            if summary:
                content_lines.append([{"tag": "text", "text": f"   {summary}"}])
            content_lines.append([{"tag": "text", "text": ""}])
    else:
        content_lines.append([{"tag": "text", "text": "🎮 游戏行业资讯：暂无最新资讯"}])
        content_lines.append([{"tag": "text", "text": ""}])
    
    # 添加底部信息
    content_lines.append([{"tag": "text", "text": "---"}])
    content_lines.append([{"tag": "text", "text": "💡 由 news-hao 自动整理 | Claude Code"}])
    
    return json.dumps({
        "zh_cn": {
            "title": f"📰 {today} AI与游戏行业资讯",
            "content": content_lines
        }
    })

def collect_and_send_news():
    """收集并发送新闻"""
    logging.info("开始收集新闻...")

    # 获取飞书 token
    token = get_feishu_tenant_access_token()
    if not token:
        logging.error("无法获取飞书 token，任务终止")
        return False

    # 加载历史记录
    history = load_history()

    # 步骤 1: 收集原始 AI 新闻
    logging.info("正在收集 AI 行业新闻...")
    raw_ai_news = collect_ai_news(history)
    logging.info(f"收集到 {len(raw_ai_news)} 条 AI 原始新闻")

    # 步骤 2: 收集原始游戏新闻
    logging.info("正在收集游戏行业新闻...")
    raw_game_news = collect_game_news(history)
    logging.info(f"收集到 {len(raw_game_news)} 条游戏原始新闻")

    # 如果没有新闻，发送提示消息
    if not raw_ai_news and not raw_game_news:
        logging.warning("未找到新的新闻")
        today = datetime.now().strftime("%Y年%m月%d日")
        content = json.dumps({
            "zh_cn": {
                "title": f"📰 {today} AI与游戏行业资讯",
                "content": [
                    [{"tag": "text", "text": "💤 今日暂无新的资讯更新"}],
                    [{"tag": "text", "text": ""}],
                    [{"tag": "text", "text": "提示：可能是今日还未有重大新闻，或已发送过相关资讯"}]
                ]
            }
        })
    else:
        # 步骤 3: 调用 news-hao 处理和翻译新闻
        logging.info("调用 news-hao 处理新闻...")
        ai_news = call_news_hao_to_process(raw_ai_news, news_type="ai") if raw_ai_news else []
        game_news = call_news_hao_to_process(raw_game_news, news_type="game") if raw_game_news else []
        logging.info(f"news-hao 处理完成：AI {len(ai_news)} 条，游戏 {len(game_news)} 条")
        
        # 步骤 4: 格式化新闻
        content = format_news_for_feishu(ai_news, game_news)

    # 步骤 5: 发送消息
    success = send_to_feishu(token, content)

    if success:
        # 标记原始新闻为已发送（使用原始标题）
        for news in raw_ai_news + raw_game_news:
            mark_news_sent(news.get('title', ''), history)
        
        # 保存历史
        save_history(history)
        logging.info("新闻发送完成")
        return True
    else:
        logging.error("新闻发送失败")
        return False

if __name__ == "__main__":
    try:
        success = collect_and_send_news()
        sys.exit(0 if success else 1)
    except Exception as e:
        logging.error(f"脚本执行异常: {e}")
        sys.exit(1)
