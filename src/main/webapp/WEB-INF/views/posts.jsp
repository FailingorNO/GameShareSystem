<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="gh" uri="http://gameshare.local/functions" %>
<c:set var="pageTitle" value="社区广场"/>
<c:set var="activeNav" value="community"/>
<%@ include file="common/header.jspf" %>

<section class="page-hero page-hero-sm">
    <div class="shell">
        <nav class="breadcrumb" aria-label="面包屑">
            <a href="${ctx}/home">首页</a><span>/</span><span>社区广场</span>
        </nav>
        <div class="page-hero-row">
            <div>
                <span class="section-kicker">COMMUNITY PLAZA</span>
                <h1>社区广场</h1>
                <p>攻略、评测、开黑与创作——找到属于你的游戏话题。</p>
            </div>
            <a class="btn btn-primary" href="${ctx}/post/new"><span class="btn-plus">＋</span> 发布帖子</a>
        </div>
        <form class="filter-search" action="${ctx}/posts" method="get" role="search">
            <span class="search-icon" aria-hidden="true">⌕</span>
            <input type="search" name="q" value="${fn:escapeXml(searchKeyword)}" maxlength="60" placeholder="搜索帖子标题、正文或标签…" aria-label="搜索帖子">
            <c:if test="${not empty selectedCategory}">
                <input type="hidden" name="category" value="${selectedCategory}">
            </c:if>
            <c:if test="${sort == 'hot'}">
                <input type="hidden" name="sort" value="hot">
            </c:if>
            <button class="btn btn-primary" type="submit">搜索</button>
        </form>
    </div>
</section>

<section class="shell section-tight">
    <div class="filter-panel">
        <div class="filter-row">
            <span class="filter-label">分类</span>
            <div class="filter-chips">
                <c:url var="allCatUrl" value="/posts">
                    <c:param name="q" value="${searchKeyword}"/>
                    <c:param name="sort" value="${sort}"/>
                </c:url>
                <a class="filter-chip ${empty selectedCategory ? 'active' : ''}" href="${allCatUrl}">全部话题</a>
                <c:forEach var="cat" items="${categories}">
                    <c:url var="catUrl" value="/posts">
                        <c:param name="q" value="${searchKeyword}"/>
                        <c:param name="sort" value="${sort}"/>
                        <c:param name="category" value="${cat.id}"/>
                    </c:url>
                    <a class="filter-chip ${selectedCategory == cat.id ? 'active' : ''}" href="${catUrl}">
                        <span>${cat.icon}</span> ${cat.name}
                        <span class="chip-count">${cat.postCount}</span>
                    </a>
                </c:forEach>
            </div>
        </div>
        <div class="filter-row filter-row-bottom">
            <span class="filter-label">排序</span>
            <div class="sort-tabs">
                <form action="${ctx}/posts" method="get">
                    <input type="hidden" name="q" value="${fn:escapeXml(searchKeyword)}">
                    <c:if test="${not empty selectedCategory}"><input type="hidden" name="category" value="${selectedCategory}"></c:if>
                    <input type="hidden" name="sort" value="latest">
                    <button class="sort-btn ${sort != 'hot' ? 'active' : ''}" type="submit">最新发布</button>
                </form>
                <form action="${ctx}/posts" method="get">
                    <input type="hidden" name="q" value="${fn:escapeXml(searchKeyword)}">
                    <c:if test="${not empty selectedCategory}"><input type="hidden" name="category" value="${selectedCategory}"></c:if>
                    <input type="hidden" name="sort" value="hot">
                    <button class="sort-btn ${sort == 'hot' ? 'active' : ''}" type="submit">热门讨论</button>
                </form>
            </div>
            <div class="result-summary">
                共 <strong>${pageResult.totalItems}</strong> 篇帖子
                <c:if test="${not empty searchKeyword}">
                    <span class="summary-sep">·</span>
                    搜索 “<em><c:out value="${searchKeyword}"/></em>”
                    <a class="clear-filter" href="${ctx}/posts">清除筛选</a>
                </c:if>
            </div>
        </div>
    </div>

    <c:choose>
        <c:when test="${not empty pageResult.items}">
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
                <div class="empty-art">⌕</div>
                <h3>没有找到相关帖子</h3>
                <p>换一个关键词，或清除筛选条件后再试试。</p>
                <a class="btn btn-primary" href="${ctx}/posts">查看全部帖子</a>
            </div>
        </c:otherwise>
    </c:choose>
</section>

<%@ include file="common/footer.jspf" %>
