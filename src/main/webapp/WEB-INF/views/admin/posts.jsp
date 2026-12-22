<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="gh" uri="http://gameshare.local/functions" %>
<c:set var="pageTitle" value="帖子审核"/>
<c:set var="activeNav" value="admin"/>
<%@ include file="../common/header.jspf" %>

<section class="page-hero page-hero-sm admin-hero">
    <div class="shell">
        <nav class="breadcrumb" aria-label="面包屑"><a href="${ctx}/home">首页</a><span>/</span><a href="${ctx}/admin">审核工作台</a><span>/</span><span>帖子审核</span></nav>
        <div class="page-hero-row">
            <div>
                <span class="section-kicker">POST MODERATION</span>
                <h1>帖子审核</h1>
                <p>审核通过后帖子才会出现在社区首页；驳回时请写明原因，帮助作者改进内容。</p>
            </div>
            <div class="hero-actions">
                <a class="btn btn-ghost" href="${ctx}/admin/reports">评论举报复核</a>
                <a class="btn btn-primary" href="${ctx}/admin">返回工作台 <span>→</span></a>
            </div>
        </div>
    </div>
</section>

<section class="shell section-tight">
    <div class="admin-toolbar">
        <div class="tab-bar tab-bar-flush">
            <a class="tab-item ${statusFilter == 'PENDING' ? 'active' : ''}" href="${ctx}/admin/posts?status=PENDING">待审核</a>
            <a class="tab-item ${statusFilter == 'APPROVED' ? 'active' : ''}" href="${ctx}/admin/posts?status=APPROVED">已通过</a>
            <a class="tab-item ${statusFilter == 'REJECTED' ? 'active' : ''}" href="${ctx}/admin/posts?status=REJECTED">未通过</a>
            <a class="tab-item ${statusFilter == 'ALL' ? 'active' : ''}" href="${ctx}/admin/posts?status=ALL">全部帖子</a>
        </div>
        <form class="admin-search" action="${ctx}/admin/posts" method="get" role="search">
            <input type="hidden" name="status" value="${statusFilter}">
            <span class="search-icon" aria-hidden="true">⌕</span>
            <input type="search" name="q" value="${fn:escapeXml(searchKeyword)}" maxlength="60" placeholder="搜索标题、正文或作者…" aria-label="搜索帖子">
            <button type="submit" class="btn btn-ghost btn-sm">搜索</button>
        </form>
    </div>

    <div class="admin-list-head">
        <span>共 <strong>${pageResult.totalItems}</strong> 篇符合条件的帖子</span>
        <c:if test="${not empty searchKeyword}">
            <span>关键词：“<c:out value="${searchKeyword}"/>” <a class="text-link" href="${ctx}/admin/posts?status=${statusFilter}">清除搜索</a></span>
        </c:if>
    </div>

    <c:choose>
        <c:when test="${not empty pageResult.items}">
            <div class="admin-post-list">
                <c:forEach var="post" items="${pageResult.items}">
                    <article class="admin-post-card" id="post-${post.id}">
                        <a class="admin-post-cover ${empty post.coverUrl ? 'cover-fallback'.concat(' cat-').concat(post.category.color) : ''}" href="${ctx}/post?id=${post.id}" target="_blank" rel="noopener" aria-label="查看帖子">
                            <c:choose>
                                <c:when test="${not empty post.coverUrl}">
                                    <img src="${ctx}${post.coverUrl}" alt="${fn:escapeXml(post.title)}">
                                </c:when>
                                <c:otherwise>
                                    <span class="cover-orb">${post.category.icon}</span>
                                    <span class="cover-word">${post.category.name}</span>
                                </c:otherwise>
                            </c:choose>
                        </a>
                        <div class="admin-post-main">
                            <div class="admin-post-top">
                                <div class="admin-post-tags">
                                    <span class="category-pill cat-bg-${post.category.color}">${post.category.icon} ${post.category.name}</span>
                                    <span class="status-pill status-${fn:toLowerCase(post.status)}">${post.statusLabel}</span>
                                </div>
                                <span class="admin-post-time">${gh:fmt(post.createdAt, 'yyyy-MM-dd HH:mm')}</span>
                            </div>
                            <h3 class="admin-post-title">
                                <a href="${ctx}/post?id=${post.id}" target="_blank" rel="noopener"><c:out value="${post.title}"/></a>
                            </h3>
                            <div class="admin-post-meta">
                                <span class="mini-author">
                                    <c:choose>
                                        <c:when test="${not empty post.author.avatarUrl}">
                                            <img class="avatar avatar-xs" src="${ctx}${post.author.avatarUrl}" alt="">
                                        </c:when>
                                        <c:otherwise>
                                            <span class="avatar avatar-xs ${post.author.avatarTone}" aria-hidden="true">${post.author.initial}</span>
                                        </c:otherwise>
                                    </c:choose>
                                    <c:out value="${post.author.nickname}"/>
                                </span>
                                <span>正文 ${fn:length(post.content)} 字</span>
                                <c:if test="${post.approved}">
                                    <span>♥ ${post.likeCount}</span><span>✎ ${post.commentCount}</span><span>◉ ${post.viewCount}</span>
                                </c:if>
                                <c:if test="${not empty post.reviewedAt}">
                                    <span>审核于 ${gh:fmt(post.reviewedAt, 'MM-dd HH:mm')}</span>
                                </c:if>
                            </div>
                            <p class="admin-post-excerpt"><c:out value="${post.excerpt}"/></p>
                            <c:if test="${not empty post.tags}">
                                <div class="tag-row">
                                    <c:forEach var="tag" items="${post.tags}"><span class="tag">#<c:out value="${tag}"/></span></c:forEach>
                                </div>
                            </c:if>
                            <c:if test="${post.rejected}">
                                <div class="reject-note"><strong>驳回原因</strong><span><c:out value="${post.rejectReason}"/></span></div>
                            </c:if>
                            <c:if test="${post.pending}">
                                <div class="review-box">
                                    <div class="review-box-label"><span>审核操作</span><small>通过后立即公开并通知作者；驳回会保留原因供作者查看。</small></div>
                                    <div class="review-actions">
                                        <form action="${ctx}/admin/posts" method="post" data-confirm="确定通过《${fn:escapeXml(post.title)}》吗？通过后将立即在社区公开展示，并通知作者。">
                                            <input type="hidden" name="_csrf" value="${fn:escapeXml(csrfToken)}">
                                            <input type="hidden" name="postId" value="${post.id}">
                                            <input type="hidden" name="decision" value="APPROVE">
                                            <input type="hidden" name="returnUrl" value="${fn:escapeXml(returnUrl)}">
                                            <button type="submit" class="btn btn-success">✓ 通过并公开</button>
                                        </form>
                                        <form action="${ctx}/admin/posts" method="post" class="reject-form" data-confirm="确定驳回《${fn:escapeXml(post.title)}》吗？驳回原因会发送给作者。">
                                            <input type="hidden" name="_csrf" value="${fn:escapeXml(csrfToken)}">
                                            <input type="hidden" name="postId" value="${post.id}">
                                            <input type="hidden" name="decision" value="REJECT">
                                            <input type="hidden" name="returnUrl" value="${fn:escapeXml(returnUrl)}">
                                            <input type="text" name="reason" maxlength="300" required minlength="2" placeholder="填写驳回原因（2-300 字），例如：正文字数过少，请补充具体内容">
                                            <button type="submit" class="btn btn-danger">驳回帖子</button>
                                        </form>
                                    </div>
                                </div>
                            </c:if>
                            <div class="admin-post-links">
                                <a class="text-link" href="${ctx}/post?id=${post.id}" target="_blank" rel="noopener">在新窗口查看完整帖子 <span>↗</span></a>
                            </div>
                        </div>
                    </article>
                </c:forEach>
            </div>
            <%@ include file="../common/pagination.jspf" %>
        </c:when>
        <c:otherwise>
            <div class="empty-state">
                <div class="empty-art">✓</div>
                <h3>这个状态下没有帖子</h3>
                <p>
                    <c:choose>
                        <c:when test="${statusFilter == 'PENDING'}">待审核队列已经清空，所有新帖子都处理完毕。</c:when>
                        <c:when test="${not empty searchKeyword}">没有找到符合关键词的帖子，试试清除搜索条件。</c:when>
                        <c:otherwise>切换其他状态查看已处理的帖子。</c:otherwise>
                    </c:choose>
                </p>
                <c:if test="${not empty searchKeyword}">
                    <a class="btn btn-primary" href="${ctx}/admin/posts?status=${statusFilter}">清除搜索</a>
                </c:if>
            </div>
        </c:otherwise>
    </c:choose>
</section>

<%@ include file="../common/footer.jspf" %>
