<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="gh" uri="http://gameshare.local/functions" %>
<c:set var="pageTitle" value="${post.title}"/>
<c:set var="activeNav" value="community"/>
<%@ include file="common/header.jspf" %>
<c:url var="backLoginUrl" value="/login">
    <c:param name="next" value="${returnUrl}"/>
</c:url>

<section class="shell detail-shell">
    <nav class="breadcrumb detail-breadcrumb" aria-label="面包屑">
        <a href="${ctx}/home">首页</a><span>/</span>
        <a href="${ctx}/posts">社区广场</a><span>/</span>
        <a href="${ctx}/posts?category=${post.categoryId}">${post.category.name}</a>
    </nav>

    <c:choose>
        <c:when test="${post.pending}">
            <div class="status-banner banner-pending">
                <span class="status-banner-icon">⏳</span>
                <div>
                    <strong>这篇帖子正在等待管理员审核</strong>
                    <p>
                        <c:choose>
                            <c:when test="${loginUser.admin}">管理员预览：帖子尚未通过审核，普通用户暂时看不到它。你可以前往 <a href="${ctx}/admin/posts?status=PENDING">审核队列</a> 处理。</c:when>
                            <c:when test="${loginUser.id == post.userId}">目前仅你和管理员可见，审核通过后会自动展示在社区首页。审核结果会通过通知中心告诉你。</c:when>
                            <c:otherwise>帖子尚未公开展示。</c:otherwise>
                        </c:choose>
                    </p>
                </div>
            </div>
        </c:when>
        <c:when test="${post.rejected}">
            <div class="status-banner banner-rejected">
                <span class="status-banner-icon">!</span>
                <div>
                    <strong>这篇帖子未通过审核</strong>
                    <p>原因：<c:out value="${post.rejectReason}"/></p>
                    <c:if test="${loginUser.id == post.userId}">
                        <a class="text-link" href="${ctx}/post/edit?id=${post.id}">修改并重新提交审核 →</a>
                    </c:if>
                </div>
            </div>
        </c:when>
        <c:when test="${not empty loginUser && loginUser.admin && post.author.status != 'ACTIVE'}">
            <div class="status-banner banner-pending">
                <span class="status-banner-icon">i</span>
                <div><strong>管理员预览</strong><p>帖子作者当前账号状态为停用，该帖子仍正常展示。</p></div>
            </div>
        </c:when>
    </c:choose>

    <div class="detail-layout">
        <div class="detail-main">
            <article class="article-card">
                <div class="article-topline">
                    <a class="category-pill cat-bg-${post.category.color}" href="${ctx}/posts?category=${post.categoryId}">
                        ${post.category.icon} ${post.category.name}
                    </a>
                    <span class="article-date">${gh:fmt(post.createdAt, 'yyyy年MM月dd日 HH:mm')}</span>
                </div>
                <h1 class="article-title"><c:out value="${post.title}"/></h1>

                <div class="article-byline">
                    <a class="byline-author" href="${ctx}/user?id=${post.userId}">
                        <c:choose>
                            <c:when test="${not empty post.author.avatarUrl}">
                                <img class="avatar avatar-md" src="${ctx}${post.author.avatarUrl}" alt="">
                            </c:when>
                            <c:otherwise>
                                <span class="avatar avatar-md ${post.author.avatarTone}" aria-hidden="true">${post.author.initial}</span>
                            </c:otherwise>
                        </c:choose>
                        <span class="byline-author-text">
                            <span class="byline-name">
                                <c:out value="${post.author.nickname}"/>
                                <c:if test="${post.author.admin}"><span class="role-pill role-admin">管理员</span></c:if>
                            </span>
                            <span class="byline-sub">@<c:out value="${post.author.username}"/> · ${post.author.levelLabel}</span>
                        </span>
                    </a>
                    <c:if test="${not empty post.author.equippedTitle}">
                        <span class="deco-title deco-${post.author.equippedTitleStyle}">
                            ${post.author.equippedTitleIcon} <c:out value="${post.author.equippedTitle}"/>
                        </span>
                    </c:if>
                    <c:if test="${not empty post.author.equippedBadge}">
                        <span class="deco-badge deco-${post.author.equippedBadgeStyle}" title="${fn:escapeXml(post.author.equippedBadge)}">
                            ${post.author.equippedBadgeIcon} <c:out value="${post.author.equippedBadge}"/>
                        </span>
                    </c:if>
                    <div class="byline-meta">
                        <span>◉ ${post.viewCount} 次浏览</span>
                        <span>♥ ${post.likeCount} 个赞</span>
                    </div>
                </div>

                <c:if test="${not empty post.images}">
                    <c:set var="galleryClass" value="gallery-multi"/>
                    <c:if test="${fn:length(post.images) == 1}"><c:set var="galleryClass" value="gallery-single"/></c:if>
                    <c:if test="${fn:length(post.images) == 2}"><c:set var="galleryClass" value="gallery-double"/></c:if>
                    <div class="article-gallery ${galleryClass}">
                        <c:forEach var="img" items="${post.images}" varStatus="s">
                            <a class="gallery-item" href="${ctx}${img.imageUrl}" target="_blank" rel="noopener" title="点击查看原图">
                                <img src="${ctx}${img.imageUrl}" alt="帖子配图 ${s.index + 1}" loading="${s.first ? 'eager' : 'lazy'}">
                                <span class="gallery-zoom" aria-hidden="true">↗</span>
                            </a>
                        </c:forEach>
                    </div>
                </c:if>

                <div class="article-content"><c:out value="${post.content}"/></div>

                <c:if test="${not empty post.tags}">
                    <div class="article-tags">
                        <c:forEach var="tag" items="${post.tags}">
                            <a class="tag tag-link" href="${ctx}/posts?q=${fn:escapeXml(tag)}">#<c:out value="${tag}"/></a>
                        </c:forEach>
                    </div>
                </c:if>

                <div class="article-actions-bar">
                    <c:choose>
                        <c:when test="${empty loginUser}">
                            <a class="action-btn ${post.liked ? 'active' : ''}" href="${backLoginUrl}">
                                <span class="action-icon">♥</span><span>${post.likeCount}</span> 点赞
                            </a>
                            <a class="action-btn ${post.favorited ? 'active' : ''}" href="${backLoginUrl}">
                                <span class="action-icon">☆</span><span>${post.favoriteCount}</span> 收藏
                            </a>
                        </c:when>
                        <c:when test="${post.approved}">
                            <c:choose>
                                <c:when test="${loginUser.id == post.userId}">
                                    <span class="action-btn disabled" title="不能给自己的帖子点赞">
                                        <span class="action-icon">♥</span><span>${post.likeCount}</span> 点赞
                                    </span>
                                </c:when>
                                <c:otherwise>
                                    <form action="${ctx}/post/like" method="post" class="inline-form">
                                        <input type="hidden" name="_csrf" value="${fn:escapeXml(csrfToken)}">
                                        <input type="hidden" name="postId" value="${post.id}">
                                        <input type="hidden" name="returnUrl" value="${fn:escapeXml(returnUrl)}">
                                        <button type="submit" class="action-btn ${post.liked ? 'active' : ''}">
                                            <span class="action-icon">♥</span><span>${post.likeCount}</span> ${post.liked ? '已点赞' : '点赞'}
                                        </button>
                                    </form>
                                </c:otherwise>
                            </c:choose>
                            <form action="${ctx}/post/favorite" method="post" class="inline-form">
                                <input type="hidden" name="_csrf" value="${fn:escapeXml(csrfToken)}">
                                <input type="hidden" name="postId" value="${post.id}">
                                <input type="hidden" name="returnUrl" value="${fn:escapeXml(returnUrl)}">
                                <button type="submit" class="action-btn ${post.favorited ? 'active' : ''}">
                                    <span class="action-icon">${post.favorited ? '★' : '☆'}</span>
                                    <span>${post.favoriteCount}</span> ${post.favorited ? '已收藏' : '收藏'}
                                </button>
                            </form>
                        </c:when>
                        <c:otherwise>
                            <span class="action-btn disabled"><span class="action-icon">♥</span> ${post.likeCount} 点赞</span>
                            <span class="action-btn disabled"><span class="action-icon">☆</span> ${post.favoriteCount} 收藏</span>
                        </c:otherwise>
                    </c:choose>

                    <div class="article-actions-spacer"></div>

                    <c:if test="${not empty loginUser && loginUser.id == post.userId}">
                        <a class="action-btn action-edit" href="${ctx}/post/edit?id=${post.id}">
                            <span class="action-icon">✎</span> 编辑
                        </a>
                        <form action="${ctx}/post/delete" method="post" class="inline-form" data-confirm="确定要删除这篇帖子吗？删除后将无法恢复。">
                            <input type="hidden" name="_csrf" value="${fn:escapeXml(csrfToken)}">
                            <input type="hidden" name="postId" value="${post.id}">
                            <input type="hidden" name="returnUrl" value="${fn:escapeXml(returnUrl)}">
                            <button type="submit" class="action-btn action-danger">
                                <span class="action-icon">⌫</span> 删除
                            </button>
                        </form>
                    </c:if>
                </div>
                <div class="article-notice">
                    <span>✦</span>
                    <c:choose>
                        <c:when test="${post.pending}">编辑帖子后需要重新通过审核才会再次公开展示。</c:when>
                        <c:when test="${post.rejected}">修改内容并重新提交后，管理员会再次审核。</c:when>
                        <c:otherwise>首次点赞将为你加 1 积分、为作者加 2 积分；取消后再次点赞不重复发分。</c:otherwise>
                    </c:choose>
                </div>
            </article>

            <section class="comments-section" id="comments">
                <div class="comments-head">
                    <div>
                        <span class="section-kicker">DISCUSSION</span>
                        <h2>评论区 <span class="count-badge">${post.commentCount}</span></h2>
                    </div>
                    <p>友善表达观点，让每一次讨论都有温度。</p>
                </div>

                <c:choose>
                    <c:when test="${post.approved}">
                        <c:choose>
                            <c:when test="${empty pageResult.items}">
                                <div class="comment-empty">
                                    <span>✎</span>
                                    <div><strong>还没有人发言</strong><p>来说说你的看法，成为第一个参与讨论的玩家。</p></div>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <div class="comment-list">
                                    <c:forEach var="thread" items="${pageResult.items}">
                                        <div class="comment-thread">
                                            <c:set var="comment" value="${thread.root}"/>
                                            <c:set var="isReply" value="${false}"/>
                                            <%@ include file="common/comment-item.jspf" %>
                                            <c:if test="${not empty thread.replies}">
                                                <div class="reply-list">
                                                    <c:forEach var="reply" items="${thread.replies}">
                                                        <c:set var="comment" value="${reply}"/>
                                                        <c:set var="isReply" value="${true}"/>
                                                        <%@ include file="common/comment-item.jspf" %>
                                                    </c:forEach>
                                                </div>
                                            </c:if>
                                        </div>
                                    </c:forEach>
                                </div>
                                <%@ include file="common/pagination.jspf" %>
                            </c:otherwise>
                        </c:choose>

                        <div class="comment-compose" id="comment-compose">
                            <div class="compose-head">
                                <div>
                                    <span class="section-kicker">JOIN THE TALK</span>
                                    <h3>参与讨论</h3>
                                </div>
                                <span class="compose-count">评论无需审核，被举报后将由管理员复核</span>
                            </div>
                            <c:choose>
                                <c:when test="${empty loginUser}">
                                    <div class="compose-guest">
                                        <p>登录后即可发表评论、点赞和回复，和社区玩家一起交流。</p>
                                        <div>
                                            <a class="btn btn-primary" href="${backLoginUrl}">登录后参与讨论</a>
                                            <a class="btn btn-ghost" href="${ctx}/register">还没有账号？注册</a>
                                        </div>
                                    </div>
                                </c:when>
                                <c:when test="${loginUser.commentBanned}">
                                    <div class="compose-banned">
                                        <span class="banned-icon">⚑</span>
                                        <div>
                                            <strong>你的评论权限暂时被暂停</strong>
                                            <p>截止时间：${gh:fmt(loginUser.commentBannedUntil, 'yyyy-MM-dd HH:mm')}。在此期间你仍然可以浏览、点赞、收藏和签到，但不能发表评论或回复。</p>
                                        </div>
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <form action="${ctx}/comment/add" method="post" id="commentForm" class="comment-form">
                                        <input type="hidden" name="_csrf" value="${fn:escapeXml(csrfToken)}">
                                        <input type="hidden" name="postId" value="${post.id}">
                                        <input type="hidden" name="parentId" id="replyParentId" value="">
                                        <input type="hidden" name="commentPage" value="${pageResult.page}">
                                        <div class="reply-target" id="replyTarget" hidden>
                                            <span>正在回复 <strong id="replyTargetName"></strong></span>
                                            <button type="button" class="link-btn" id="cancelReply">取消回复</button>
                                        </div>
                                        <div class="compose-self">
                                            <c:choose>
                                                <c:when test="${not empty loginUser.avatarUrl}">
                                                    <img class="avatar avatar-sm" src="${ctx}${loginUser.avatarUrl}" alt="">
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="avatar avatar-sm ${loginUser.avatarTone}" aria-hidden="true">${loginUser.initial}</span>
                                                </c:otherwise>
                                            </c:choose>
                                            <textarea id="commentContent" name="content" rows="4" maxlength="500" required placeholder="分享你的看法，或者回复某位玩家…"></textarea>
                                        </div>
                                        <div class="comment-form-foot">
                                            <span class="form-hint"><kbd>Ctrl</kbd> + <kbd>Enter</kbd> 快速发布 · 最多 500 字</span>
                                            <button class="btn btn-primary" type="submit">发表评论 <span>→</span></button>
                                        </div>
                                    </form>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="comment-empty">
                            <span>⏳</span>
                            <div><strong>评论区暂未开放</strong><p>帖子通过审核并公开展示后，大家就可以在这里发表评论了。</p></div>
                        </div>
                    </c:otherwise>
                </c:choose>
            </section>
        </div>

        <aside class="detail-sidebar">
            <div class="side-card author-card">
                <div class="author-card-label">关于作者</div>
                <div class="author-main">
                    <a href="${ctx}/user?id=${post.userId}">
                        <c:choose>
                            <c:when test="${not empty post.author.avatarUrl}">
                                <img class="avatar avatar-xl" src="${ctx}${post.author.avatarUrl}" alt="">
                            </c:when>
                            <c:otherwise>
                                <span class="avatar avatar-xl ${post.author.avatarTone}" aria-hidden="true">${post.author.initial}</span>
                            </c:otherwise>
                        </c:choose>
                    </a>
                    <div class="author-main-text">
                        <a class="author-name" href="${ctx}/user?id=${post.userId}"><c:out value="${post.author.nickname}"/></a>
                        <span class="author-handle">@<c:out value="${post.author.username}"/></span>
                        <div class="author-decos">
                            <c:if test="${not empty post.author.equippedTitle}">
                                <span class="deco-title deco-${post.author.equippedTitleStyle} deco-sm">${post.author.equippedTitleIcon} <c:out value="${post.author.equippedTitle}"/></span>
                            </c:if>
                            <c:if test="${not empty post.author.equippedBadge}">
                                <span class="deco-badge deco-${post.author.equippedBadgeStyle} deco-sm">${post.author.equippedBadgeIcon} <c:out value="${post.author.equippedBadge}"/></span>
                            </c:if>
                            <c:if test="${empty post.author.equippedTitle && empty post.author.equippedBadge}">
                                <span class="muted-label">还没有佩戴装扮</span>
                            </c:if>
                        </div>
                    </div>
                </div>
                <p class="author-bio"><c:out value="${empty post.author.bio ? '这位玩家还没有填写个人简介。' : post.author.bio}"/></p>
                <div class="author-stats">
                    <div><strong>${post.author.points}</strong><span>积分</span></div>
                    <div><strong>${post.author.levelLabel}</strong><span>社区等级</span></div>
                    <div><strong>${gh:fmt(post.author.createdAt, 'yyyy.MM')}</strong><span>加入时间</span></div>
                </div>
                <c:if test="${not empty loginUser && loginUser.id != post.userId}">
                    <form action="${ctx}/user/follow" method="post">
                        <input type="hidden" name="_csrf" value="${fn:escapeXml(csrfToken)}">
                        <input type="hidden" name="userId" value="${post.userId}">
                        <button type="submit" class="btn btn-block ${isFollowingAuthor ? 'btn-ghost' : 'btn-primary'}">
                            ${isFollowingAuthor ? '已关注 · 点击取消' : '＋ 关注作者'}
                        </button>
                    </form>
                </c:if>
                <c:if test="${empty loginUser}">
                    <a class="btn btn-primary btn-block" href="${backLoginUrl}">登录后关注作者</a>
                </c:if>
                <a class="btn btn-ghost btn-block" href="${ctx}/user?id=${post.userId}">查看主页 <span>→</span></a>
            </div>

            <div class="side-card">
                <div class="side-card-head">
                    <span class="side-icon mint">✦</span>
                    <div><h3>互动小贴士</h3><p>每一次互动都有回响</p></div>
                </div>
                <ul class="side-tips">
                    <li><span>♥</span><div>给帖子点赞：你 <strong>+1</strong> 积分，作者 <strong>+2</strong> 积分</div></li>
                    <li><span>↩</span><div>评论支持楼中楼，收到回复会提醒对方</div></li>
                    <li><span>⚑</span><div>发现不当评论可以举报，由管理员人工复核</div></li>
                </ul>
            </div>

            <a class="side-promo" href="${ctx}/mall">
                <span class="side-promo-icon">✦</span>
                <span><strong>给名字加点个性</strong><small>称号与勋章，积分即可兑换 →</small></span>
            </a>
        </aside>
    </div>
</section>

<%@ include file="common/footer.jspf" %>
