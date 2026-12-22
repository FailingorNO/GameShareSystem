#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
生成 GameShare 的演示数据 sql/seed.sql。

脚本用确定性的 PBKDF2 盐值生成演示账号密码摘要，并模拟积分账本，
确保 users.points 与 point_ledgers 的最终余额严格一致。
运行：python scripts/generate_seed.py
"""
from __future__ import annotations

import base64
import hashlib
import os
from collections import defaultdict

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "sql", "seed.sql")


class Raw(str):
    """标记一段应原样写入 SQL 的表达式，而不是字符串字面量。"""


def q(value):
    if value is None:
        return "NULL"
    if isinstance(value, (int, float)):
        return str(value)
    if isinstance(value, Raw):
        return str(value)
    return "'" + str(value).replace("\\", "\\\\").replace("'", "''") + "'"


def ts(minutes_ago):
    return Raw(f"DATE_SUB(NOW(), INTERVAL {int(minutes_ago)} MINUTE)")


def excerpt(text, limit=46):
    text = " ".join(text.split())
    return text if len(text) <= limit else text[:limit] + "…"


def password_hash(password, username):
    salt = hashlib.sha256(("gameshare-demo:" + username).encode("utf-8")).digest()[:16]
    dk = hashlib.pbkdf2_hmac("sha256", password.encode("utf-8"), salt, 120000, 32)
    return "pbkdf2$120000$%s$%s" % (
        base64.b64encode(salt).decode("ascii"),
        base64.b64encode(dk).decode("ascii"),
    )


def insert(table, columns, rows):
    lines = [f"INSERT INTO `{table}` ({', '.join('`' + c + '`' for c in columns)}) VALUES"]
    for i, row in enumerate(rows):
        lines.append("  (" + ", ".join(q(v) for v in row) + ")" + (";" if i == len(rows) - 1 else ","))
    return "\n".join(lines) + "\n"


# ---------------------------------------------------------------------------
# 用户
# ---------------------------------------------------------------------------
users = [
    # id, username, nickname, email, role, password, status, bio, created, logins, last_login
    (1, "admin", "星屿管理员", "admin@gameshare.local", "ADMIN", "Admin@123456", "ACTIVE",
     "维护社区秩序，也和大家一起聊游戏。", 50000, 42, 60),
    (2, "linxiaoyu", "林间小鱼", "linxiaoyu@example.com", "USER", "User@123456", "ACTIVE",
     "偏爱开放世界与叙事游戏，偶尔写点开荒攻略。", 44000, 16, 180),
    (3, "chenmo", "陈默不沉默", "chenmo@example.com", "USER", "User@123456", "ACTIVE",
     "主玩辅助，快乐开黑，拒绝压力。", 36000, 12, 300),
    (4, "mochi", "麻薯团子", "mochi@example.com", "USER", "User@123456", "ACTIVE",
     "独立游戏爱好者，猫比游戏重要。", 32000, 18, 120),
    (5, "northwind", "北风过境", "northwind@example.com", "USER", "User@123456", "ACTIVE",
     "深渊常驻选手，偶尔折腾桌面外设。", 26000, 9, 360),
    (6, "nightowl", "夜猫子阿七", "nightowl@example.com", "USER", "User@123456", "ACTIVE",
     "只在深夜上线，喜欢发现冷门支线。", 17300, 7, 240),
    (7, "ghostplayer", "幽灵玩家", "ghostplayer@example.com", "USER", "User@123456", "DISABLED",
     "该账号因违反社区规范已被停用。", 20000, 3, 1560),
]
user_by_id = {u[0]: u for u in users}

# ---------------------------------------------------------------------------
# 分类与标签
# ---------------------------------------------------------------------------
categories = [
    (1, "攻略心得", "guides", "🧭", "通关路线、配装与进阶技巧", "violet", 10),
    (2, "游戏评测", "reviews", "🎯", "新游体验与真诚推荐", "amber", 20),
    (3, "开黑交友", "teams", "🎧", "找到同频队友，快乐上分", "cyan", 30),
    (4, "硬件外设", "gear", "🖥️", "装备、桌面与外设分享", "blue", 40),
    (5, "同人创作", "creations", "🎨", "同人图、故事与游戏文化", "rose", 50),
    (6, "闲聊杂谈", "chat", "💬", "游戏内外的日常与脑洞", "emerald", 60),
]

tag_names = [
    "星海边境", "新手攻略", "开荒路线", "开黑", "组队", "独立游戏", "游戏评测", "治愈系",
    "深渊", "低配阵容", "攻略", "桌面改造", "外设", "电竞房", "键位设置", "支线收集",
    "潮汐回响", "日常", "同人创作", "风之旅人", "插画",
]
tag_by_name = {name: i + 1 for i, name in enumerate(tag_names)}

# ---------------------------------------------------------------------------
# 帖子
# ---------------------------------------------------------------------------
posts = [
    {
        "id": 1, "uid": 2, "cat": 1,
        "title": "《星海边境》开荒两周，我整理了这份不踩坑的新手路线",
        "tags": ["星海边境", "新手攻略", "开荒路线"],
        "images": ["/static/img/seed/starfront.svg", "/static/img/seed/route-map.svg"],
        "status": "APPROVED", "created": 8640, "reviewed": 8420, "views": 428,
        "reject": None,
        "content": """开荒《星海边境》两周，踩过的坑比跃迁次数还多。这篇把路线、资源点和配装顺序一次讲清楚，准备入坑的朋友可以直接抄作业。

