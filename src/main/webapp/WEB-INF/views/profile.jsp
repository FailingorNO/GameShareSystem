<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="gh" uri="http://gameshare.local/functions" %>
<c:set var="pageTitle" value="${profile.nickname}的主页"/>
<c:set var="activeNav" value="community"/>
<%@ include file="common/header.jspf" %>
<c:url var="loginBackUrl" value="/login">
    <c:param name="next" value="${returnUrl}"/>
</c:url>

<section class="shell profile-shell">
    <c:if test="${!profile.active}">
        <div class="status-banner banner-rejected">
            <span class="status-banner-icon">!</span>
            <div><strong>该账号当前处于停用状态</strong><p>仅账号本人和管理员可以查看此主页。</p></div>
        </div>
    </c:if>

    <div class="profile-hero">
        <div class="profile-cover" aria-hidden="true">
            <span class="profile-cover-orb orb-one"></span>
            <span class="profile-cover-orb orb-two"></span>
            <span class="profile-cover-grid"></span>
            <span class="profile-cover-mark">GAMESHARE · PLAYER PROFILE</span>
        </div>
        <div class="profile-head">
            <div class="profile-avatar-wrap">
                <c:choose>
                    <c:when test="${not empty profile.avatarUrl}">
                        <img class="avatar avatar-2xl" src="${ctx}${profile.avatarUrl}" alt="${fn:escapeXml(profile.nickname)}">
                    </c:when>
                    <c:otherwise>
                        <span class="avatar avatar-2xl ${profile.avatarTone}" aria-hidden="true">${profile.initial}</span>
                    </c:otherwise>
                </c:choose>
                <c:if test="${profile.admin}"><span class="profile-role-mark" title="管理员">★</span></c:if>
            </div>
            <div class="profile-info">
                <div class="profile-name-row">
                    <h1><c:out value="${profile.nickname}"/></h1>
                    <c:if test="${profile.admin}"><span class="role-pill role-admin">管理员</span></c:if>
                    <c:if test="${isSelfProfile}"><span class="role-pill role-self">这是你</span></c:if>
                </div>
                <div class="profile-handle">@<c:out value="${profile.username}"/> <span>·</span> UID ${profile.id} <span>·</span> ${profile.levelLabel}</div>
                <div class="profile-decos">
                    <c:if test="${not empty profile.equippedTitle}">
                        <span class="deco-title deco-${profile.equippedTitleStyle}">${profile.equippedTitleIcon} <c:out value="${profile.equippedTitle}"/></span>
                    </c:if>
                    <c:if test="${not empty profile.equippedBadge}">
                        <span class="deco-badge deco-${profile.equippedBadgeStyle}">${profile.equippedBadgeIcon} <c:out value="${profile.equippedBadge}"/></span>
                    </c:if>
                    <c:if test="${empty profile.equippedTitle && empty profile.equippedBadge}">
                        <a class="profile-deco-empty" href="${ctx}/mall">还没有佩戴装扮 · 去积分商城看看 →</a>
                    </c:if>
                </div>
            </div>
            <div class="profile-actions">
                <c:choose>
                    <c:when test="${isSelfProfile}">
                        <a class="btn btn-ghost" href="${ctx}/user/settings">编辑资料</a>
                        <a class="btn btn-primary" href="${ctx}/my/posts">我的帖子 <span>→</span></a>
                    </c:when>
                    <c:when test="${empty loginUser}">
                        <a class="btn btn-primary" href="${loginBackUrl}">登录后关注</a>
                    </c:when>
                    <c:otherwise>
                        <form action="${ctx}/user/follow" method="post">
                            <input type="hidden" name="_csrf" value="${fn:escapeXml(csrfToken)}">
                            <input type="hidden" name="userId" value="${profile.id}">
                            <button type="submit" class="btn ${isFollowingProfile ? 'btn-ghost' : 'btn-primary'}">
                                ${isFollowingProfile ? '已关注 · 取消关注' : '＋ 关注 TA'}
                            </button>
                        </form>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
        <div class="profile-body">
            <p class="profile-bio"><c:out value="${empty profile.bio ? '这位玩家还没有填写个人简介。' : profile.bio}"/></p>
            <div class="profile-meta">
                <span>◈ 加入于 ${gh:fmt(profile.createdAt, 'yyyy年MM月')}</span>
                <span>◉ 最近登录 ${gh:fmt(profile.lastLoginAt, 'yyyy-MM-dd HH:mm')}</span>
                <c:if test="${profile.commentBanned}">
                    <span class="text-danger">⚑ 评论权限暂停至 ${gh:fmt(profile.commentBannedUntil, 'yyyy-MM-dd HH:mm')}</span>
                </c:if>
            </div>
            <div class="profile-stats">
                <div class="profile-stat">
                    <strong>${profile.points}</strong>
                    <span>社区积分</span>
                </div>
                <div class="profile-stat">
                    <strong>${profileFollowerCount}</strong>
                    <span>粉丝</span>
                </div>
                <div class="profile-stat">
                    <strong>${profileFollowingCount}</strong>
                    <span>关注</span>
                </div>
                <div class="profile-stat">
                    <strong>${profilePostsPage.totalItems}</strong>
                    <span>公开帖子</span>
                </div>
            </div>
        </div>
    </div>

    <div class="section-head profile-posts-head">
        <div>
            <span class="section-kicker">PLAYER'S STORIES</span>
            <h2>${isSelfProfile ? '我的公开帖子' : 'TA 的公开帖子'}</h2>
        </div>
        <c:choose>
            <c:when test="${isSelfProfile}">
                <a class="section-link" href="${ctx}/my/posts">管理全部帖子（含待审核） <span>→</span></a>
            </c:when>
            <c:otherwise>
                <a class="section-link" href="${ctx}/posts">去社区广场逛逛 <span>→</span></a>
            </c:otherwise>
        </c:choose>
    </div>

    <c:choose>
        <c:when test="${not empty profilePostsPage.items}">
            <div class="post-grid">
                <c:forEach var="post" items="${profilePostsPage.items}">
                    <c:set var="showStatus" value="${false}"/>
                    <%@ include file="common/post-card.jspf" %>
                </c:forEach>
            </div>
            <c:if test="${isSelfProfile}">
                <div class="section-more">
                    <a class="btn btn-ghost" href="${ctx}/my/posts">查看我的全部帖子 <span>→</span></a>
                </div>
            </c:if>
        </c:when>
        <c:otherwise>
            <div class="empty-state">
                <div class="empty-art">✦</div>
                <c:choose>
                    <c:when test="${isSelfProfile}">
                        <h3>你还没有公开的帖子</h3>
                        <p>写下第一篇攻略或游戏日常，审核通过后就会出现在这里。</p>
                        <a class="btn btn-primary" href="${ctx}/post/new">发布第一篇帖子</a>
                    </c:when>
                    <c:otherwise>
                        <h3>TA 还没有公开的帖子</h3>
                        <p>先关注一下，等 TA 分享新的游戏故事吧。</p>
                        <a class="btn btn-ghost" href="${ctx}/posts">返回社区广场</a>
                    </c:otherwise>
                </c:choose>
            </div>
        </c:otherwise>
    </c:choose>
</section>

<%@ include file="common/footer.jspf" %>
