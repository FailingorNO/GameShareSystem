<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="gh" uri="http://gameshare.local/functions" %>
<c:set var="pageTitle" value="我的收藏"/>
<c:set var="activeNav" value="community"/>
<%@ include file="common/header.jspf" %>

<section class="page-hero page-hero-sm">
    <div class="shell">
        <nav class="breadcrumb" aria-label="面包屑"><a href="${ctx}/home">首页</a><span>/</span><a href="${ctx}/user">个人主页</a><span>/</span><span>我的收藏</span></nav>
        <div class="page-hero-row">
            <div>
                <span class="section-kicker">SAVED FOR LATER</span>
                <h1>我的收藏</h1>
                <p>把值得反复阅读的攻略与故事留在这里，随时回来看看。</p>
            </div>
            <a class="btn btn-ghost" href="${ctx}/posts">继续逛逛社区 <span>→</span></a>
        </div>
    </div>
</section>

<section class="shell section-tight">
    <c:choose>
        <c:when test="${not empty pageResult.items}">
            <div class="result-line">共收藏了 <strong>${pageResult.totalItems}</strong> 篇帖子</div>
            <div class="post-grid">
                <c:forEach var="post" items="${pageResult.items}">
                    <c:set var="showStatus" value="${false}"/>
                    <%@ include file="common/post-card.jspf" %>
                </c:forEach>
            </div>
            <%@ include file="common/pagination.jspf" %>
        </c:when>
        <c:otherwise>
            <div class="empty-state">
                <div class="empty-art">☆</div>
                <h3>收藏夹还是空的</h3>
                <p>在帖子详情页点击“收藏”，就能把喜欢的内容保存在这里。</p>
                <a class="btn btn-primary" href="${ctx}/posts">去发现好帖子</a>
            </div>
        </c:otherwise>
    </c:choose>
</section>

<%@ include file="common/footer.jspf" %>