【第一段：落地舱 → 灯塔港】
优先点亮灯塔传送点，再回头清支线。不要一开始就追着主线跑，港口铁匠的“轻量推进器”能让你少绕至少三小时的路。

【第二段：资源分配】
前期星尘只升推进器和扫描仪，武器够用就行。隐藏补给点通常藏在断桥下方或高塔背面，看到发蓝光的藤蔓记得下去看看。

【第三段：第三章隐藏路线】
从灯塔右侧断桥跳下，沿岩壁落到第二层平台。带上两个氧气罐，在洞口等潮汐退去后进入，可以拿到“旧航标”和一张稀有蓝图。

最后提醒：每周五刷新的潮汐事件会改变部分地形，路线不是永远固定。祝大家都能顺利抵达星海尽头！""",
    },
    {
        "id": 2, "uid": 3, "cat": 3,
        "title": "周末开黑车队招人｜主玩辅助，脾气好不压力",
        "tags": ["开黑", "组队", "星海边境"],
        "images": ["/static/img/seed/party.svg"],
        "status": "APPROVED", "created": 5900, "reviewed": 5640, "views": 186,
        "reject": None,
        "content": """坐标：星海边境 · 周末晚间车队
时间：周六、周日 20:00 - 23:00（可只来一小时，不强制全勤）
位置：主玩辅助，也能补位，段位要求不高，听指挥、愿意沟通就行。

我们不追求连胜，更不喜欢打完复盘甩锅。希望你是：
• 开麦可以，不方便开麦也没关系，打字沟通同样欢迎；
• 不压力队友，不挂机，不恶意抢资源；
• 遇到新人愿意多讲两句，而不是一句“这都不会”结束。

有意向的朋友可以在评论区留一下常玩位置和在线时间，或者直接关注我，上线看到就会回关。车队位置有限，先到先得，但气氛永远比段位重要～""",
    },
    {
        "id": 3, "uid": 4, "cat": 2,
        "title": "今年最让我惊喜的独立游戏：一场写给旧时光的情书",
        "tags": ["独立游戏", "游戏评测", "治愈系"],
        "images": ["/static/img/seed/indie.svg"],
        "status": "APPROVED", "created": 4500, "reviewed": 4200, "views": 352,
        "reject": None,
        "content": """这几年玩过不少大制作，但年底回看，最想认真写一写的反而是这款只有五个小时流程的独立游戏《旧日车站》。

故事从一个停运的小站开始：主角在雨夜等一班不会再来的列车，却意外收到了一封寄给十年前的自己的信。游戏没有复杂的战斗和数值，更多时候是在月台、候车室和旧铁轨之间慢慢走，和站台上的人聊几句，然后捡起他们遗落的物件。

真正打动我的是它的克制。配乐只在几个关键时刻出现，最后一幕钢琴响起的时候，前面所有看似平淡的对话都有了回声。通关后我在标题界面坐了很久，像刚和一位老朋友道别。

如果你也喜欢《去月球》《风之旅人》这类重情绪体验的作品，很推荐试一试。流程不长，建议留一个不被打扰的晚上，戴上耳机慢慢玩。""",
    },
    {
        "id": 4, "uid": 5, "cat": 1,
        "title": "手残党也能冲！深渊 12 层低配阵容与走位细节",
        "tags": ["深渊", "低配阵容", "攻略"],
        "images": ["/static/img/seed/abyss.svg"],
        "status": "APPROVED", "created": 3000, "reviewed": 2700, "views": 274,
        "reject": None,
        "content": """深渊 12 层卡了三天，换了几套阵容后发现低配也能稳定满星，关键是别贪输出。

【阵容】主 C 用活动送的雷系弓手（0 命即可），副 C 带开局四星火法，辅助位选择增伤 + 护盾，奶妈用三星水奶。武器优先堆充能，不需要专武。

【上半】开场先清两侧小怪，避免它们给精英叠盾。精英抬手动作很明显，看到蓝光就横向闪避，不要往后翻，容易踩到边缘。

【下半】留好大招进第二波，boss 第一次蓄力时用护盾硬吃，第二次必须打断。只要循环不乱，剩 30 秒左右就能结束。

希望对同样卡关的朋友有帮助。面板和圣遗物词条我放在评论区置顶，欢迎大家交流更好的打法。""",
    },
    {
        "id": 5, "uid": 2, "cat": 4,
        "title": "桌面改造计划：百元预算也能拥有的氛围感电竞角",
        "tags": ["桌面改造", "外设", "电竞房"],
        "images": ["/static/img/seed/setup.svg", "/static/img/seed/setup2.svg"],
        "status": "APPROVED", "created": 1620, "reviewed": 1440, "views": 238,
        "reject": None,
        "content": """搬进新房间后一直想收拾一个舒服的游戏角落，但预算有限，最后总共花了不到 300 元，效果比想象中好很多。

