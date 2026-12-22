# -*- coding: utf-8 -*-
"""零第三方依赖的 HTTP 会话工具，供端到端验收脚本使用。仅依赖 Python 标准库。"""
from __future__ import annotations

import http.cookiejar
import re
import urllib.error
import urllib.parse
import urllib.request
import uuid


class Response:
    def __init__(self, status: int, url: str, text: str, headers):
        self.status = status
        self.url = url
        self.text = text
        self.headers = headers


class _NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        return None


class Session:
    def __init__(self, base_url: str, label: str = ""):
        self.base_url = base_url.rstrip("/")
        self.label = label
        self.jar = http.cookiejar.CookieJar()
        self.opener = urllib.request.build_opener(
            urllib.request.ProxyHandler({}), urllib.request.HTTPCookieProcessor(self.jar)
        )
        self.no_redirect_opener = urllib.request.build_opener(
            urllib.request.ProxyHandler({}), urllib.request.HTTPCookieProcessor(self.jar), _NoRedirect()
        )
        self.last_text = ""
        self.last_url = ""

    def _decode(self, response) -> str:
        raw = response.read()
        charset = response.headers.get_content_charset() or "utf-8"
        try:
            return raw.decode(charset, errors="replace")
        except LookupError:
            return raw.decode("utf-8", errors="replace")

    def request(self, method: str, path: str, body: bytes | None = None, headers: dict | None = None,
                follow: bool = True) -> Response:
        url = path if path.startswith("http") else self.base_url + path
        req = urllib.request.Request(url, data=body, headers=headers or {}, method=method)
        opener = self.opener if follow else self.no_redirect_opener
        try:
            with opener.open(req, timeout=25) as resp:
                text = self._decode(resp)
                result = Response(resp.status, resp.geturl(), text, resp.headers)
        except urllib.error.HTTPError as err:
            text = self._decode(err)
            result = Response(err.code, err.geturl(), text, err.headers)
        if follow and result.status == 200:
            self.last_text = result.text
            self.last_url = result.url
        return result

    def get(self, path: str, follow: bool = True) -> Response:
        return self.request("GET", path, follow=follow)

    def post_form(self, path: str, fields, follow: bool = True) -> Response:
        if isinstance(fields, dict):
            fields = list(fields.items())
        body = urllib.parse.urlencode(fields, doseq=True).encode("utf-8")
        return self.request("POST", path, body=body, headers={
            "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8",
            "Referer": self.base_url + "/home",
        }, follow=follow)

    def post_multipart(self, path: str, fields, files, follow: bool = True) -> Response:
        """fields: [(name, value)]；files: [(name, filename, bytes, content_type)]。"""
        boundary = "----GameShareBoundary" + uuid.uuid4().hex
        chunks: list[bytes] = []
        for name, value in fields:
            chunks.append(("--" + boundary + "\r\n").encode())
            chunks.append(("Content-Disposition: form-data; name=\"" + name + "\"\r\n\r\n").encode("utf-8"))
            chunks.append(str(value).encode("utf-8"))
            chunks.append(b"\r\n")
        for name, filename, content, content_type in files:
            chunks.append(("--" + boundary + "\r\n").encode())
            chunks.append(("Content-Disposition: form-data; name=\"" + name
                           + "\"; filename=\"" + filename + "\"\r\n").encode("utf-8"))
            chunks.append(("Content-Type: " + content_type + "\r\n\r\n").encode("ascii"))
            chunks.append(content)
            chunks.append(b"\r\n")
        chunks.append(("--" + boundary + "--\r\n").encode())
        body = b"".join(chunks)
        return self.request("POST", path, body=body, headers={
            "Content-Type": "multipart/form-data; boundary=" + boundary,
            "Referer": self.base_url + "/home",
        }, follow=follow)

    def csrf_from(self, path: str = "/home") -> str:
        """先访问一个带表单的页面，读取会话的 CSRF token。"""
        resp = self.get(path)
        if resp.status != 200:
            raise AssertionError(f"无法从 {path} 读取 CSRF token，HTTP {resp.status}")
        match = re.search(r'name="_csrf"\s+value="([^"]+)"', resp.text)
        if not match:
            match = re.search(r'name="_csrf"\s+content="([^"]+)"', resp.text)
        if not match:
            raise AssertionError(f"页面 {path} 中没有找到 _csrf 字段")
        return match.group(1)

    def csrf(self) -> str:
        if not self.last_text:
            return self.csrf_from("/home")
        match = re.search(r'name="_csrf"\s+value="([^"]+)"', self.last_text)
        if not match:
            return self.csrf_from("/home")
        return match.group(1)

    def has_cookie(self, name: str = "JSESSIONID") -> bool:
        return any(cookie.name == name for cookie in self.jar)

    def cookie(self, name: str):
        for cookie in self.jar:
            if cookie.name == name:
                return cookie.value
        return None


def extract(pattern: str, text: str, group: int = 1, default: str | None = None) -> str | None:
    match = re.search(pattern, text, flags=re.S)
    if not match:
        return default
    return match.group(group)


def has_text(text: str, needle: str) -> bool:
    return needle in text
