# -*- coding: utf-8 -*-
"""
GameShare 端到端验收脚本（仅依赖 Python 3 标准库）。

运行前请先重置数据库为演示数据：
  powershell -ExecutionPolicy Bypass -File scripts\\init-db.ps1
然后运行：
  python scripts\\e2e_test.py [base_url]
默认 base_url：http://127.0.0.1:8080/GameShareSystem
脚本会通过真实 HTTP 请求注册测试用户并修改数据，请勿对生产库运行。
"""
from __future__ import annotations

import base64
import re
import sys
import time
import urllib.parse
import uuid

from smoke_lib import Session

BASE = (sys.argv[1] if len(sys.argv) > 1 else "http://127.0.0.1:8080/GameShareSystem").rstrip("/")
CTX = urllib.parse.urlsplit(BASE).path.rstrip("/")
SUFFIX = uuid.uuid4().hex[:8]

passed = 0


def check(condition: bool, message: str) -> None:
    global passed
    if not condition:
        raise AssertionError(message)
    passed += 1
    print(f"  [PASS] {message}")


def has(resp, text: str) -> bool:
    return text in resp.text


def page_ok(resp, message: str) -> None:
    check(resp.status == 200 and "JasperException" not in resp.text
          and "服务器开了个小差" not in resp.text,
          f"{message}（HTTP {resp.status}, {len(resp.text)} 字符）")


def points_of(session: Session) -> int:
    resp = session.get("/home")
    page_ok(resp, "读取积分显示")
    match = re.search(r'class="points-num">\s*(\d+)\s*<', resp.text)
    if not match:
        raise AssertionError("页头中没有找到积分余额")
    return int(match.group(1))


def login_session(username: str, password: str, label: str = "") -> Session:
    s = Session(BASE, label or username)
    token = s.csrf_from("/login")
    resp = s.post_form("/login", {"_csrf": token, "login": username, "password": password, "next": ""})
    page_ok(resp, f"登录 {username}")
    if not resp.url.endswith("/home"):
        raise AssertionError(f"登录 {username} 未跳转首页：{resp.url}")
    return s


def logout(session: Session) -> None:
    token = session.csrf()
    resp = session.post_form("/logout", {"_csrf": token})
    check(resp.status == 200 and resp.url.endswith("/home") and has(resp, "安全退出登录"),
          "退出登录并回到首页")


def comment_id_from_page(text: str, content: str) -> int:
    idx = text.find(content)
    if idx < 0:
        raise AssertionError("页面中未找到预期评论内容：" + content)
    matches = list(re.finditer(r'id="comment-(\d+)"', text[:idx]))
    if not matches:
        raise AssertionError("未找到评论锚点")
    return int(matches[-1].group(1))


def all_notifications(session: Session) -> str:
    chunks = []
    for page in range(1, 8):
        resp = session.get(f"/notifications?category=ALL&filter=all&page={page}")
        page_ok(resp, f"读取通知第 {page} 页")
        chunks.append(resp.text)
        if 'class="pagination"' not in resp.text:
            break
    return "\n".join(chunks)


TINY_PNG = base64.b64decode(
    "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII="
)


