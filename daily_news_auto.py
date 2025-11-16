#!/usr/bin/env python3
"""
每日新闻自动发送脚本
功能：自动收集 AI 和游戏行业新闻，发送到飞书
"""

import os
import sys
import json
import requests
from datetime import datetime, timedelta
import logging
from pathlib import Path
from dotenv import load_dotenv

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

# 检查必需的环境变量
if not all([FEISHU_APP_ID, FEISHU_APP_SECRET, FEISHU_USER_OPEN_ID]):
    logging.error("错误：请在 .env 文件中配置飞书相关环境变量")
    logging.error("需要的变量：FEISHU_APP_ID, FEISHU_APP_SECRET, FEISHU_USER_OPEN_ID")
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

def mark_news_sent(title, history):
    """标记新闻为已发送"""
    if "sent_news" not in history:
        history["sent_news"] = []
    history["sent_news"].append(title)
    # 只保留最近100条记录
    history["sent_news"] = history["sent_news"][-100:]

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

    # TODO: 这里需要实现新闻收集逻辑
    # 目前作为占位符，实际需要调用搜索 API 或 MCP 服务

    # 示例消息
    today = datetime.now().strftime("%Y年%m月%d日")
    content = json.dumps({
        "zh_cn": {
            "title": f"📰 {today} AI与游戏行业资讯",
            "content": [
                [{"tag": "text", "text": "⚠️ 自动化脚本正在开发中", "style": ["bold"]}],
                [{"tag": "text", "text": ""}],
                [{"tag": "text", "text": "新闻收集功能即将上线，敬请期待！"}]
            ]
        }
    })

    # 发送消息
    success = send_to_feishu(token, content)

    if success:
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
