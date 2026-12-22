<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="gh" uri="http://gameshare.local/functions" %>
<c:set var="pageTitle" value="注册"/>
<c:set var="activeNav" value="login"/>
<%@ include file="common/header.jspf" %>

<section class="shell auth-shell">
    <div class="auth-grid">
        <div class="auth-showcase auth-showcase-register">
            <span class="section-kicker">YOUR STORY STARTS HERE</span>
            <h1>加入星游社，<br><span class="text-gradient">让热爱有回响。</span></h1>
            <p class="auth-showcase-lead">这里没有路人，只有还没认识的队友。注册一个属于你的玩家身份，从第一篇分享开始。</p>
            <div class="register-welcome">
                <div class="welcome-badge"><span>100</span><small>新手积分</small></div>
                <div>
                    <strong>首次登录即送 100 积分</strong>
                    <p>可以直接兑换「初心冒险家」勋章，或者先攒着换一个专属称号。</p>
                </div>
            </div>
            <ul class="auth-perks">
                <li><span>✦</span><div><strong>发布帖子 +5 积分</strong><small>把攻略、评测和日常分享给同好</small></div></li>
                <li><span>♥</span><div><strong>点赞他人 +1 · 被点赞 +2</strong><small>每一次真诚互动都值得被记录</small></div></li>
                <li><span>▣</span><div><strong>每日签到 +10 积分</strong><small>稳定的积分流水，随时可查每一笔来源</small></div></li>
            </ul>
        </div>

        <div class="auth-card auth-card-wide">
            <div class="auth-card-head">
                <span class="auth-mini-mark">✦</span>
                <div><h2>创建玩家账号</h2><p>只需一分钟，开启你的社区旅程</p></div>
            </div>
            <c:if test="${not empty registerError}">
                <div class="form-error-banner" role="alert"><span>!</span><div><strong>注册未成功</strong><p><c:out value="${registerError}"/></p></div></div>
            </c:if>
            <form action="${ctx}/register" method="post" class="auth-form" id="registerForm">
                <input type="hidden" name="_csrf" value="${fn:escapeXml(csrfToken)}">
                <div class="field-row">
                    <label class="field">
                        <span class="field-label">用户名 <em>*</em></span>
                        <input type="text" name="username" value="${fn:escapeXml(registerUsername)}" autocomplete="username"
                               required minlength="3" maxlength="20" pattern="[A-Za-z0-9_]{3,20}"
                               placeholder="3-20 位字母、数字或下划线">
                        <span class="field-hint">用于登录，注册后不可修改。</span>
                    </label>
                    <label class="field">
                        <span class="field-label">昵称 <em>*</em></span>
                        <input type="text" name="nickname" value="${fn:escapeXml(registerNickname)}" autocomplete="nickname"
                               required minlength="2" maxlength="24" placeholder="社区里展示的名字">
                        <span class="field-hint">2-24 个字符，之后可修改。</span>
                    </label>
                </div>
                <label class="field">
                    <span class="field-label">邮箱 <em>*</em></span>
                    <input type="email" name="email" value="${fn:escapeXml(registerEmail)}" autocomplete="email"
                           required maxlength="120" placeholder="name@example.com">
                    <span class="field-hint">用于找回账号和接收重要通知，不会公开展示。</span>
                </label>
                <div class="field-row">
                    <label class="field">
                        <span class="field-label">设置密码 <em>*</em></span>
                        <span class="password-wrap">
                            <input type="password" name="password" id="registerPassword" autocomplete="new-password"
                                   required minlength="6" maxlength="32" placeholder="6-32 位，不含空格">
                            <button type="button" class="password-toggle js-toggle-password" data-target="#registerPassword">显示</button>
                        </span>
                    </label>
                    <label class="field">
                        <span class="field-label">确认密码 <em>*</em></span>
                        <input type="password" name="confirmPassword" id="registerConfirm" autocomplete="new-password"
                               required minlength="6" maxlength="32" placeholder="再次输入密码">
                    </label>
                </div>
                <p class="field-hint password-hint">建议混合使用大小写字母、数字与符号；请勿使用与其他网站相同的密码。</p>
                <button type="submit" class="btn btn-primary btn-block btn-lg">注册并开启旅程 <span>→</span></button>
                <p class="auth-terms">注册即表示你愿意遵守社区规范：友善交流、尊重原创、不发布广告和攻击性内容。</p>
            </form>
            <div class="auth-switch">已经拥有账号？ <a href="${ctx}/login">直接登录</a></div>
        </div>
    </div>
</section>

<%@ include file="common/footer.jspf" %>
