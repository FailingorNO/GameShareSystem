<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="gh" uri="http://gameshare.local/functions" %>
<c:set var="pageTitle" value="资料与安全"/>
<c:set var="activeNav" value="community"/>
<%@ include file="common/header.jspf" %>

<section class="page-hero page-hero-sm">
    <div class="shell">
        <nav class="breadcrumb" aria-label="面包屑"><a href="${ctx}/home">首页</a><span>/</span><a href="${ctx}/user">个人主页</a><span>/</span><span>资料与安全</span></nav>
        <div class="page-hero-row">
            <div>
                <span class="section-kicker">ACCOUNT SETTINGS</span>
                <h1>资料与安全</h1>
                <p>管理你的头像、个人简介和登录密码。你的邮箱不会在公开主页展示。</p>
            </div>
            <a class="btn btn-ghost" href="${ctx}/user">查看我的主页 <span>→</span></a>
        </div>
    </div>
</section>

<section class="shell section-tight">
    <div class="settings-layout">
        <div class="settings-main">
            <form class="panel-card settings-card" action="${ctx}/user/settings" method="post" enctype="multipart/form-data" id="profileForm">
                <input type="hidden" name="_csrf" value="${fn:escapeXml(csrfToken)}">
                <div class="panel-head">
                    <div><span class="section-kicker">PUBLIC PROFILE</span><h2>个人资料与头像</h2><p>这些信息会展示在你的公开主页、帖子和评论旁。</p></div>
                </div>
                <c:if test="${not empty formError}">
                    <div class="form-error-banner" role="alert"><span>!</span><div><strong>资料未保存</strong><p><c:out value="${formError}"/></p></div></div>
                </c:if>
                <div class="avatar-edit-row">
                    <div class="avatar-edit-preview" id="avatarPreview">
                        <c:choose>
                            <c:when test="${not empty loginUser.avatarUrl}">
                                <img class="avatar avatar-2xl" src="${ctx}${loginUser.avatarUrl}" alt="当前头像">
                            </c:when>
                            <c:otherwise>
                                <span class="avatar avatar-2xl ${loginUser.avatarTone}" aria-hidden="true">${loginUser.initial}</span>
                            </c:otherwise>
                        </c:choose>
                    </div>
                    <div class="avatar-edit-copy">
                        <h3>更换头像</h3>
                        <p>支持 JPG、PNG、GIF、WEBP，文件不超过 2MB。方形图片显示效果最好。</p>
                        <div class="avatar-edit-actions">
                            <label class="btn btn-ghost btn-sm" for="avatarInput">选择新头像</label>
                            <input type="file" id="avatarInput" name="avatar" accept="image/jpeg,image/png,image/gif,image/webp"
                                   class="visually-hidden-file" data-avatar-preview="#avatarPreview">
                            <span class="form-hint">不选择文件则保留当前头像</span>
                        </div>
                    </div>
                </div>
                <div class="field-row">
                    <label class="field">
                        <span class="field-label">昵称 <em>*</em></span>
                        <input type="text" name="nickname" value="${fn:escapeXml(formNickname)}" minlength="2" maxlength="24" required>
                        <span class="field-hint">2 - 24 个字符，展示在帖子和评论旁。</span>
                    </label>
                    <label class="field">
                        <span class="field-label">邮箱 <em>*</em></span>
                        <input type="email" name="email" value="${fn:escapeXml(formEmail)}" maxlength="120" required>
                        <span class="field-hint">仅自己和管理员可见，用于账号安全通知。</span>
                    </label>
                </div>
                <div class="field">
                    <div class="field-label-row">
                        <label for="bio">个人简介 <span class="optional">选填</span></label>
                        <span class="char-count"><span id="bioCount">${fn:length(formBio)}</span> / 300</span>
                    </div>
                    <textarea id="bio" name="bio" rows="4" maxlength="300" data-count-input="bio"
                              placeholder="介绍一下你喜欢的游戏、常玩的位置，或者想认识的队友类型…"><c:out value="${formBio}"/></textarea>
                    <span class="field-hint">最多 300 个字符，会展示在公开主页和作者卡片中。</span>
                </div>
                <div class="form-actions">
                    <button type="submit" class="btn btn-primary">保存资料</button>
                    <a class="btn btn-ghost" href="${ctx}/user">取消</a>
                </div>
            </form>

            <form class="panel-card settings-card" action="${ctx}/user/password" method="post" id="security">
                <input type="hidden" name="_csrf" value="${fn:escapeXml(csrfToken)}">
                <div class="panel-head">
                    <div><span class="section-kicker">ACCOUNT SECURITY</span><h2>重置密码</h2><p>定期更新密码，保护你的账号与积分资产。</p></div>
                    <span class="panel-icon">⌘</span>
                </div>
                <div class="field">
                    <label class="field-label" for="currentPassword">当前密码 <em>*</em></label>
                    <span class="password-wrap">
                        <input type="password" id="currentPassword" name="currentPassword" autocomplete="current-password" required maxlength="32" placeholder="请输入当前使用的密码">
                        <button type="button" class="password-toggle js-toggle-password" data-target="#currentPassword">显示</button>
                    </span>
                </div>
                <div class="field-row">
                    <label class="field">
                        <span class="field-label">新密码 <em>*</em></span>
                        <span class="password-wrap">
                            <input type="password" id="newPassword" name="newPassword" autocomplete="new-password" required minlength="6" maxlength="32" placeholder="6-32 位，不含空格">
                            <button type="button" class="password-toggle js-toggle-password" data-target="#newPassword">显示</button>
                        </span>
                    </label>
                    <label class="field">
                        <span class="field-label">确认新密码 <em>*</em></span>
                        <input type="password" id="confirmNewPassword" name="confirmPassword" autocomplete="new-password" required minlength="6" maxlength="32" placeholder="再次输入新密码">
                    </label>
                </div>
                <div class="form-note">
                    <span>ⓘ</span>
                    <p>重置成功后，除当前设备外的其他已登录设备会自动退出；新密码不能与当前密码相同。</p>
                </div>
                <div class="form-actions">
                    <button type="submit" class="btn btn-outline-warn">重置密码</button>
                </div>
            </form>
        </div>

        <aside class="settings-side">
            <div class="side-card account-card">
                <div class="side-card-head">
                    <span class="side-icon">◈</span>
                    <div><h3>账号信息</h3><p>你的社区身份概览</p></div>
                </div>
                <dl class="account-meta">
                    <div><dt>用户名</dt><dd>@<c:out value="${loginUser.username}"/></dd></div>
                    <div><dt>身份</dt><dd>${loginUser.admin ? '管理员' : '普通用户'}</dd></div>
                    <div><dt>积分余额</dt><dd class="text-amber">✦ ${loginUser.points}</dd></div>
                    <div><dt>社区等级</dt><dd>${loginUser.levelLabel}</dd></div>
                    <div><dt>累计登录</dt><dd>${loginUser.loginCount} 次</dd></div>
                    <div><dt>注册时间</dt><dd>${gh:fmt(loginUser.createdAt, 'yyyy-MM-dd')}</dd></div>
                </dl>
                <div class="account-links">
                    <a href="${ctx}/points">积分明细 <span>→</span></a>
                    <a href="${ctx}/wardrobe">我的装扮 <span>→</span></a>
                    <a href="${ctx}/mall/orders">兑换订单 <span>→</span></a>
                </div>
            </div>
            <div class="side-card safety-card">
                <div class="side-card-head">
                    <span class="side-icon mint">◆</span>
                    <div><h3>账号安全提示</h3><p>保护你的社区身份</p></div>
                </div>
                <ul class="safety-list">
                    <li><span>01</span><p>不要在密码或其他网站重复使用同一密码。</p></li>
                    <li><span>02</span><p>公共设备使用后记得点击右上角“退出登录”。</p></li>
                    <li><span>03</span><p>头像与帖子配图不要包含真实联系方式或隐私信息。</p></li>
                </ul>
            </div>
        </aside>
    </div>
</section>

<%@ include file="common/footer.jspf" %>
