<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="gh" uri="http://gameshare.local/functions" %>
<c:set var="pageTitle" value="消息中心"/>
<c:set var="activeNav" value="notifications"/>
<%@ include file="common/header.jspf" %>

<section class="page-hero page-hero-sm">
    <div class="shell">
        <nav class="breadcrumb" aria-label="面包屑"><a href="${ctx}/home">首页</a><span>/</span><span>消息中心</span></nav>
        <div class="page-hero-row">
            <div>
                <span class="section-kicker">INBOX &amp; UPDATES</span>
                <h1>消息中心</h1>
                <p>平台通知、审核结果和每一次互动回应，都会安静地留在这里。</p>
            </div>
            <form action="${ctx}/notifications" method="post" class="mark-all-form">
                <input type="hidden" name="_csrf" value="${fn:escapeXml(csrfToken)}">
                <input type="hidden" name="action" value="readAll">
                <input type="hidden" name="returnUrl" value="${fn:escapeXml(returnUrl)}">
                <button type="submit" class="btn btn-ghost" ${unreadNotificationCount > 0 ? '' : 'disabled'}>
                    <span>✓</span> ${unreadNotificationCount > 0 ? '全部标为已读' : '全部消息已读'}
                </button>
            </form>
        </div>
        <div class="inbox-summary">
            <div class="inbox-summary-main">
                <span class="inbox-dot"></span>
                <strong>${unreadNotificationCount}</strong> 条未读消息
            </div>
            <span class="inbox-summary-tip">点击任意消息即可查看详情并自动标为已读</span>
        </div>
    </div>
</section>

<section class="shell section-tight">
    <div class="notice-toolbar">
        <div class="tab-bar tab-bar-flush">
            <c:url var="catAllUrl" value="/notifications"><c:param name="category" value="ALL"/><c:param name="filter" value="${readFilter}"/></c:url>
            <c:url var="catSystemUrl" value="/notifications"><c:param name="category" value="SYSTEM"/><c:param name="filter" value="${readFilter}"/></c:url>
            <c:url var="catInteractionUrl" value="/notifications"><c:param name="category" value="INTERACTION"/><c:param name="filter" value="${readFilter}"/></c:url>
            <a class="tab-item ${categoryFilter == 'ALL' ? 'active' : ''}" href="${catAllUrl}">全部消息</a>
            <a class="tab-item ${categoryFilter == 'SYSTEM' ? 'active' : ''}" href="${catSystemUrl}">系统通知</a>
            <a class="tab-item ${categoryFilter == 'INTERACTION' ? 'active' : ''}" href="${catInteractionUrl}">互动消息</a>
        </div>
        <div class="read-filter">
            <c:url var="readAllUrl" value="/notifications"><c:param name="category" value="${categoryFilter}"/><c:param name="filter" value="all"/></c:url>
            <c:url var="readUnreadUrl" value="/notifications"><c:param name="category" value="${categoryFilter}"/><c:param name="filter" value="unread"/></c:url>
            <a class="${readFilter == 'all' ? 'active' : ''}" href="${readAllUrl}">全部</a>
            <a class="${readFilter == 'unread' ? 'active' : ''}" href="${readUnreadUrl}">只看未读</a>
        </div>
    </div>

    <c:choose>
        <c:when test="${not empty pageResult.items}">
            <div class="notice-list">
                <c:forEach var="n" items="${pageResult.items}">
                    <a class="notice-item ${n.read ? '' : 'unread'}" href="${ctx}/notifications/open?id=${n.id}">
                        <div class="notice-avatar">
                            <c:choose>
                                <c:when test="${not empty n.actorId}">
                                    <c:choose>
                                        <c:when test="${not empty n.actorAvatar}">
                                            <img class="avatar avatar-md" src="${ctx}${n.actorAvatar}" alt="">
                                        </c:when>
                                        <c:otherwise>
                                            <span class="avatar avatar-md ${n.actorTone}" aria-hidden="true">${n.actorInitial}</span>
                                        </c:otherwise>
                                    </c:choose>
                                </c:when>
                                <c:otherwise>
                                    <span class="system-avatar ${n.system ? 'system' : 'interaction'}">${n.typeIcon}</span>
                                </c:otherwise>
                            </c:choose>
                            <c:if test="${!n.read}"><span class="unread-pin" aria-label="未读"></span></c:if>
                        </div>
                        <div class="notice-body">
                            <div class="notice-meta">
                                <span class="notice-tag ${n.system ? 'notice-tag-system' : 'notice-tag-interaction'}">${n.system ? '系统通知' : '互动消息'}</span>
                                <span class="notice-time">${gh:fmt(n.createdAt, 'yyyy-MM-dd HH:mm')}</span>
                                <c:if test="${!n.read}"><span class="notice-unread-label">未读</span></c:if>
                            </div>
                            <h3><c:out value="${n.title}"/></h3>
                            <p><c:out value="${n.content}"/></p>
                        </div>
                        <span class="notice-arrow" aria-hidden="true">→</span>
                    </a>
                </c:forEach>
            </div>
            <%@ include file="common/pagination.jspf" %>
        </c:when>
        <c:otherwise>
            <div class="empty-state">
                <div class="empty-art">◉</div>
                <c:choose>
                    <c:when test="${readFilter == 'unread'}">
                        <h3>没有未读消息</h3>
                        <p>所有消息都已经看过啦，切换“全部”可以回看历史通知。</p>
                        <a class="btn btn-ghost" href="${ctx}/notifications?category=${categoryFilter}&filter=all">查看全部消息</a>
                    </c:when>
                    <c:otherwise>
                        <h3>这里暂时很安静</h3>
                        <p>当有人点赞、评论或关注你，或者帖子审核有结果时，会在这里通知你。</p>
                        <a class="btn btn-primary" href="${ctx}/posts">去社区逛逛</a>
                    </c:otherwise>
                </c:choose>
            </div>
        </c:otherwise>
    </c:choose>
</section>

<%@ include file="common/footer.jspf" %>
