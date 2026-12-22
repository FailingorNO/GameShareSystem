<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="gh" uri="http://gameshare.local/functions" %>
<c:set var="pageTitle" value="发送系统通知"/>
<c:set var="activeNav" value="admin"/>
<%@ include file="../common/header.jspf" %>

<section class="page-hero page-hero-sm admin-hero">
    <div class="shell">
        <nav class="breadcrumb" aria-label="面包屑"><a href="${ctx}/home">首页</a><span>/</span><a href="${ctx}/admin">审核工作台</a><span>/</span><span>发送系统通知</span></nav>
        <div class="page-hero-row">
            <div>
                <span class="section-kicker">PLATFORM NOTICE</span>
                <h1>发送系统通知</h1>
                <p>以平台名义向全体活跃普通用户或某一位用户下发公告，通知会进入对方的消息中心并显示未读提醒。</p>
            </div>
            <div class="hero-actions">
                <a class="btn btn-ghost" href="${ctx}/admin/users">用户管理</a>
                <a class="btn btn-primary" href="${ctx}/admin">返回工作台 <span>→</span></a>
            </div>
        </div>
    </div>
</section>

<section class="shell section-tight">
    <div class="notice-admin-layout">
        <form class="panel-card notice-form-card" action="${ctx}/admin/notices" method="post" id="noticeForm">
            <input type="hidden" name="_csrf" value="${fn:escapeXml(csrfToken)}">
            <input type="hidden" name="returnUrl" value="${fn:escapeXml(returnUrl)}">
            <div class="panel-head">
                <div><span class="section-kicker">COMPOSE NOTICE</span><h2>撰写平台通知</h2><p>标题清晰、内容简洁，让玩家一眼看懂需要知道什么。</p></div>
                <span class="panel-icon">✦</span>
            </div>
            <div class="field-row">
                <label class="field">
                    <span class="field-label">发送范围 <em>*</em></span>
                    <div class="select-wrap">
                        <select name="recipientMode" id="recipientMode" required data-recipient-mode>
                            <option value="ALL">全体活跃普通用户</option>
                            <option value="USER">指定一位普通用户</option>
                        </select>
                    </div>
                    <span class="field-hint">全体发送时只包含账号状态正常的普通用户，不包含管理员和已停用账号。</span>
                </label>
                <label class="field target-user-field" id="targetUserField">
                    <span class="field-label">指定接收用户</span>
                    <div class="select-wrap">
                        <select name="targetUserId" id="targetUserId">
                            <option value="">请选择要接收通知的普通用户</option>
                            <c:forEach var="u" items="${normalUsers}">
                                <option value="${u.id}">@<c:out value="${u.username}"/> · <c:out value="${u.nickname}"/>（${u.points} 积分）</option>
                            </c:forEach>
                        </select>
                    </div>
                    <span class="field-hint">仅在“指定一位普通用户”时生效，当前共有 ${fn:length(normalUsers)} 位活跃普通用户。</span>
                </label>
            </div>
            <div class="field">
                <div class="field-label-row">
                    <label for="noticeTitle">通知标题 <em>*</em></label>
                    <span class="char-count"><span data-count-output="noticeTitle">0</span> / 80</span>
                </div>
                <input type="text" id="noticeTitle" name="title" maxlength="80" minlength="2" required data-count-input="noticeTitle"
                       placeholder="例如：社区装扮商城上新啦，来看看你的新称号">
                <span class="field-hint">2 - 80 个字符，建议以一句话概括通知主题。</span>
            </div>
            <div class="field">
                <div class="field-label-row">
                    <label for="noticeContent">通知内容 <em>*</em></label>
                    <span class="char-count"><span data-count-output="noticeContent">0</span> / 500</span>
                </div>
                <textarea id="noticeContent" name="content" rows="8" maxlength="500" minlength="4" required data-count-input="noticeContent"
                          placeholder="写下希望玩家了解的活动、规则更新或温馨提示…"></textarea>
                <span class="field-hint">4 - 500 个字符。通知会以纯文本展示，换行和特殊字符会被安全转义。</span>
            </div>
            <div class="notice-preview-box">
                <div class="notice-preview-label"><span>预览样式</span><small>实际展示以接收者消息中心为准</small></div>
                <div class="notice-preview-card">
                    <span class="system-avatar system">✦</span>
                    <div>
                        <div class="notice-meta"><span class="notice-tag notice-tag-system">系统通知</span><span>刚刚</span></div>
                        <h3 id="noticePreviewTitle">通知标题会显示在这里</h3>
                        <p id="noticePreviewContent">通知正文会显示在这里，接收者点击后即可在消息中心查看完整内容。</p>
                    </div>
                </div>
            </div>
            <div class="form-actions">
                <button type="submit" class="btn btn-primary btn-lg" data-confirm="确定发送这条系统通知吗？发送后所有接收者都会收到未读提醒。" data-confirm-button>
                    发送系统通知 <span>→</span>
                </button>
                <span class="form-hint">发送后不可撤回，请确认内容与范围后再提交。</span>
            </div>
        </form>

        <aside class="notice-admin-side">
            <div class="side-card">
                <div class="side-card-head">
                    <span class="side-icon mint">◈</span>
                    <div><h3>发送说明</h3><p>让重要信息准确抵达</p></div>
                </div>
                <ul class="safety-list">
                    <li><span>01</span><p>“全体发送”会为每一位活跃普通用户分别写入一条系统通知，并增加其未读消息数。</p></li>
                    <li><span>02</span><p>已停用的账号不会收到新的平台通知；账号恢复后可以查看之后发送的通知。</p></li>
                    <li><span>03</span><p>通知标题、内容与发送范围会记录在审核日志中，可在本页“最近发送”中回看。</p></li>
                    <li><span>04</span><p>系统通知属于平台下发消息，与点赞、评论、关注等互动通知分开展示。</p></li>
                </ul>
            </div>
            <div class="side-card recent-notices">
                <div class="side-card-head">
                    <span class="side-icon amber">✉</span>
                    <div><h3>最近发送</h3><p>平台通知下发记录</p></div>
                </div>
                <c:choose>
                    <c:when test="${not empty recentLogs}">
                        <div class="sent-notice-list">
                            <c:forEach var="log" items="${recentLogs}">
                                <div class="sent-notice-item">
                                    <p>${fn:escapeXml(log.detail)}</p>
                                    <small><c:out value="${log.adminNickname}"/> · ${gh:fmt(log.createdAt, 'yyyy-MM-dd HH:mm')}</small>
                                </div>
                            </c:forEach>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="mini-empty"><span>✉</span><div><strong>还没有发送记录</strong><p>发送第一条平台通知后，记录会显示在这里。</p></div></div>
                    </c:otherwise>
                </c:choose>
            </div>
        </aside>
    </div>
</section>

<%@ include file="../common/footer.jspf" %>
