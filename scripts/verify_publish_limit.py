# -*- coding: utf-8 -*-
"""补充验证：PUBLISH_POST 每日上限 5 次（真实 HTTP）。

运行前请启动 GameShareSystem，并确认 points_rules 中 PUBLISH_POST 的 daily_limit=5。
默认地址：http://127.0.0.1:8080/GameShareSystem
脚本会注册一个临时用户并发布 6 篇待审核帖子，只适合在测试/演示数据库运行。
"""
from __future__ import annotations

import re
import sys
import uuid

from smoke_lib import Session

BASE = (sys.argv[1] if len(sys.argv) > 1 else "http://127.0.0.1:8080/GameShareSystem").rstrip("/")


def points_of(session):
    r = session.get("/home")
    assert r.status == 200, f"读取积分页失败：HTTP {r.status}"
    m = re.search(r'class="points-num">\s*(\d+)\s*<', r.text)
    assert m, "页头中没有找到积分余额"
    return int(m.group(1))


def main():
    suffix = uuid.uuid4().hex[:8]
    username = "ptslimit_" + suffix
    nickname = "上限核对" + suffix[-4:]
    password = "Probe@123456"
    s = Session(BASE, username)
    token = s.csrf_from("/register")
    r = s.post_form("/register", {"_csrf": token, "username": username, "nickname": nickname,
                                  "email": username + "@example.com", "password": password,
                                  "confirmPassword": password})
    assert r.status == 200 and "注册成功" in r.text, "注册失败"
    token = s.csrf_from("/login")
    r = s.post_form("/login", {"_csrf": token, "login": username, "password": password, "next": ""})
    assert r.status == 200 and r.url.endswith("/home"), "登录失败"
    start = points_of(s)
    assert start == 100, f"首次登录积分应为 100，实际 {start}"
    print(f"[PASS] 新用户注册并首次登录：初始积分 {start}")

    for i in range(1, 7):
        r = s.get("/post/new")
        assert r.status == 200, f"打开发帖页失败：HTTP {r.status}"
        token = s.csrf()
        r = s.post_multipart("/post/new", [
            ("_csrf", token),
            ("title", f"每日上限核对_{suffix}_第{i}篇"),
            ("categoryId", "1"),
            ("tags", "上限核对"),
            ("content", f"用于验证发帖积分每日上限的测试内容 {i}，这是一段满足长度要求的正文。"),
        ], [])
        assert r.status == 200 and "/post?id=" in r.url, f"第 {i} 次发帖失败"
        got = "发帖奖励 +5 积分已到账" in r.text
        balance = points_of(s)
        expect = 100 + 5 * min(i, 5)
        assert balance == expect, f"第 {i} 次发帖后积分应为 {expect}，实际 {balance}"
        if i <= 5:
            assert got, f"第 {i} 次发帖应提示 +5 积分"
            print(f"[PASS] 第 {i} 次发帖：奖励 +5，积分 = {balance}")
        else:
            assert not got, "第 6 次发帖不应再提示奖励"
            print(f"[PASS] 第 6 次发帖：仍可发帖，但不再奖励，积分 = {balance}")
    print("通过：PUBLISH_POST 每日 5 次奖励上限有效。测试用户：" + username)


if __name__ == "__main__":
    main()
