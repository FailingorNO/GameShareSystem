<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="gh" uri="http://gameshare.local/functions" %>
<c:set var="pageTitle" value="登录"/>
<c:set var="activeNav" value="login"/>
<%@ include file="common/header.jspf" %>

<section class="shell auth-shell">
    <div class="auth-grid">
        <div class="auth-showcase">
            <span class="section-kicker">WELCOME BACK, PLAYER</span>
            <h1>回到你的<br><span class="text-gradient">游戏同好圈。</span></h1>
            <p class="auth-showcase-lead">继续分享攻略、查看通知，戴上你喜欢的称号，和同频的玩家聊在一起。</p>
            <ul class="auth-perks">
                <li><span>✦</span><div><strong>每日签到 +10 积分</strong><small>发帖、点赞、被点赞都有积分回响</small></div></li>
                <li><span>◆</span><div><strong>装扮商城自由搭配</strong><small>用积分兑换个性称号与勋章</small></div></li>
                <li><span>◉</span><div><strong>不错过每一条回应</strong><small>评论、回复、点赞和审核结果都会及时通知</small></div></li>
            </ul>
            <div class="auth-demo">
                <span class="auth-demo-label">演示账号 · DEMO ACCESS</span>
                <div class="auth-demo-row"><strong>管理员</strong><code>admin</code><span>Admin@123456</span></div>
                <div class="auth-demo-row"><strong>普通用户</strong><code>linxiaoyu</code><span>User@123456</span></div>
                <small>其他演示用户：chenmo / mochi / northwind / nightowl，密码均为 User@123456</small>
            </div>
        </div>

        <div class="auth-card">
            <div class="auth-card-head">
                <span class="auth-mini-mark">✦</span>
                <div><h2>欢迎回来</h2><p>登录后继续你的星游之旅</p></div>
            </div>
            <c:if test="${not empty loginError}">
                <div class="form-error-banner" role="alert"><span>!</span><div><strong>登录失败</strong><p><c:out value="${loginError}"/></p></div></div>
            </c:if>
            <form action="${ctx}/login" method="post" class="auth-form" id="loginForm">
                <input type="hidden" name="_csrf" value="${fn:escapeXml(csrfToken)}">
                <input type="hidden" name="next" value="${fn:escapeXml(next)}">
                <label class="field">
                    <span class="field-label">用户名或邮箱</span>
                    <input type="text" name="login" value="${fn:escapeXml(loginValue)}" autocomplete="username" required
                           placeholder="输入用户名或注册邮箱" maxlength="120">
                </label>
                <label class="field">
                    <span class="field-label">密码</span>
                    <span class="password-wrap">
                        <input type="password" name="password" id="loginPassword" autocomplete="current-password" required
                               placeholder="请输入密码" maxlength="32">
                        <button type="button" class="password-toggle js-toggle-password" data-target="#loginPassword">显示</button>
                    </span>
                </label>
                <button type="submit" class="btn btn-primary btn-block btn-lg">登录，继续探索 <span>→</span></button>
            </form>
            <div class="auth-switch">还没有账号？ <a href="${ctx}/register">立即加入星游社</a></div>
            <div class="auth-secure"><span>◆</span> 密码采用 PBKDF2 加盐摘要保存，写操作受 CSRF 令牌保护。</div>
        </div>
    </div>
</section>

<%@ include file="common/footer.jspf" %>