def main() -> None:
    uname = f"e2e_{SUFFIX}"
    nickname = "端到端玩家" + SUFFIX[-4:]
    email = uname + "@example.com"
    password = "Smoke@123456"
    new_password = "Smoke@654321"

    # ------------------------------------------------------------------
    print("\n[1] 匿名访问与管理后台权限隔离")
    anon = Session(BASE, "anonymous")
    r = anon.get("/home")
    page_ok(r, "首页可访问")
    check("星游社" in r.text and "游戏社区交流系统" in r.text and "编辑精选" in r.text and "每日签到" in r.text,
          "首页展示品牌、精选帖子、签到与积分规则")
    r = anon.get("/posts?q=" + urllib.parse.quote("星海边境"))
    page_ok(r, "帖子关键词搜索")
    check("《星海边境》开荒两周" in r.text and "周末开黑车队招人" in r.text, "搜索结果包含标题/标签命中的公开帖子")
    r = anon.get("/posts?category=2&sort=hot")
    page_ok(r, "分类筛选 + 热门排序")
    check("今年最让我惊喜的独立游戏" in r.text, "分类筛选只展示对应分类公开帖子")
    r = anon.get("/post?id=1")
    page_ok(r, "帖子详情")
    check("《星海边境》开荒两周" in r.text and "刚好准备入坑" in r.text and "不需要前置" in r.text
          and "星海边境" in r.text, "详情包含正文、标签和楼中楼回复")
    r = anon.get("/post?id=6")
    check(r.status == 200 and r.url.endswith("/posts") and "帖子不存在或暂未公开展示" in r.text,
          "待审核帖子对匿名用户不可见")
    r = anon.get("/admin")
    check(r.status == 403 and "仅管理员可访问" in r.text and "403" in r.text, "匿名访问后台被 403 拦截")
    r = anon.get("/login")
    token = anon.csrf_from("/login")
    r = anon.post_form("/logout", {"_csrf": "invalid-token"})
    check(r.status == 403 and "安全校验失败" in r.text, "伪造 CSRF token 的写请求被 403 拦截")

    # ------------------------------------------------------------------
    print("\n[2] 注册、首次登录奖励与注销")
    user = Session(BASE, uname)
    token = user.csrf_from("/register")
    r = user.post_form("/register", {
        "_csrf": token, "username": uname, "nickname": nickname, "email": email,
        "password": password, "confirmPassword": password,
    })
    page_ok(r, "注册")
    check(r.url.endswith("/login") and "注册成功" in r.text and "100 积分" in r.text,
          "注册成功并提示首次登录奖励")
    token = user.csrf_from("/login")
    r = user.post_form("/login", {"_csrf": token, "login": uname, "password": "wrong-password", "next": ""})
    check(r.status == 200 and r.url.endswith("/login") and "用户名或密码不正确" in r.text,
          "错误密码无法登录")
    token = user.csrf_from("/login")
    r = user.post_form("/login", {"_csrf": token, "login": uname, "password": password, "next": ""})
    page_ok(r, "首次登录")
    check(r.url.endswith("/home") and "欢迎回来" in r.text and "首次登录奖励 100 积分" in r.text,
          "首次登录成功并提示 100 积分到账")
    check(points_of(user) == 100, "首次登录奖励到账，余额为 100")
    logout(user)
    user = login_session(uname, password, uname + "-second-login")
    check("首次登录奖励 100 积分已到账" not in user.last_text and points_of(user) == 100,
          "再次登录不重复发放首次登录奖励")

    # ------------------------------------------------------------------
    print("\n[3] 每日签到与积分流水")
    r = user.get("/points")
    page_ok(r, "积分中心")
    check("首次登录奖励" in r.text and "100" in r.text, "积分中心展示规则与积分流水")
    token = user.csrf()
    r = user.post_form("/points/checkin", {"_csrf": token})
    page_ok(r, "每日签到")
    check("签到成功！获得 10 积分" in r.text and points_of(user) == 110, "签到 +10 积分到账")
    r = user.get("/points")
    check("首次登录奖励" in r.text and "每日签到" in r.text and "10" in r.text, "签到流水已写入积分明细")
    token = user.csrf()
    r = user.post_form("/points/checkin", {"_csrf": token})
    check("今天已经签到过" in r.text and points_of(user) == 110, "同一天重复签到被拒绝且不重复发分")

    # ------------------------------------------------------------------
    print("\n[4] 发帖（多图）、审核驳回、编辑重提、审核通过")
    r = user.get("/post/new")
    page_ok(r, "打开发帖页")
    token = user.csrf()
    post_title = f"E2E 自动化测试：星海边境新手体验 {SUFFIX}"
    post_content = ("这是一篇由端到端验收脚本发布的测试帖子。\n\n"
                    "用于验证发帖、图片上传、审核、编辑和互动通知等完整流程，内容长度满足要求。")
    r = user.post_multipart("/post/new", [
        ("_csrf", token), ("title", post_title), ("categoryId", "1"), ("tags", "自动化测试, 星海边境"),
        ("content", post_content),
    ], [("newImages", "cover.png", TINY_PNG, "image/png")])
    page_ok(r, "发布带图帖子")
    match = re.search(r"/post\?id=(\d+)", r.url)
    check(match is not None and "帖子已提交审核" in r.text and "发帖奖励 +5 积分" in r.text,
          "发帖成功进入待审核并发放 +5 积分")
    post_id = int(match.group(1))
    check("等待管理员审核" in r.text and post_title in r.text, "新帖详情显示待审核状态与标题")
    check(points_of(user) == 115, "发帖后余额为 115")
    image_match = re.search(r'/uploads/posts/\d+/[A-Za-z0-9]+\.png', r.text)
    check(image_match is not None, "帖子详情展示已上传图片路径")
    image_path = image_match.group(0)
    image_resp = anon.get(image_path)
    check(image_resp.status == 200 and "image/png" in image_resp.headers.get("Content-Type", ""),
          "上传图片可通过 UploadServlet 访问且内容类型为 image/png")
    r = anon.get(f"/post?id={post_id}")
    check(r.url.endswith("/posts") and post_title not in r.text and "帖子不存在或暂未公开展示" in r.text,
          "待审核新帖对匿名用户隐藏")

    admin = login_session("admin", "Admin@123456", "admin")
    r = admin.get("/admin/posts?status=PENDING")
    page_ok(r, "管理员查看待审核队列")
    check(post_title in r.text and "待审核" in r.text, "待审核队列包含新帖")
    token = admin.csrf()
    pending_return = CTX + "/admin/posts?status=PENDING"
    r = admin.post_form("/admin/posts", {
        "_csrf": token, "postId": str(post_id), "decision": "REJECT", "reason": "", "returnUrl": pending_return,
    })
    check(r.status == 200 and "驳回原因需在 2 - 300 个字符之间" in r.text, "驳回帖子必须填写有效原因")
    token = admin.csrf()
    reject_reason = "内容过于简略，请补充具体体验后再提交。"
    r = admin.post_form("/admin/posts", {
        "_csrf": token, "postId": str(post_id), "decision": "REJECT", "reason": reject_reason,
        "returnUrl": pending_return,
    })
    page_ok(r, "管理员驳回帖子")
    check("帖子已驳回" in r.text and "已通知作者" in r.text, "驳回成功并通知作者")
    r = user.get(f"/post?id={post_id}")
    page_ok(r, "作者查看被驳回的帖子")
    check("这篇帖子未通过审核" in r.text and reject_reason in r.text and "修改并重新提交审核" in r.text,
          "作者可看到驳回原因与重新提交入口")
    r = user.get("/notifications?category=SYSTEM&filter=all")
    check("帖子未通过审核" in r.text and reject_reason in r.text, "审核结果通知进入作者消息中心")
    check(points_of(user) == 115, "驳回不改变已发放的发帖积分")

    r = user.get(f"/post/edit?id={post_id}")
    page_ok(r, "打开发帖编辑页")
    keep_match = re.search(r'name="keepImage"\s+value="(\d+)"', r.text)
    check(keep_match is not None and "checked" in r.text, "编辑页展示已有配图并默认保留")
    keep_id = keep_match.group(1)
    edited_title = f"E2E 修改后重新提交：星海边境新手体验 {SUFFIX}"
    edited_content = ("这是修改后重新提交的内容，补充了更完整的开荒路线说明。\n\n"
                      "从灯塔港出发，优先点亮传送点，再沿断桥寻找隐藏补给点，适合刚入坑的玩家参考。")
    token = user.csrf()
    r = user.post_multipart("/post/edit", [
        ("_csrf", token), ("id", str(post_id)), ("title", edited_title), ("categoryId", "2"),
        ("tags", "自动化测试, 审核流程"), ("content", edited_content), ("keepImage", keep_id),
    ], [])
    page_ok(r, "编辑帖子并重新提交审核")
    check(r.url.endswith(f"/post?id={post_id}") and "修改已提交审核" in r.text and edited_title in r.text
          and "等待管理员审核" in r.text, "编辑后帖子重新进入待审核")
    check(image_path in r.text and points_of(user) == 115, "保留原配图且编辑不重复发放积分")

    r = admin.get("/admin/posts?status=PENDING")
    token = admin.csrf()
    r = admin.post_form("/admin/posts", {
        "_csrf": token, "postId": str(post_id), "decision": "APPROVE", "reason": "",
        "returnUrl": pending_return,
    })
    page_ok(r, "管理员通过帖子")
    check("帖子已通过审核并公开展示" in r.text, "审核通过并通知作者")
    check(points_of(user) == 115, "审核通过不重复发帖积分")
    r = anon.get(f"/post?id={post_id}")
    page_ok(r, "匿名访问审核通过的帖子")
    check(edited_title in r.text and "点赞" in r.text and "这篇帖子正在等待管理员审核" not in r.text,
          "审核通过后帖子对所有人可见")
    r = anon.get("/posts")
    check(edited_title in r.text, "首页公共帖子列表展示审核通过的帖子")
    notif = all_notifications(user)
    check("帖子审核通过" in notif, "审核通过通知进入作者消息中心")

    # ------------------------------------------------------------------
    print("\n[5] 点赞、取消、重新点赞与积分幂等、收藏")
    r = user.get("/post?id=1")
    page_ok(r, "普通用户打开帖子详情")
    token = user.csrf()
    detail_one = CTX + "/post?id=1"
    r = user.post_form("/post/like", {"_csrf": token, "postId": "1", "returnUrl": detail_one})
    check(r.status == 200 and "点赞成功，获得 1 积分" in r.text and "已点赞" in r.text,
          "首次点赞帖子获得 +1 积分")
    check(points_of(user) == 116, "点赞后余额为 116")
    r = user.post_form("/post/like", {"_csrf": user.csrf(), "postId": "1", "returnUrl": detail_one})
    check("已取消点赞" in r.text and "点赞成功" not in r.text and points_of(user) == 116,
          "取消点赞不扣回已发放积分")
    r = user.post_form("/post/like", {"_csrf": user.csrf(), "postId": "1", "returnUrl": detail_one})
    check("已重新点赞" in r.text and "不重复发放" in r.text and points_of(user) == 116,
          "重新点赞不重复发分")
    lin = login_session("linxiaoyu", "User@123456", "linxiaoyu")
    check(points_of(lin) == 20, "被点赞作者收到 +2 积分（18 → 20）")
    r = lin.get("/post?id=1")
    check("你的帖子收到了新的点赞" not in r.text, "页面不直接展示通知内容")
    r = lin.get("/notifications?category=INTERACTION&filter=all")
    check("赞了你的帖子" in r.text, "被点赞作者收到互动通知")

    r = user.get("/post?id=1")
    token = user.csrf()
    r = user.post_form("/post/favorite", {"_csrf": token, "postId": "1", "returnUrl": detail_one})
    check("收藏成功" in r.text and "已收藏" in r.text, "收藏帖子成功")
    r = user.get("/favorites")
    page_ok(r, "我的收藏")
    check("《星海边境》开荒两周" in r.text, "收藏列表展示已收藏帖子")

    # ------------------------------------------------------------------
    print("\n[6] 评论、楼中楼回复、评论点赞与通知")
    r = user.get("/post?id=1")
    token = user.csrf()
    top_content = "E2E 评论：这篇路线整理得很清楚，感谢分享！"
    r = user.post_form("/comment/add", {
        "_csrf": token, "postId": "1", "parentId": "", "content": top_content, "commentPage": "1",
    })
    page_ok(r, "发表顶层评论")
    check("评论发布成功" in r.text and top_content in r.text, "评论自由发表，无需预先审核")
    new_comment_id = comment_id_from_page(r.text, top_content)

    chenmo = login_session("chenmo", "User@123456", "chenmo")
    r = chenmo.get("/post?id=1")
    token = chenmo.csrf()
    reply_content = "E2E 回复：谢谢你的认真阅读，欢迎常来交流～"
    r = chenmo.post_form("/comment/add", {
        "_csrf": token, "postId": "1", "parentId": str(new_comment_id), "content": reply_content, "commentPage": "1",
    })
    page_ok(r, "楼中楼回复")
    check("回复发布成功" in r.text and reply_content in r.text and "楼中楼" in r.text
          and "@" + nickname in r.text, "楼中楼回复展示在顶层评论下并标注回复对象")
    reply_id = comment_id_from_page(r.text, reply_content)
    notif = all_notifications(user)
    check("有人回复了你的评论" in notif and reply_content in notif, "被回复用户收到互动通知")
    check(points_of(user) == 116, "发表评论和回复不发积分")

    r = user.get("/post?id=1")
    token = user.csrf()
    r = user.post_form("/comment/like", {"_csrf": token, "commentId": str(reply_id), "returnUrl": detail_one})
    check("评论点赞状态已更新" in r.text, "点赞他人评论成功")
    check("liked" in r.text, "评论点赞后展示已点赞状态")

    # ------------------------------------------------------------------
    print("\n[7] 举报评论、管理员复核：未发现不良言行")
    r = user.get("/post?id=2")
    page_ok(r, "打开含被举报评论的帖子")
    check("这车队看起来也不怎么样" in r.text, "评论在被举报后仍可被查看，等待人工复核")
    token = user.csrf()
    detail_two = CTX + "/post?id=2"
    r = user.post_form("/comment/report", {
        "_csrf": token, "commentId": "11", "reasonCode": "SPAM",
        "detail": "E2E 测试举报：疑似广告引流", "returnUrl": detail_two,
    })
    check("举报已提交" in r.text and "管理员会尽快核实" in r.text, "举报评论成功提交")
    r = user.post_form("/comment/report", {
        "_csrf": user.csrf(), "commentId": "11", "reasonCode": "SPAM",
        "detail": "E2E 重复举报", "returnUrl": detail_two,
    })
    check("已经举报过这条评论" in r.text, "同一用户不能重复举报同一评论")
    r = admin.get("/admin/reports")
    page_ok(r, "管理员查看举报复核页")
    check("3 位用户举报" in r.text and "这车队看起来也不怎么样" in r.text, "后台聚合展示同一条评论的多条举报")
    token = admin.csrf()
    r = admin.post_form("/admin/reports", {
        "_csrf": token, "commentId": "11", "action": "DISMISS",
        "note": "E2E 复核：未发现不良言行", "returnUrl": CTX + "/admin/reports",
    })
    page_ok(r, "管理员反馈未发现不良言行")
    check("未发现不良言行" in r.text and "目前没有待复核的举报" in r.text, "驳回举报后队列清空")
    r = user.get("/post?id=2")
    check("这车队看起来也不怎么样" in r.text, "未发现不良言行的评论保持正常展示")
    notif = all_notifications(user)
    check("举报处理结果：未发现不良言行" in notif and "未发现不良言行" in notif, "举报人收到未发现不良言行的反馈意见")
    check(points_of(user) == 116, "驳回举报不改变积分")

    # ------------------------------------------------------------------
    print("\n[8] 管理员处置违规评论：扣积分、封禁评论权限与解禁")
    r = user.get("/post?id=1")
    token = user.csrf()
    bad_content = "E2E 待扣分评论：用于验证管理员扣积分流程。"
    r = user.post_form("/comment/add", {
        "_csrf": token, "postId": "1", "parentId": "", "content": bad_content, "commentPage": "1",
    })
    page_ok(r, "发布待扣分测试评论")
    bad_comment_id = comment_id_from_page(r.text, bad_content)
    r = chenmo.get("/post?id=1")
    token = chenmo.csrf()
    r = chenmo.post_form("/comment/report", {
        "_csrf": token, "commentId": str(bad_comment_id), "reasonCode": "ABUSE",
        "detail": "E2E 测试：请管理员核实并扣分", "returnUrl": detail_one,
    })
    check("举报已提交" in r.text, "另一位用户举报测试评论")
    r = admin.get("/admin/reports")
    token = admin.csrf()
    r = admin.post_form("/admin/reports", {
        "_csrf": token, "commentId": str(bad_comment_id), "action": "DEDUCT",
        "penaltyPoints": "20", "note": "E2E 判定：测试违规扣分", "returnUrl": CTX + "/admin/reports",
    })
    page_ok(r, "管理员判定违规并扣积分")
    check("评论已移除并扣除违规用户积分" in r.text, "扣积分并移除评论成功")
    check(points_of(user) == 96, "违规扣分 20 后余额为 96")
    r = user.get("/post?id=1")
    check(bad_content not in r.text and "该评论因违反社区规范已被移除" in r.text, "被处置评论对公众隐藏并显示占位")
    r = user.get("/points")
    check("违规扣分" in r.text and "-20" in r.text and "E2E 判定：测试违规扣分" in r.text, "违规扣分写入积分流水")
    notif = all_notifications(user)
    check("评论违规处理通知" in notif and "扣除 20 积分" in notif, "评论作者收到扣分处理通知")

    r = user.get("/post?id=1")
    token = user.csrf()
    ban_content = "E2E 待禁言评论：用于验证管理员封禁评论权限。"
    r = user.post_form("/comment/add", {
        "_csrf": token, "postId": "1", "parentId": "", "content": ban_content, "commentPage": "1",
    })
    page_ok(r, "发布待禁言测试评论")
    ban_comment_id = comment_id_from_page(r.text, ban_content)
    r = chenmo.get("/post?id=1")
    token = chenmo.csrf()
    r = chenmo.post_form("/comment/report", {
        "_csrf": token, "commentId": str(ban_comment_id), "reasonCode": "ABUSE",
        "detail": "E2E 测试：请管理员核实并禁评", "returnUrl": detail_one,
    })
    check("举报已提交" in r.text, "举报待禁言测试评论")
    r = admin.get("/admin/reports")
    token = admin.csrf()
    r = admin.post_form("/admin/reports", {
        "_csrf": token, "commentId": str(ban_comment_id), "action": "BAN",
        "banDays": "1", "note": "E2E 判定：暂停评论权限一天", "returnUrl": CTX + "/admin/reports",
    })
    page_ok(r, "管理员封禁评论权限")
    check("评论已移除并封禁评论权限" in r.text, "封禁评论权限并移除评论成功")
    r = user.get("/post?id=1")
    check("你的评论权限暂时被暂停" in r.text and 'id="commentForm"' not in r.text,
          "被禁评用户看到提示且评论输入框不可用")
    token = user.csrf()
    r = user.post_form("/comment/add", {
        "_csrf": token, "postId": "1", "parentId": "", "content": "E2E 不应发布成功的评论", "commentPage": "1",
    })
    check("评论权限已被暂停至" in r.text and "E2E 不应发布成功的评论" not in r.text,
          "被禁评用户直接构造评论请求也会被服务端拒绝")
    check(points_of(user) == 96, "封禁评论权限不改动积分")
    r = user.get("/user")
    check("评论权限暂停至" in r.text, "个人主页显示评论权限暂停状态")
    r = admin.get("/admin/users?q=" + urllib.parse.quote(uname))
    page_ok(r, "管理员搜索被禁评用户")
    check("暂停中" in r.text and nickname in r.text, "用户管理列表展示评论封禁状态")
    target_match = re.search(r'name="targetUserId"\s+value="(\d+)"', r.text)
    check(target_match is not None, "定位到测试用户记录")
    user_id = int(target_match.group(1))
    token = admin.csrf()
    r = admin.post_form("/admin/users", {
        "_csrf": token, "targetUserId": str(user_id), "action": "unbanComment",
        "returnUrl": CTX + "/admin/users?q=" + urllib.parse.quote(uname),
    })
    check("已解除该用户的评论权限封禁" in r.text, "管理员解除评论权限封禁")
    r = user.get("/post?id=1")
    check('id="commentForm"' in r.text, "解禁后评论输入框恢复")
    notif = all_notifications(user)
    check("评论权限已恢复" in notif and "现在可以正常发表评论和回复" in notif, "评论权限恢复通知已送达")

    # ------------------------------------------------------------------
    print("\n[9] 积分商城兑换、订单记录与装扮佩戴")
    r = user.get("/mall")
    page_ok(r, "打开积分商城")
    check("初心冒险家" in r.text and "人气之星" in r.text and "可用积分" in r.text, "商城展示称号与勋章商品")
    token = user.csrf()
    r = user.post_form("/mall/redeem", {"_csrf": token, "productId": "4"})
    page_ok(r, "兑换勋章「初心冒险家」")
    check("兑换成功！订单号" in r.text and "已消耗 60 积分" in r.text and "初心冒险家" in r.text,
          "兑换成功并展示订单提示")
    check(points_of(user) == 36, "兑换扣除 60 积分后余额为 36")
    order_no = re.search(r"GS\d{18}", r.text)
    check(order_no is not None, "装扮页展示兑换订单号")
    r = user.get("/mall/orders")
    page_ok(r, "兑换记录")
    check("初心冒险家" in r.text and "60" in r.text and "已完成" in r.text and order_no.group(0) in r.text,
          "订单记录包含商品快照、积分和订单号")
    r = user.get("/wardrobe")
    page_ok(r, "我的装扮")
    check("初心冒险家" in r.text and "启用勋章" in r.text, "已兑换装扮出现在我的装扮中，默认可选择启用")
    deco_match = re.search(r'name="decorationId"\s+value="(\d+)"', r.text)
    check(deco_match is not None, "定位到已拥有装扮")
    deco_id = deco_match.group(1)
    token = user.csrf()
    r = user.post_form("/wardrobe/equip", {"_csrf": token, "decorationId": deco_id, "action": "equip"})
    page_ok(r, "启用勋章")
    check("装扮已佩戴" in r.text and "● 佩戴中" in r.text and "deco-badge deco-mint" in r.text,
          "启用勋章成功并展示在预览与导航中")
    r = user.get("/user")
    check("初心冒险家" in r.text and "deco-badge" in r.text, "个人主页展示佩戴中的勋章")

    r = user.get("/mall")
    token = user.csrf()
    r = user.post_form("/mall/redeem", {"_csrf": token, "productId": "4"})
    check("已经拥有这款装扮" in r.text and points_of(user) == 36, "重复兑换同一装扮被拒绝且不扣分")
    token = user.csrf()
    r = user.post_form("/mall/redeem", {"_csrf": token, "productId": "2"})
    check("积分不足，还差 124 积分" in r.text and points_of(user) == 36, "积分不足时无法兑换高价商品")

    # ------------------------------------------------------------------
    print("\n[10] 修改资料、头像、重置密码与会话失效")
    r = user.get("/user/settings")
    page_ok(r, "资料与安全页")
    token = user.csrf()
    changed_nickname = "测试玩家改名" + SUFFIX[-2:]
    r = user.post_multipart("/user/settings", [
        ("_csrf", token), ("nickname", changed_nickname), ("email", email), ("bio", "这是 E2E 测试简介。"),
    ], [("avatar", "avatar.png", TINY_PNG, "image/png")])
    page_ok(r, "保存个人资料与头像")
    check("个人资料与头像已更新" in r.text and changed_nickname in r.text and "这是 E2E 测试简介。" in r.text,
          "昵称、简介与头像更新成功")
    avatar_match = re.search(r'/uploads/avatars/\d+/[A-Za-z0-9]+\.png', r.text)
    check(avatar_match is not None, "页面展示新头像上传路径")
    avatar_resp = anon.get(avatar_match.group(0))
    check(avatar_resp.status == 200 and "image/png" in avatar_resp.headers.get("Content-Type", ""),
          "新头像可正常访问")

    other = login_session(uname, password, uname + "-other-device")
    r = user.get("/user/settings")
    token = user.csrf()
    r = user.post_form("/user/password", {
        "_csrf": token, "currentPassword": "wrong-current", "newPassword": new_password,
        "confirmPassword": new_password,
    })
    check("当前密码不正确" in r.text, "重置密码需验证当前密码")
    token = user.csrf()
    r = user.post_form("/user/password", {
        "_csrf": token, "currentPassword": password, "newPassword": new_password,
        "confirmPassword": new_password,
    })
    page_ok(r, "重置密码")
    check("密码已重置" in r.text and "其他设备上的登录会话已失效" in r.text, "重置密码成功")
    check(points_of(user) == 36, "当前设备在重置密码后保持登录")
    r = other.get("/home")
    check(r.url.endswith("/login") and "登录状态已失效，请重新登录" in r.text, "其他设备上的旧会话立即失效")

    logout(user)
    old_login = Session(BASE, "old-password")
    token = old_login.csrf_from("/login")
    r = old_login.post_form("/login", {"_csrf": token, "login": uname, "password": password, "next": ""})
    check(r.url.endswith("/login") and "用户名或密码不正确" in r.text, "旧密码无法登录")
    user = login_session(uname, new_password, uname + "-new-password")
    check(points_of(user) == 36, "使用新密码登录成功且积分保留")

    # ------------------------------------------------------------------
    print("\n[11] 关注、取消关注与收藏/通知中心")
    r = user.get("/user?id=2")
    page_ok(r, "浏览其他用户主页")
    check("林间小鱼" in r.text and "关注 TA" in r.text, "可浏览其他玩家主页并关注")
    token = user.csrf()
    r = user.post_form("/user/follow", {"_csrf": token, "userId": "2"})
    page_ok(r, "关注其他用户")
    check("关注成功" in r.text and "已关注 · 取消关注" in r.text, "关注成功并展示已关注状态")
    r = lin.get("/notifications?category=INTERACTION&filter=all")
    check("你有了一位新粉丝" in r.text and changed_nickname in r.text, "被关注者收到新粉丝通知")
    r = user.get("/user?id=2")
    token = user.csrf()
    r = user.post_form("/user/follow", {"_csrf": token, "userId": "2"})
    check("已取消关注" in r.text and "关注 TA" in r.text, "取消关注成功")

    r = user.get("/favorites")
    check("《星海边境》开荒两周" in r.text, "收藏数据在多个操作后仍保留")
    r = user.get("/notifications?filter=unread")
    page_ok(r, "消息中心未读筛选")
    token = user.csrf()
    r = user.post_form("/notifications", {
        "_csrf": token, "action": "readAll", "returnUrl": CTX + "/notifications?filter=unread",
    })
    check("没有未读通知" in r.text or "标为已读" in r.text, "全部标为已读操作成功")
    r = user.get("/notifications?filter=unread")
    check("没有未读消息" in r.text and "0" in r.text, "未读筛选为空，未读数为 0")

    # ------------------------------------------------------------------
    print("\n[12] 平台系统通知：定向发送与全体发送")
    r = admin.get("/admin/notices")
    page_ok(r, "平台通知发布页")
    check("撰写平台通知" in r.text and "全体活跃普通用户" in r.text and uname in r.text,
          "通知表单包含发送范围与活跃普通用户列表")
    token = admin.csrf()
    notice_title = "E2E 定向系统通知 " + SUFFIX
    notice_content = "这是一条定向发送给端到端测试用户的平台通知，用于验证系统通知与未读提醒。"
    r = admin.post_form("/admin/notices", {
        "_csrf": token, "recipientMode": "USER", "targetUserId": str(user_id),
        "title": notice_title, "content": notice_content, "returnUrl": CTX + "/admin/notices",
    })
    page_ok(r, "发送定向系统通知")
    check("系统通知已发送给 1 位用户" in r.text and notice_title in r.text, "定向系统通知发送成功")
    notif_page = user.get("/notifications")
    check(notice_title in notif_page.text and notice_content in notif_page.text, "测试用户在消息中心收到平台通知")
    open_match = re.search(r'/notifications/open\?id=(\d+)', notif_page.text)
    check(open_match is not None, "通知列表包含查看链接")
    before_unread = len(re.findall(r'class="notice-item unread"', notif_page.text))
    r = user.get(open_match.group(0))
    page_ok(r, "点击查看通知")
    check(r.url.endswith("/notifications"), "打开平台通知后跳转到消息中心")
    after_page = user.get("/notifications")
    after_unread = len(re.findall(r'class="notice-item unread"', after_page.text))
    check(after_unread == max(0, before_unread - 1), "点击通知后未读状态更新")

    token = admin.csrf()
    all_title = "E2E 全员平台通知 " + SUFFIX
    r = admin.post_form("/admin/notices", {
        "_csrf": token, "recipientMode": "ALL", "targetUserId": "", "title": all_title,
        "content": "这是一条面向全体活跃普通用户发送的平台通知，用于验证群发系统通知能力。",
        "returnUrl": CTX + "/admin/notices",
    })
    page_ok(r, "发送全体系统通知")
    check("已发送给 6 位用户" in r.text and all_title in r.text, "全体发送覆盖全部 6 位活跃普通用户")
    r = user.get("/notifications")
    check(all_title in r.text, "群发系统通知送达测试用户")

    # ------------------------------------------------------------------
    print("\n[13] 普通用户账号管理：停用、会话失效、恢复登录")
    uname2 = "e2e2_" + SUFFIX
    victim = Session(BASE, uname2)
    token = victim.csrf_from("/register")
    r = victim.post_form("/register", {
        "_csrf": token, "username": uname2, "nickname": "封禁测试" + SUFFIX[-2:], "email": uname2 + "@example.com",
        "password": password, "confirmPassword": password,
    })
    check("注册成功" in r.text, "注册第二个测试用户用于账号管理验证")
    token = victim.csrf_from("/login")
    r = victim.post_form("/login", {"_csrf": token, "login": uname2, "password": password, "next": ""})
    check(r.url.endswith("/home") and "首次登录奖励 100 积分" in r.text, "第二个测试用户首次登录成功")
    r = admin.get("/admin/users?q=" + urllib.parse.quote(uname2))
    page_ok(r, "管理员搜索第二个测试用户")
    match = re.search(r'name="targetUserId"\s+value="(\d+)"', r.text)
    check(match is not None, "定位第二个测试用户")
    victim_id = int(match.group(1))
    token = admin.csrf()
    r = admin.post_form("/admin/users", {
        "_csrf": token, "targetUserId": str(victim_id), "action": "disable",
        "returnUrl": CTX + "/admin/users?q=" + urllib.parse.quote(uname2),
    })
    check("账号已停用" in r.text and "已停用" in r.text, "管理员停用普通用户账号成功")
    r = victim.get("/home")
    check(r.url.endswith("/login") and "登录状态已失效，请重新登录" in r.text, "被停用账号的现有会话立即失效")
    retry = Session(BASE, "disabled-login")
    token = retry.csrf_from("/login")
    r = retry.post_form("/login", {"_csrf": token, "login": uname2, "password": password, "next": ""})
    check(r.url.endswith("/login") and "账号已被停用，请联系管理员" in r.text, "被停用的账号无法重新登录")
    token = admin.csrf()
    r = admin.post_form("/admin/users", {
        "_csrf": token, "targetUserId": str(victim_id), "action": "enable",
        "returnUrl": CTX + "/admin/users?q=" + urllib.parse.quote(uname2),
    })
    check("账号已恢复正常" in r.text and "账号正常" in r.text, "管理员恢复普通用户账号成功")
    victim = login_session(uname2, password, uname2 + "-restored")
    check(points_of(victim) == 100, "恢复后的账号可以重新登录，数据与积分保留")
    token = admin.csrf()
    r = admin.post_form("/admin/users", {
        "_csrf": token, "targetUserId": "1", "action": "disable", "returnUrl": CTX + "/admin/users",
    })
    check("只能管理普通用户账号" in r.text, "账号管理接口拒绝操作管理员账号")

    # ------------------------------------------------------------------
    print("\n[14] 删除帖子（软删除）与权限校验")
    r = user.get("/post/new")
    token = user.csrf()
    extra_title = f"E2E 待删除测试帖子 {SUFFIX}"
    extra_content = "这是一篇用于验证软删除功能的测试帖子，发布后将被作者本人删除，不应继续在社区中展示。"
    r = user.post_multipart("/post/new", [
        ("_csrf", token), ("title", extra_title), ("categoryId", "6"), ("tags", "删除测试"),
        ("content", extra_content),
    ], [])
    page_ok(r, "发布待删除帖子")
    match = re.search(r"/post\?id=(\d+)", r.url)
    check(match is not None and "发帖奖励 +5 积分" in r.text, "发布第二篇帖子（+5 积分）")
    extra_id = int(match.group(1))
    check(points_of(user) == 41, "第二篇帖子奖励后余额为 41")
    r = user.get(f"/post?id={extra_id}")
    token = user.csrf()
    r = user.post_form("/post/delete", {
        "_csrf": token, "postId": str(extra_id), "returnUrl": CTX + f"/post?id={extra_id}",
    })
    page_ok(r, "删除自己的帖子")
    check(r.url.endswith("/my/posts") and "帖子已删除" in r.text and extra_title not in r.text,
          "删除成功后回到我的帖子且不再展示")
    check(points_of(user) == 41, "删除帖子不扣回已发放积分")
    r = user.get(f"/post?id={extra_id}")
    check(r.url.endswith("/posts") and "帖子不存在或已被删除" in r.text, "已删除帖子详情不可访问")
    r = admin.get("/admin/posts?status=PENDING")
    check(extra_title not in r.text, "已删除的待审核帖子不出现在审核队列")
    r = user.get("/post?id=1")
    token = user.csrf()
    r = user.post_form("/post/delete", {
        "_csrf": token, "postId": "1", "returnUrl": detail_one,
    })
    check("你只能删除自己发布的帖子" in r.text, "不能删除他人的帖子")
    r = user.get("/home")
    token = user.csrf()
    r = user.post_form("/admin/posts?status=PENDING", {
        "_csrf": token, "postId": "1", "decision": "REJECT", "reason": "未授权尝试", "returnUrl": pending_return,
    })
    check(r.status == 403, "普通用户直接构造后台审核请求被 403 拦截")

    # ------------------------------------------------------------------
    print("\n[15] 最终一致性抽查")
    r = anon.get(f"/user?id={user_id}")
    page_ok(r, "匿名访问最终测试用户主页")
    check(changed_nickname in r.text and "初心冒险家" in r.text and "deco-badge" in r.text,
          "公开主页展示最新昵称、简介与佩戴中的勋章")
    check("评论权限暂停" not in r.text, "公开主页不再展示已解除的评论封禁")
    check("E2E 修改后重新提交" in r.text and extra_title not in r.text, "公开主页仅展示已通过且未删除的帖子")
    print(f"\n全部 {passed} 项端到端断言通过。")
    print(f"测试用户：{uname} / 新密码：{new_password}（用户 ID {user_id}）")


if __name__ == "__main__":
    try:
        main()
    except AssertionError as exc:
        print("\n[FAIL] " + str(exc), file=sys.stderr)
        sys.exit(1)