① 桌面：原有的白色书桌不换，加了一张灰色毛毡桌垫，键盘声会小很多，冬天手腕也不冰。
② 灯光：屏幕挂灯负责照明，桌后贴一条暖色灯带，晚上关大灯只开这两盏，氛围感立刻出来。
③ 收纳：显示器增高架下面放掌机和手柄，线材全部用魔术贴绑在桌腿后面，桌面只留键鼠和一个小盆栽。
④ 装饰：洞洞板是二手淘的，挂了耳机、徽章和几张游戏明信片，零碎小物终于有地方放。

给想改造的朋友一个建议：先做减法，再买新东西。把桌面清空，列出来每天真正会用到的东西，剩下的收进抽屉，往往不用花很多钱就能看起来清爽很多。""",
    },
    {
        "id": 6, "uid": 3, "cat": 6,
        "title": "分享一套自用的键位设置，欢迎交流",
        "tags": ["键位设置", "外设"],
        "images": [],
        "status": "PENDING", "created": 150, "reviewed": None, "views": 0,
        "reject": None,
        "content": """最近把常用的几个键位重新排了一遍，把技能、互动和背包都挪到了左手更容易够到的位置。用了一周，手指确实没那么累了。

主要改动：
• 交互从 F 改到 E，减少手指跨度；
• 闪避放到鼠标侧键，紧急情况下反应更快；
• 背包从 Tab 改到 ` 键，避免战斗中误触；
• 截图快捷键保留，终于不会漏掉好看的过场。

适应期大概三天，前几局可能会按错，过了就回不去了。等我再整理一下完整键位图，之后补在评论里，也欢迎大家分享自己的方案。""",
    },
    {
        "id": 7, "uid": 6, "cat": 1,
        "title": "星海边境新版本「潮汐回响」支线全收集路线（持续更新）",
        "tags": ["星海边境", "支线收集", "潮汐回响"],
        "images": [],
        "status": "PENDING", "created": 55, "reviewed": None, "views": 0,
        "reject": None,
        "content": """新版本「潮汐回响」上线后，星海边境多了不少限时支线。昨晚花了三个小时把潮汐港到雾礁群岛的支线跑了一遍，整理了一条比较顺的收集路线。

建议从潮汐港北侧码头出发，先触发老船长的支线，再沿着退潮后的礁石一路向东。途中三个漂流瓶分别位于：断桥下的木箱旁、雾礁灯塔二层、以及最东侧沉船甲板上。全部收集后回到港口交付，可以拿到限定头像框和一段隐藏剧情。

注意部分支线只在游戏内夜晚出现，如果发现 NPC 不在原地，可以先去做别的任务，等天黑再回来。后续如果发现更优路线，我会继续更新在评论区。""",
    },
    {
        "id": 8, "uid": 6, "cat": 6,
        "title": "随便发点东西",
        "tags": ["日常"],
        "images": [],
        "status": "REJECTED", "created": 1380, "reviewed": 1240, "views": 2,
        "reject": "标题和正文信息过于简略，请补充具体内容后重新提交。",
        "content": "随便发点东西",
    },
    {
        "id": 9, "uid": 4, "cat": 5,
        "title": "画了一张《风之旅人》同人：如果风也有形状",
        "tags": ["同人创作", "风之旅人", "插画"],
        "images": ["/static/img/seed/art.svg", "/static/img/seed/art-detail.svg"],
        "status": "APPROVED", "created": 620, "reviewed": 480, "views": 216,
        "reject": None,
        "content": """“如果风也有形状，会是什么样子？”
画这张同人时的灵感来自《风之旅人》里最后的雪山。一直觉得游戏里那些没有台词的相遇很浪漫：你们不知道彼此是谁，却默契地并肩走过一段路。

用了暖金和雾蓝做主色，把围巾画成一条流动的光带，希望它能替旅人记住沿途的风声。画了大概六个晚上，线稿改了三版，最后决定保留一些不那么规整的笔触。

原图会放在第一张，细节图在第二张。欢迎拿去当壁纸，转载请注明出处就好。也欢迎在评论区聊聊你最喜欢的游戏瞬间～""",
    },
]
post_by_id = {p["id"]: p for p in posts}

# ---------------------------------------------------------------------------
# 点赞、收藏、关注
# ---------------------------------------------------------------------------
# (post_id, liker_id, minutes_ago)
likes = [
    (1, 3, 8000), (1, 4, 7600), (1, 5, 6500), (1, 6, 1200),
    (2, 2, 5400), (2, 4, 5000), (2, 5, 3900),
    (3, 2, 4000), (3, 3, 3600), (3, 5, 3300), (3, 6, 1400),
    (4, 2, 2500), (4, 3, 2200), (4, 4, 1500),
    (5, 3, 1300), (5, 4, 1100), (5, 5, 800),
    (9, 2, 420), (9, 5, 300), (9, 6, 200),
]
# (user_id, post_id, minutes_ago)
favorites = [
    (3, 1, 8100), (4, 1, 7200), (5, 1, 6200), (6, 1, 1100),
    (2, 3, 3800), (6, 3, 1300),
    (2, 4, 2300), (4, 4, 1400),
    (5, 5, 700),
    (3, 9, 400), (6, 9, 180),
]
follows = [
    (3, 2, 5800), (2, 4, 3600), (4, 2, 4896),
    (5, 3, 3888), (5, 2, 3500), (6, 2, 2016),
]

# ---------------------------------------------------------------------------
# 评论与楼中楼
# ---------------------------------------------------------------------------
comments = [
    # id, post, user, root, parent, reply_to, content, created, status
    (1, 1, 3, None, None, None, "刚好准备入坑，这份路线太及时了！想问一下第三章的隐藏补给点需要什么前置吗？", 5760, "VISIBLE"),
    (2, 1, 2, 1, 1, 3, "不需要前置，沿着灯塔右侧的断桥跳下去就能看到，记得带两个氧气罐～", 5600, "VISIBLE"),
    (3, 1, 3, 1, 2, 2, "收到！今晚就去试试，谢谢鱼姐！", 5480, "VISIBLE"),
    (4, 1, 4, None, None, None, "已收藏，周末开荒就照着这个走。", 4320, "VISIBLE"),
    (5, 2, 5, None, None, None, "周末晚上八点有空，主玩输出，可以来吗？", 4440, "VISIBLE"),
    (6, 2, 3, 5, 5, 5, "当然可以，缺的就是输出位，先加个关注～", 4200, "VISIBLE"),
    (7, 3, 2, None, None, None, "玩到结局那一段真的鼻子一酸，配乐太犯规了。", 3168, "VISIBLE"),
    (8, 3, 4, 7, 7, 2, "我也是！尤其是最后一幕钢琴响起来的时候。", 3000, "VISIBLE"),
    (9, 4, 4, None, None, None, "低配阵容也能过！我的辅助终于不用坐冷板凳了。", 1440, "VISIBLE"),
    (10, 9, 6, None, None, None, "配色好温柔，已设为壁纸。", 360, "VISIBLE"),
    (11, 2, 6, None, None, None, "这车队看起来也不怎么样，别浪费时间了，想上分还是找代练吧。", 120, "VISIBLE"),
    (12, 3, 7, None, None, None, "这游戏画面也就那样，吹的人是不是没玩过好游戏？", 2880, "REMOVED"),
]
comment_by_id = {c[0]: c for c in comments}

comment_likes = {
    1: [2, 4, 5], 2: [3, 4, 5, 6], 3: [2], 4: [2, 3], 5: [2, 3],
    6: [5], 7: [3, 4], 8: [2], 9: [5], 10: [4], 11: [], 12: [],
}

# ---------------------------------------------------------------------------
# 积分规则、商城商品
# ---------------------------------------------------------------------------
rules = [
    ("REGISTER_LOGIN", "首次登录奖励", 100, None, 1, "首次注册并登录成功，赠送 100 积分。", 10),
    ("DAILY_CHECKIN", "每日签到", 10, 1, 1, "每天签到一次，每次 +10 积分，按自然日计算。", 20),
    ("PUBLISH_POST", "发布帖子", 5, 5, 1, "成功发布一篇帖子奖励 5 积分，每日最多奖励 5 次；编辑、删除不重复发分。", 30),
    ("LIKE_POST", "点赞他人", 1, 30, 1, "首次点赞他人帖子奖励 1 积分，取消后再次点赞不重复奖励，每日最多 30 次。", 40),
    ("POST_LIKED", "帖子被点赞", 2, 30, 1, "你的帖子首次被其他玩家点赞时奖励 2 积分，每日最多 30 次。", 50),
]

products = [
    # id, name, type, desc, price, icon, style_key, initial_stock, status, sort
    (1, "星海旅人", "TITLE", "把星海间的浪漫别在名字旁，低调又特别。", 120, "✦", "violet", 500, "ON_SALE", 10),
    (2, "攻略大师", "TITLE", "金色称号，献给每一位乐于分享经验的玩家。", 160, "◆", "amber", 500, "ON_SALE", 20),
    (3, "霓虹夜行者", "TITLE", "来自赛博夜色的独特标识，冷峻又醒目。", 180, "◈", "cyan", 500, "ON_SALE", 30),
    (4, "初心冒险家", "BADGE", "每一位冒险者的起点，记录你来到社区的第一天。", 60, "✧", "mint", 500, "ON_SALE", 40),
    (5, "人气之星", "BADGE", "闪耀在社区里的明星徽章，为有趣的灵魂点亮。", 100, "★", "gold", 500, "ON_SALE", 50),
    (6, "派对发起人", "BADGE", "为每一次开黑与相聚举杯，车队灵魂人物专属。", 80, "♪", "rose", 500, "ON_SALE", 60),
    (7, "摸鱼艺术家", "TITLE", "认真游戏，也认真休息。送给懂得松弛感的你。", 90, "☁", "mint", 500, "ON_SALE", 70),
    (8, "攻略猎人", "BADGE", "敏锐发现每一个隐藏机制，属于探索者的徽章。", 140, "⌖", "cyan", 500, "ON_SALE", 80),
]
product_by_id = {p[0]: p for p in products}

# ---------------------------------------------------------------------------
# 积分账本模拟
# ---------------------------------------------------------------------------
events = defaultdict(list)
seq_counter = {"n": 0}


def event(uid, minutes, source, label, delta, biz_type, biz_id, desc, idem):
    seq_counter["n"] += 1
    events[uid].append({
        "minutes": minutes, "seq": seq_counter["n"], "source": source, "label": label,
        "delta": delta, "biz_type": biz_type, "biz_id": biz_id, "desc": desc, "idem": idem,
    })


# 首次登录奖励（演示账号均已领取）
for u in users:
    uid, username, created = u[0], u[1], u[8]
    event(uid, created, "REGISTER_LOGIN", "首次登录奖励", 100, "USER", str(uid),
          "首次注册并登录成功，赠送 100 积分。", f"REGISTER_LOGIN:{uid}")

# 管理员社区贡献奖励（演示余额）
event(1, 28800, "ADMIN_GRANT", "社区贡献奖励", 160, "USER", "1",
      "作为社区管理员参与内测与社区共建的奖励。", "ADMIN_GRANT:1")

# 签到
checkins = {
    1: [20000, 18560],
    2: [10100, 8660, 7220, 5780, 4340],
    3: [9000, 7560, 4500],
    4: [9600, 8160, 6720, 5000],
    5: [7000, 5560],
    6: [3500],
    7: [15000],
}
for uid, minutes_list in checkins.items():
    for m in minutes_list:
        event(uid, m, "DAILY_CHECKIN", "每日签到", 10, "CHECKIN", str(m),
              "每日签到奖励。", f"DAILY_CHECKIN:{uid}:{m}")

# 发帖奖励（包括待审核、被驳回的演示帖：积分在发帖成功时发放，不因审核结果回溯）
for p in posts:
    event(p["uid"], p["created"], "PUBLISH_POST", "发布帖子", 5, "POST", str(p["id"]),
          f"发布帖子《{p['title']}》奖励。", f"PUBLISH_POST:{p['id']}")

# 帖子点赞奖励
for post_id, liker_id, m in likes:
    author_id = post_by_id[post_id]["uid"]
    event(liker_id, m, "LIKE_POST", "点赞他人", 1, "POST", str(post_id),
          f"点赞帖子《{post_by_id[post_id]['title']}》。", f"LIKE_POST:{liker_id}:{post_id}")
    event(author_id, m, "POST_LIKED", "帖子被点赞", 2, "POST", str(post_id),
          f"帖子《{post_by_id[post_id]['title']}》被 {user_by_id[liker_id][2]} 点赞。",
          f"POST_LIKED:{author_id}:{post_id}:{liker_id}")

# 商城兑换（按创建时间从早到晚生成订单）
purchase_plan = [
    # user, product, minutes_ago
    (1, 1, 17000), (1, 5, 16000), (4, 4, 900), (3, 6, 700), (2, 2, 600),
]
orders = []
decorations = []
for idx, (uid, product_id, m) in enumerate(purchase_plan, start=1):
    product = product_by_id[product_id]
    order_no = f"GS2026{idx:06d}"
    orders.append({
        "id": idx, "order_no": order_no, "uid": uid, "product": product_id, "minutes": m,
        "product_name": product[1], "product_type": product[2], "price": product[4],
    })
    decorations.append({"uid": uid, "product": product_id, "order_id": idx, "minutes": m})
    event(uid, m, "MALL_REDEEM", "积分商城兑换", -product[4], "ORDER", order_no,
          f"兑换{('称号' if product[2] == 'TITLE' else '勋章')}「{product[1]}」，消耗 {product[4]} 积分。",
          f"MALL_REDEEM:{order_no}")

# 评论违规扣分
event(7, 1440, "REPORT_PENALTY", "违规扣分", -20, "COMMENT", "12",
      "评论被判定违规，扣除 20 积分。", "REPORT_PENALTY:COMMENT:12")

# 按时间正序计算余额
ledgers = []
final_points = {}
for uid in sorted(events, key=lambda x: user_by_id[x][8], reverse=True):
    running = 0
    ordered = sorted(events[uid], key=lambda e: (-e["minutes"], e["seq"]))
    for e in ordered:
        running += e["delta"]
        assert running >= 0, f"number {uid} negative balance after {e}: {running}"
        ledgers.append((uid, e, running))
    final_points[uid] = running

assert final_points[2] == 18, final_points
assert final_points[3] == 70, final_points
assert final_points[4] == 108, final_points
assert final_points[5] == 136, final_points
assert final_points[6] == 123, final_points
assert final_points[7] == 90, final_points
assert final_points[1] == 60, final_points

# ---------------------------------------------------------------------------
# 通知
# ---------------------------------------------------------------------------
notifications = []


def notify(uid, actor, category, ntype, title, content, link, minutes, read, biz_type=None, biz_id=None):
    notifications.append({
        "uid": uid, "actor": actor, "category": category, "type": ntype, "title": title,
        "content": content, "link": link, "biz_type": biz_type, "biz_id": biz_id,
        "minutes": minutes, "read": 1 if read else 0,
    })


# 欢迎通知
for uid in range(2, 8):
    notify(uid, None, "SYSTEM", "PLATFORM_NOTICE",
           "欢迎来到星游社，一起把热爱写成社区",
           "这里可以分享攻略、寻找队友、记录你的游戏日常。请友善交流，不发布广告与人身攻击内容。完成每日签到、发帖和互动都可以获得积分，去积分商城挑选喜欢的称号与勋章吧。",
           "/posts", 10080, uid != 6, "NOTICE", "WELCOME")

# 商城上新
for uid in range(1, 7):
    notify(uid, None, "SYSTEM", "PLATFORM_NOTICE",
           "装扮商城上新｜全新称号与勋章已上架",
           "「霓虹夜行者」称号、「摸鱼艺术家」称号与「攻略猎人」勋章现已上架积分商城。快去看看有没有适合你的个性装扮吧。",
           "/mall", 1500, uid in (1, 3), "NOTICE", "NEW_ARRIVALS")

# 帖子审核结果
for p in posts:
    if p["status"] == "APPROVED":
        notify(p["uid"], None, "SYSTEM", "POST_APPROVED", "帖子审核通过",
               f"你的帖子《{p['title']}》已通过审核，现在可以在社区公开展示了。",
               f"/post?id={p['id']}", p["reviewed"], p["reviewed"] >= 3000, "POST", str(p["id"]))
    elif p["status"] == "REJECTED":
        notify(p["uid"], None, "SYSTEM", "POST_REJECTED", "帖子未通过审核",
               f"你的帖子《{p['title']}》未通过审核，原因：{p['reject']} 你可以修改后再次提交审核。",
               f"/my/posts", p["reviewed"], False, "POST", str(p["id"]))

# 帖子被点赞
for post_id, liker_id, m in likes:
    p = post_by_id[post_id]
    if liker_id == p["uid"]:
        continue
    notify(p["uid"], liker_id, "INTERACTION", "POST_LIKED", "你的帖子收到了新的点赞",
           f"{user_by_id[liker_id][2]} 赞了你的帖子《{p['title']}》。",
           f"/post?id={post_id}", m, m >= 1400, "POST", str(post_id))

# 评论通知
for c in comments:
    cid, post_id, author_id, root_id, parent_id, reply_to, content, m, status = c
    p = post_by_id[post_id]
    if parent_id is None:
        if author_id != p["uid"]:
            notify(p["uid"], author_id, "INTERACTION", "POST_COMMENT", "你的帖子收到了新评论",
                   f"{user_by_id[author_id][2]} 评论了《{p['title']}》：{excerpt(content)}",
                   f"/post?id={post_id}#comment-{cid}", m, m >= 2400, "COMMENT", str(cid))
    else:
        if reply_to != author_id:
            notify(reply_to, author_id, "INTERACTION", "COMMENT_REPLY", "有人回复了你的评论",
                   f"{user_by_id[author_id][2]} 回复了你：{excerpt(content)}",
                   f"/post?id={post_id}#comment-{cid}", m, m >= 2400, "COMMENT", str(cid))

# 新粉丝
for follower, followee, m in follows:
    notify(followee, follower, "INTERACTION", "NEW_FOLLOWER", "你有了一位新粉丝",
           f"{user_by_id[follower][2]} 关注了你，去和 TA 打个招呼吧。",
           f"/user?id={follower}", m, m >= 5000, "USER", str(followee))

# 举报处理结果（演示已结案）
notify(7, None, "SYSTEM", "REPORT_RESULT", "评论违规处理通知",
       "你发布的评论经管理员复核被认定违反社区规范，评论已被移除，并扣除 20 积分、暂停评论权限 7 天。请共同维护友善的交流氛围。",
       "/notifications", 1440, False, "COMMENT", "12")

# ---------------------------------------------------------------------------
# 举报与审核日志
# ---------------------------------------------------------------------------
reports = [
    # comment_id, reporter_id, reason, detail, status, handled_by, handled_minutes, note, created
    (11, 3, "ABUSE", "对车队成员进行贬低，语气具有攻击性。", "PENDING", None, None, None, 100),
    (11, 5, "SPAM", "评论中引导寻找代练，疑似广告引流。", "PENDING", None, None, None, 90),
    (12, 4, "ABUSE", "贬低其他玩家，影响评论区氛围。", "UPHELD", 1, 1440,
     "举报成立：移除评论，扣除 20 积分，并封禁评论权限 7 天。", 2400),
]

mod_logs = []
for p in posts:
    if p["status"] == "APPROVED":
        mod_logs.append((1, "POST", p["id"], "APPROVE_POST", "审核通过，公开展示。", p["reviewed"]))
    elif p["status"] == "REJECTED":
        mod_logs.append((1, "POST", p["id"], "REJECT_POST", f"审核驳回：{p['reject']}", p["reviewed"]))
mod_logs.append((1, "COMMENT", 12, "REPORT_BAN",
                 "举报成立：评论包含贬低其他玩家的言论，移除评论并封禁评论权限 7 天。", 1440))
mod_logs.append((1, "USER", 7, "DISABLE_USER", "多次发布不当言论，停用账号。", 600))
mod_logs.sort(key=lambda x: -x[5])

# ---------------------------------------------------------------------------
# 生成 SQL
# ---------------------------------------------------------------------------
out = []
out.append("-- ============================================================\n"
           "-- 游戏社区交流系统（GameShare）演示数据\n"
           "-- 由 scripts/generate_seed.py 生成；执行前请先执行 sql/schema.sql。\n"
           "-- 所有演示普通用户密码：User@123456；管理员 admin 密码：Admin@123456\n"
           "-- ============================================================\n\n"
           "SET NAMES utf8mb4;\nSET time_zone = '+08:00';\nUSE `game_share`;\n\n"
           "START TRANSACTION;\n")

user_rows = []
for u in users:
    (uid, username, nickname, email, role, password, status, bio,
     created, logins, last_login) = u
    banned_until = Raw("DATE_ADD(NOW(), INTERVAL 6 DAY)") if uid == 7 else None
    user_rows.append((
        uid, username, nickname, email, password_hash(password, username), role, None, bio,
        final_points[uid], status, banned_until, 1, 1, logins, ts(last_login), ts(created),
        ts(600 if uid == 7 else last_login),
    ))
out.append(insert("users", [
    "id", "username", "nickname", "email", "password_hash", "role", "avatar_url", "bio",
    "points", "status", "comment_banned_until", "first_login_rewarded", "token_version",
    "login_count", "last_login_at", "created_at", "updated_at",
], user_rows))

cat_rows = [(c[0], c[1], c[2], c[3], c[4], c[5], c[6], ts(50000)) for c in categories]
out.append(insert("post_categories", ["id", "name", "slug", "icon", "description", "color", "sort_order", "created_at"], cat_rows))

tag_rows = [(i + 1, name, ts(48000)) for i, name in enumerate(tag_names)]
out.append(insert("tags", ["id", "name", "created_at"], tag_rows))

post_rows = []
image_rows = []
post_tag_rows = []
for p in posts:
    m = p["reviewed"] if p["reviewed"] is not None else p["created"]
    like_count = sum(1 for (pid, _, _) in likes if pid == p["id"])
    fav_count = sum(1 for (_, pid, _) in favorites if pid == p["id"])
    comment_count = sum(1 for c in comments if c[1] == p["id"] and c[8] == "VISIBLE")
    reviewed_by = 1 if p["status"] in ("APPROVED", "REJECTED") else None
    reviewed_at = ts(p["reviewed"]) if p["reviewed"] is not None else None
    post_rows.append((
        p["id"], p["uid"], p["cat"], p["title"], p["content"], p["status"], p["reject"],
        like_count, fav_count, comment_count, p["views"], reviewed_by, reviewed_at, None,
        ts(p["created"]), ts(m),
    ))
    for i, img in enumerate(p["images"]):
        image_rows.append((p["id"], img, i, ts(p["created"])))
    for tag in p["tags"]:
        post_tag_rows.append((p["id"], tag_by_name[tag]))

out.append(insert("posts", [
    "id", "user_id", "category_id", "title", "content", "status", "reject_reason",
    "like_count", "favorite_count", "comment_count", "view_count", "reviewed_by",
    "reviewed_at", "deleted_at", "created_at", "updated_at",
], post_rows))
out.append(insert("post_images", ["post_id", "image_url", "sort_order", "created_at"], image_rows))
out.append(insert("post_tags", ["post_id", "tag_id"], post_tag_rows))

out.append(insert("post_likes", ["post_id", "user_id", "active", "created_at", "updated_at"],
                  [(pid, uid, 1, ts(m), ts(m)) for pid, uid, m in likes]))
out.append(insert("post_favorites", ["user_id", "post_id", "created_at"],
                  [(uid, pid, ts(m)) for uid, pid, m in favorites]))
out.append(insert("user_follows", ["follower_id", "followee_id", "created_at"],
                  [(a, b, ts(m)) for a, b, m in follows]))

comment_rows = []
for c in comments:
    cid, pid, uid, root, parent, reply_to, content, m, status = c
    updated = 1440 if cid == 12 else m
    comment_rows.append((cid, pid, uid, root, parent, reply_to, content, len(comment_likes[cid]), status,
                         ts(m), ts(updated)))
out.append(insert("comments", [
    "id", "post_id", "user_id", "root_id", "parent_id", "reply_to_user_id", "content",
    "like_count", "status", "created_at", "updated_at",
], comment_rows))

cl_rows = []
for cid, uids in comment_likes.items():
    m = comment_by_id[cid][7]
    for i, uid in enumerate(uids):
        cl_rows.append((cid, uid, ts(m - 10 - i * 20)))
out.append(insert("comment_likes", ["comment_id", "user_id", "created_at"], cl_rows))

report_rows = []
for cid, reporter, reason, detail, status, handler, handled_m, note, created in reports:
    report_rows.append((cid, reporter, reason, detail, status, handler,
                        ts(handled_m) if handled_m is not None else None,
                        note, ts(created)))
out.append(insert("comment_reports", [
    "comment_id", "reporter_id", "reason_code", "detail", "status", "handled_by",
    "handled_at", "resolution_note", "created_at",
], report_rows))

out.append(insert("points_rules", ["code", "name", "points", "daily_limit", "enabled", "description", "sort_order"],
                  [r for r in rules]))

ledger_rows = []
for uid, e, bal in ledgers:
    ledger_rows.append((uid, e["delta"], bal, e["source"], e["label"], e["biz_type"], e["biz_id"],
                        e["desc"], e["idem"], ts(e["minutes"])))
out.append(insert("point_ledgers", [
    "user_id", "change_amount", "balance_after", "source", "source_label", "biz_type", "biz_id",
    "description", "idempotency_key", "created_at",
], ledger_rows))

checkin_rows = []
for uid, minutes_list in checkins.items():
    for m in minutes_list:
        checkin_rows.append((uid, f"DATE(DATE_SUB(NOW(), INTERVAL {m} MINUTE))", 10, ts(m)))
# 上述日期需要写成 SQL 表达式
ci_sql = ["INSERT INTO `daily_checkins` (`user_id`, `checkin_date`, `points`, `created_at`) VALUES"]
for i, (uid, _, _, created) in enumerate(checkin_rows):
    uid, minutes = checkin_rows[i][0], int(created.split("INTERVAL ")[1].split(" MINUTE")[0])
    ci_sql.append(f"  ({uid}, DATE(DATE_SUB(NOW(), INTERVAL {minutes} MINUTE)), 10, {created})" + (";" if i == len(checkin_rows) - 1 else ","))
out.append("\n".join(ci_sql) + "\n")

sold = defaultdict(int)
for o in orders:
    sold[o["product"]] += 1
prod_rows = []
for p in products:
    pid, name, ptype, desc, price, icon, style, stock, status, sort = p
    prod_rows.append((pid, name, ptype, desc, price, icon, style, stock - sold[pid], status, sort,
                      ts(46000), ts(46000)))
out.append(insert("products", [
    "id", "name", "type", "description", "price", "icon", "style_key", "stock", "status",
    "sort_order", "created_at", "updated_at",
], prod_rows))

order_rows = []
for o in orders:
    order_rows.append((o["id"], o["order_no"], o["uid"], o["product"], o["product_name"],
                       o["product_type"], o["price"], 1, o["price"], "COMPLETED", ts(o["minutes"])))
out.append(insert("mall_orders", [
    "id", "order_no", "user_id", "product_id", "product_name", "product_type", "unit_price",
    "quantity", "total_points", "status", "created_at",
], order_rows))
out.append(insert("user_decorations", [
    "user_id", "product_id", "order_id", "is_equipped", "acquired_at", "equipped_at",
], [(d["uid"], d["product"], d["order_id"], 1, ts(d["minutes"]), ts(d["minutes"])) for d in decorations]))

notifications.sort(key=lambda n: -n["minutes"])
notif_rows = []
for n in notifications:
    notif_rows.append((n["uid"], n["actor"], n["category"], n["type"], n["title"], n["content"],
                       n["link"], n["biz_type"], n["biz_id"], n["read"],
                       ts(n["minutes"] - 5) if n["read"] else None, ts(n["minutes"])))
out.append(insert("notifications", [
    "user_id", "actor_id", "category", "type", "title", "content", "link_url", "biz_type",
    "biz_id", "is_read", "read_at", "created_at",
], notif_rows))

out.append(insert("moderation_logs", ["admin_id", "target_type", "target_id", "action", "detail", "created_at"],
                  [(a, t, tid, act, detail, ts(m)) for (a, t, tid, act, detail, m) in mod_logs]))

out.append("\nCOMMIT;\n\n-- 演示数据校验：各用户当前积分应与其最后一条积分流水的 balance_after 一致。\n"
           "-- SELECT u.id, u.username, u.points, l.balance_after\n"
           "-- FROM users u JOIN point_ledgers l ON l.id = (\n"
           "--   SELECT MAX(id) FROM point_ledgers WHERE user_id = u.id\n"
           "-- ) ORDER BY u.id;\n")

with open(OUT, "w", encoding="utf-8", newline="\n") as f:
    f.write("\n".join(out))

print("Generated", OUT)
print("Users:", len(users), "Posts:", len(posts), "Comments:", len(comments),
      "Ledger entries:", len(ledgers), "Notifications:", len(notifications))
for uid in sorted(final_points):
    print(" ", uid, user_by_id[uid][1], "=>", final_points[uid], "points")
