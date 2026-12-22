<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="gh" uri="http://gameshare.local/functions" %>
<c:set var="pageTitle" value="我的帖子"/>
<c:set var="activeNav" value="community"/>
<%@ include file="common/header.jspf" %>

<section class="page-hero page-hero-sm">
    <div class="shell">
        <nav class="breadcrumb" aria-label="面包屑"><a href="${ctx}/home">首页</a><span>/</span><a href="${ctx}/user">个人主页</a><span>/</span><span>我的帖子</span></nav>
        <div class="page-hero-row">
            <div>
                <span class="section-kicker">MY STORIES</span>
                <h1>我的帖子</h1>
                <p>管理你发布的每一篇内容，查看审核状态与驳回原因。</p>
            </div>
            <a class="btn btn-primary" href="${ctx}/post/new"><span class="btn-plus">＋</span> 写一篇新帖子</a>
        </div>
    </div>
</section>

<section class="shell section-tight">
    <div class="tab-bar">
        <a class="tab-item ${statusFilter == 'ALL' ? 'active' : ''}" href="${ctx}/my/posts?status=ALL">全部 <span>${countAll}</span></a>
        <a class="tab-item ${statusFilter == 'PENDING' ? 'active' : ''}" href="${ctx}/my/posts?status=PENDING">待审核 <span>${countPending}</span></a>
        <a class="tab-item ${statusFilter == 'APPROVED' ? 'active' : ''}" href="${ctx}/my/posts?status=APPROVED">已通过 <span>${countApproved}</span></a>
        <a class="tab-item ${statusFilter == 'REJECTED' ? 'active' : ''}" href="${ctx}/my/posts?status=REJECTED">未通过 <span>${countRejected}</span></a>
    </div>
    <div class="tab-note">
        <span>ⓘ</span>
        <p>编辑已通过或被驳回的帖子后，内容会重新进入待审核状态；编辑不会重复发放发帖积分。</p>
    </div>

    <c:choose>
        <c:when test="${not empty pageResult.items}">
            <div class="post-grid">
                <c:forEach var="post" items="${pageResult.items}">
                    <c:set var="showStatus" value="${true}"/>
                    <%@ include file="common/post-card.jspf" %>
                </c:forEach>
            </div>
            <%@ include file="common/pagination.jspf" %>
        </c:when>
        <c:otherwise>
            <div class="empty-state">
                <div class="empty-art">✎</div>
                <c:choose>
                    <c:when test="${statusFilter == 'ALL'}">
                        <h3>还没有发布过帖子</h3>
                        <p>把最近的一次通关、开黑或桌搭记录下来，分享给同好。</p>
                        <a class="btn btn-primary" href="${ctx}/post/new">开始写第一篇</a>
                    </c:when>
                    <c:otherwise>
                        <h3>这个状态下暂时没有帖子</h3>
                        <p>切换其他状态看看，或者发布一篇新内容。</p>
                        <a class="btn btn-primary" href="${ctx}/post/new">发布帖子</a>
                    </c:otherwise>
                </c:choose>
            </div>
        </c:otherwise>
    </c:choose>
</section>

<%@ include file="common/footer.jspf" %>
