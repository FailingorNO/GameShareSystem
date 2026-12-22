<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="gh" uri="http://gameshare.local/functions" %>
<c:set var="pageTitle" value="审核工作台"/>
<c:set var="activeNav" value="admin"/>
<%@ include file="../common/header.jspf" %>

<section class="page-hero page-hero-sm admin-hero">
    <div class="shell">
        <nav class="breadcrumb" aria-label="面包屑"><a href="${ctx}/home">首页</a><span>/</span><span>管理后台</span><span>/</span><span>审核工作台</span></nav>
        <div class="page-hero-row">
            <div>
                <span class="section-kicker">ADMIN CONSOLE</span>
                <h1>审核工作台</h1>
                <p>欢迎回来，<c:out value="${loginUser.nickname}"/>。在这里处理帖子审核、举报复核和社区日常运营。</p>
            </div>
            <div class="hero-actions">
                <a class="btn btn-ghost" href="${ctx}/admin/users">用户管理</a>
                <a class="btn btn-primary" href="${ctx}/admin/notices">发送系统通知 <span>→</span></a>
            </div>
        </div>
    </div>
</section>

<section class="shell section-tight">
    <div class="admin-stat-grid">
        <a class="admin-stat admin-stat-amber" href="${ctx}/admin/posts?status=PENDING">
            <div class="admin-stat-top"><span class="admin-stat-label">待审核帖子</span><span class="admin-stat-icon">⌛</span></div>
            <strong>${stats.pendingPostCount}</strong>
            <span class="admin-stat-sub">需要人工审核后公开展示 <em>→</em></span>
        </a>
        <a class="admin-stat admin-stat-rose" href="${ctx}/admin/reports">
            <div class="admin-stat-top"><span class="admin-stat-label">待复核评论</span><span class="admin-stat-icon">⚑</span></div>
            <strong>${stats.pendingReportCommentCount}</strong>
            <span class="admin-stat-sub">共 ${stats.pendingReportCount} 条举报等待处理 <em>→</em></span>
        </a>
        <a class="admin-stat admin-stat-violet" href="${ctx}/admin/users">
            <div class="admin-stat-top"><span class="admin-stat-label">普通用户</span><span class="admin-stat-icon">◈</span></div>
            <strong>${stats.normalUserCount}</strong>
            <span class="admin-stat-sub">其中 ${stats.activeUserCount} 位账号状态正常 <em>→</em></span>
        </a>
        <div class="admin-stat admin-stat-mint">
            <div class="admin-stat-top"><span class="admin-stat-label">公开展示帖子</span><span class="admin-stat-icon">✦</span></div>
            <strong>${stats.approvedPostCount}</strong>
            <span class="admin-stat-sub">今日新增 ${stats.todayPosts} 篇 · 今日评论 ${stats.todayComments} 条</span>
        </div>
    </div>

    <div class="admin-layout">
        <div class="admin-main-col">
            <section class="panel-card">
                <div class="panel-head panel-head-row">
                    <div>
                        <span class="section-kicker">POST REVIEW QUEUE</span>
                        <h2>待审核帖子</h2>
                        <p>按发布时间倒序展示，进入审核队列后可查看详情并通过或驳回。</p>
                    </div>
                    <a class="btn btn-ghost btn-sm" href="${ctx}/admin/posts?status=PENDING">全部审核队列 <span>→</span></a>
                </div>
                <c:choose>
                    <c:when test="${not empty pendingPosts}">
                        <div class="pending-post-list">
                            <c:forEach var="p" items="${pendingPosts}">
                                <div class="pending-post-row">
                                    <div class="pending-post-main">
                                        <a class="pending-post-title" href="${ctx}/post?id=${p.id}" target="_blank" rel="noopener"><c:out value="${p.title}"/></a>
                                        <div class="pending-post-meta">
                                            <span class="category-inline">${p.category.icon} ${p.category.name}</span>
                                            <span>作者：<c:out value="${p.author.nickname}"/></span>
                                            <span>${gh:fmt(p.createdAt, 'MM-dd HH:mm')}</span>
                                            <span>${fn:length(p.content)} 字</span>
                                        </div>
                                        <p class="pending-post-excerpt"><c:out value="${p.excerpt}"/></p>
                                    </div>
                                    <div class="pending-post-actions">
                                        <a class="btn btn-ghost btn-sm" href="${ctx}/post?id=${p.id}" target="_blank" rel="noopener">预览</a>
                                        <a class="btn btn-primary btn-sm" href="${ctx}/admin/posts?status=PENDING#post-${p.id}">去审核 <span>→</span></a>
                                    </div>
                                </div>
                            </c:forEach>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="mini-empty"><span>✓</span><div><strong>待审核队列已清空</strong><p>目前没有等待审核的新帖子。</p></div></div>
                    </c:otherwise>
                </c:choose>
            </section>

            <section class="panel-card">
                <div class="panel-head panel-head-row">
                    <div>
                        <span class="section-kicker">REPORTED COMMENTS</span>
                        <h2>待处理举报</h2>
                        <p>评论被举报后进入人工复核，同一条评论的多条举报会合并处理。</p>
                    </div>
                    <a class="btn btn-ghost btn-sm" href="${ctx}/admin/reports">举报复核中心 <span>→</span></a>
                </div>
                <c:choose>
                    <c:when test="${not empty pendingReports}">
                        <div class="pending-report-list">
                            <c:forEach var="rv" items="${pendingReports}" end="2">
                                <div class="pending-report-row">
                                    <div class="pending-report-head">
                                        <div class="pending-report-author">
                                            <c:choose>
                                                <c:when test="${not empty rv.comment.userAvatar}">
                                                    <img class="avatar avatar-xs" src="${ctx}${rv.comment.userAvatar}" alt="">
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="avatar avatar-xs ${rv.comment.avatarTone}" aria-hidden="true">${rv.comment.initial}</span>
                                                </c:otherwise>
                                            </c:choose>
                                            <strong><c:out value="${rv.comment.userNickname}"/></strong>
                                            <span>评论于《<c:out value="${rv.postTitle}"/>》</span>
                                        </div>
                                        <span class="report-count-pill">${fn:length(rv.reports)} 条举报</span>
                                    </div>
                                    <blockquote class="report-quote"><c:out value="${rv.comment.content}"/></blockquote>
                                    <div class="pending-report-reasons">
                                        <c:forEach var="r" items="${rv.reports}">
                                            <span><strong><c:out value="${r.reasonLabel}"/></strong><c:if test="${not empty r.detail}"> · <c:out value="${r.detail}"/></c:if></span>
                                        </c:forEach>
                                    </div>
                                    <a class="text-link" href="${ctx}/admin/reports#comment-${rv.comment.id}">查看详情并处理 <span>→</span></a>
                                </div>
                            </c:forEach>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="mini-empty"><span>✓</span><div><strong>没有待复核的举报</strong><p>社区评论氛围良好，暂无需要处理的举报。</p></div></div>
                    </c:otherwise>
                </c:choose>
            </section>
        </div>

        <aside class="admin-side-col">
            <section class="panel-card">
                <div class="panel-head"><span class="section-kicker">ACTIVITY LOG</span><h2>最近审核动态</h2></div>
                <div class="log-timeline">
                    <c:forEach var="log" items="${recentLogs}">
                        <div class="log-item">
                            <span class="log-dot log-${fn:toLowerCase(log.action)}"></span>
                            <div class="log-body">
                                <div class="log-head">
                                    <strong>${log.actionLabel}</strong>
                                    <span>${gh:fmt(log.createdAt, 'MM-dd HH:mm')}</span>
                                </div>
                                <p>${fn:escapeXml(log.detail)}</p>
                                <small>操作人：<c:out value="${log.adminNickname}"/> · 对象 ${log.targetType} #${log.targetId}</small>
                            </div>
                        </div>
                    </c:forEach>
                </div>
                <a class="side-link" href="${ctx}/admin/reports#history">查看举报处理历史 <span>→</span></a>
            </section>

            <section class="panel-card admin-overview-card">
                <div class="panel-head"><span class="section-kicker">COMMUNITY PULSE</span><h2>社区今日脉搏</h2></div>
                <div class="overview-grid">
                    <div><strong>${stats.todayNewUsers}</strong><span>今日新成员</span></div>
                    <div><strong>${stats.todayPosts}</strong><span>今日新帖子</span></div>
                    <div><strong>${stats.todayComments}</strong><span>今日评论</span></div>
                    <div><strong>${stats.orderCount}</strong><span>累计兑换订单</span></div>
                    <div><strong>${stats.commentCount}</strong><span>可见评论总数</span></div>
                    <div><strong>${stats.postCount}</strong><span>帖子总数（未删）</span></div>
                </div>
            </section>

            <section class="panel-card admin-guide-card">
                <div class="panel-head"><h2>处置指引</h2></div>
                <ul class="admin-guide">
                    <li><span>01</span><p>帖子：通过后公开展示；驳回时必须填写明确原因，作者可修改后重新提交。</p></li>
                    <li><span>02</span><p>举报：核实评论内容后，可扣积分、封禁评论权限，或反馈“未发现不良言行”。</p></li>
                    <li><span>03</span><p>账号：只能管理普通用户；停用账号会立即使其所有登录会话失效。</p></li>
                    <li><span>04</span><p>所有审核与账号操作都会写入操作日志，并向相关用户发送通知。</p></li>
                </ul>
            </section>
        </aside>
    </div>
</section>

<%@ include file="../common/footer.jspf" %>
