<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="gh" uri="http://gameshare.local/functions" %>
<c:set var="pageTitle" value="用户管理"/>
<c:set var="activeNav" value="admin-users"/>
<%@ include file="../common/header.jspf" %>

<section class="page-hero page-hero-sm admin-hero">
    <div class="shell">
        <nav class="breadcrumb" aria-label="面包屑"><a href="${ctx}/home">首页</a><span>/</span><a href="${ctx}/admin">审核工作台</a><span>/</span><span>用户管理</span></nav>
        <div class="page-hero-row">
            <div>
                <span class="section-kicker">MEMBER MANAGEMENT</span>
                <h1>普通用户管理</h1>
                <p>管理普通用户的账号状态与评论权限。停用账号会立即让其所有登录会话失效。</p>
            </div>
            <div class="hero-actions">
                <a class="btn btn-ghost" href="${ctx}/admin/posts?status=PENDING">帖子审核队列</a>
                <a class="btn btn-primary" href="${ctx}/admin/notices">发送系统通知 <span>→</span></a>
            </div>
        </div>
    </div>
</section>

<section class="shell section-tight">
    <div class="admin-toolbar">
        <div class="tab-bar tab-bar-flush">
            <a class="tab-item ${statusFilter == 'ALL' ? 'active' : ''}" href="${ctx}/admin/users?status=ALL">全部普通用户</a>
            <a class="tab-item ${statusFilter == 'ACTIVE' ? 'active' : ''}" href="${ctx}/admin/users?status=ACTIVE">正常账号</a>
            <a class="tab-item ${statusFilter == 'DISABLED' ? 'active' : ''}" href="${ctx}/admin/users?status=DISABLED">已停用账号</a>
        </div>
        <form class="admin-search" action="${ctx}/admin/users" method="get" role="search">
            <input type="hidden" name="status" value="${statusFilter}">
            <span class="search-icon" aria-hidden="true">⌕</span>
            <input type="search" name="q" value="${fn:escapeXml(searchKeyword)}" maxlength="60" placeholder="搜索用户名、昵称或邮箱…" aria-label="搜索用户">
            <button type="submit" class="btn btn-ghost btn-sm">搜索</button>
        </form>
    </div>

    <div class="admin-list-head">
        <span>共 <strong>${pageResult.totalItems}</strong> 位符合条件的普通用户</span>
        <span class="muted-note">管理员账号拥有全部社区功能与审核管理权限，不在此列表中操作</span>
    </div>

    <c:choose>
        <c:when test="${not empty pageResult.items}">
            <div class="admin-user-list">
                <c:forEach var="user" items="${pageResult.items}">
                    <article class="admin-user-card ${user.active ? '' : 'user-disabled'}">
                        <div class="admin-user-info">
                            <c:choose>
                                <c:when test="${not empty user.avatarUrl}">
                                    <img class="avatar avatar-lg" src="${ctx}${user.avatarUrl}" alt="">
                                </c:when>
                                <c:otherwise>
                                    <span class="avatar avatar-lg ${user.avatarTone}" aria-hidden="true">${user.initial}</span>
                                </c:otherwise>
                            </c:choose>
                            <div class="admin-user-text">
                                <div class="admin-user-name">
                                    <a href="${ctx}/user?id=${user.id}" target="_blank" rel="noopener"><c:out value="${user.nickname}"/></a>
                                    <span class="role-pill role-user">普通用户</span>
                                    <span class="status-pill ${user.active ? 'status-approved' : 'status-disabled'}">${user.active ? '账号正常' : '已停用'}</span>
                                </div>
                                <div class="admin-user-handle">@<c:out value="${user.username}"/> · UID ${user.id}</div>
                                <div class="admin-user-email"><c:out value="${user.email}"/></div>
                                <div class="admin-user-dates">
                                    <span>注册 ${gh:fmt(user.createdAt, 'yyyy-MM-dd')}</span>
                                    <span>最近登录 ${empty user.lastLoginAt ? '从未登录' : gh:fmt(user.lastLoginAt, 'yyyy-MM-dd HH:mm')}</span>
                                </div>
                            </div>
                        </div>

                        <div class="admin-user-numbers">
                            <div><strong>${user.points}</strong><span>积分余额</span></div>
                            <div><strong>${user.postCount}</strong><span>发帖数</span></div>
                            <div><strong>${user.commentCount}</strong><span>可见评论</span></div>
                        </div>

                        <div class="admin-user-permission">
                            <span class="cell-label">评论权限</span>
                            <c:choose>
                                <c:when test="${user.commentBanned}">
                                    <span class="permission-state banned">⚑ 暂停中</span>
                                    <small>至 ${gh:fmt(user.commentBannedUntil, 'yyyy-MM-dd HH:mm')}</small>
                                </c:when>
                                <c:when test="${not empty user.commentBannedUntil}">
                                    <span class="permission-state normal">✓ 正常（原封禁已到期）</span>
                                    <small>之前截止：${gh:fmt(user.commentBannedUntil, 'yyyy-MM-dd HH:mm')}</small>
                                </c:when>
                                <c:otherwise>
                                    <span class="permission-state normal">✓ 正常</span>
                                    <small>可正常发表评论与回复</small>
                                </c:otherwise>
                            </c:choose>
                        </div>

                        <div class="admin-user-actions">
                            <c:choose>
                                <c:when test="${user.active}">
                                    <form action="${ctx}/admin/users" method="post" data-confirm="确定停用「${fn:escapeXml(user.nickname)}」的账号吗？该用户将立即被强制退出且无法再次登录，直到你恢复账号。">
                                        <input type="hidden" name="_csrf" value="${fn:escapeXml(csrfToken)}">
                                        <input type="hidden" name="targetUserId" value="${user.id}">
                                        <input type="hidden" name="action" value="disable">
                                        <input type="hidden" name="returnUrl" value="${fn:escapeXml(returnUrl)}">
                                        <button type="submit" class="btn btn-danger btn-sm">停用账号</button>
                                    </form>
                                </c:when>
                                <c:otherwise>
                                    <form action="${ctx}/admin/users" method="post" data-confirm="确定恢复「${fn:escapeXml(user.nickname)}」的账号吗？恢复后该用户可以重新登录并收到通知。">
                                        <input type="hidden" name="_csrf" value="${fn:escapeXml(csrfToken)}">
                                        <input type="hidden" name="targetUserId" value="${user.id}">
                                        <input type="hidden" name="action" value="enable">
                                        <input type="hidden" name="returnUrl" value="${fn:escapeXml(returnUrl)}">
                                        <button type="submit" class="btn btn-success btn-sm">恢复账号</button>
                                    </form>
                                </c:otherwise>
                            </c:choose>
                            <c:choose>
                                <c:when test="${user.commentBanned}">
                                    <form action="${ctx}/admin/users" method="post" data-confirm="确定解除「${fn:escapeXml(user.nickname)}」的评论权限封禁吗？解除后 TA 可以立即发表评论。">
                                        <input type="hidden" name="_csrf" value="${fn:escapeXml(csrfToken)}">
                                        <input type="hidden" name="targetUserId" value="${user.id}">
                                        <input type="hidden" name="action" value="unbanComment">
                                        <input type="hidden" name="returnUrl" value="${fn:escapeXml(returnUrl)}">
                                        <button type="submit" class="btn btn-ghost btn-sm">解除评论封禁</button>
                                    </form>
                                </c:when>
                                <c:otherwise>
                                    <form action="${ctx}/admin/users" method="post" class="ban-comment-form" data-confirm="确定封禁「${fn:escapeXml(user.nickname)}」的评论权限吗？封禁期间 TA 仍可浏览、发帖和签到，但不能发表评论或回复。">
                                        <input type="hidden" name="_csrf" value="${fn:escapeXml(csrfToken)}">
                                        <input type="hidden" name="targetUserId" value="${user.id}">
                                        <input type="hidden" name="action" value="banComment">
                                        <input type="hidden" name="returnUrl" value="${fn:escapeXml(returnUrl)}">
                                        <label class="ban-days-field"><span>封禁评论</span><input type="number" name="days" min="1" max="365" value="7" required aria-label="封禁评论天数"><small>天</small></label>
                                        <button type="submit" class="btn btn-outline-warn btn-sm">执行</button>
                                    </form>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </article>
                </c:forEach>
            </div>
            <%@ include file="../common/pagination.jspf" %>
        </c:when>
        <c:otherwise>
            <div class="empty-state">
                <div class="empty-art">◈</div>
                <h3>没有找到符合条件的普通用户</h3>
                <p>试试更换状态筛选或清除搜索关键词。</p>
                <a class="btn btn-primary" href="${ctx}/admin/users">查看全部普通用户</a>
            </div>
        </c:otherwise>
    </c:choose>
</section>

<%@ include file="../common/footer.jspf" %>
