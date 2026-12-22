<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="gh" uri="http://gameshare.local/functions" %>
<c:set var="pageTitle" value="首页"/>
<c:set var="activeNav" value="home"/>
<%@ include file="common/header.jspf" %>

<section class="hero">
    <div class="hero-orbit orbit-a" aria-hidden="true"></div>
    <div class="hero-orbit orbit-b" aria-hidden="true"></div>
    <div class="shell hero-grid">
        <div class="hero-copy">
            <div class="eyebrow"><span class="eyebrow-dot"></span> 星游社 · 游戏社区交流系统</div>
            <h1>找到同频的队友，<br><span class="text-gradient">分享每一场热爱。</span></h1>
            <p class="hero-lead">从一篇走心的攻略，到一次尽兴的开黑；分享你的游戏瞬间，遇见真正懂你的玩家。</p>

            <form class="hero-search" action="${ctx}/posts" method="get" role="search">
                <span class="search-icon" aria-hidden="true">⌕</span>
                <input type="search" name="q" maxlength="60" placeholder="搜索攻略、游戏、标签…" aria-label="搜索帖子">
                <button type="submit" class="btn btn-primary">探索社区 <span>→</span></button>
            </form>
            <div class="hero-quick">
                <span class="hero-quick-label">大家在聊</span>
                <a href="${ctx}/posts?q=星海边境"># 星海边境</a>
                <a href="${ctx}/posts?q=独立游戏"># 独立游戏</a>
                <a href="${ctx}/posts?q=桌面改造"># 桌面改造</a>
                <a href="${ctx}/posts?q=开黑"># 周末开黑</a>
            </div>

            <div class="hero-stats">
                <div class="hero-stat">
                    <strong>${siteStats.approvedPostCount}</strong>
                    <span>篇公开帖子</span>
                </div>
                <div class="hero-stat">
                    <strong>${siteStats.activeUserCount}</strong>
                    <span>位社区玩家</span>
                </div>
                <div class="hero-stat">
                    <strong>${siteStats.commentCount}</strong>
                    <span>条真诚讨论</span>
                </div>
            </div>
        </div>

        <div class="hero-stage">
            <div class="hero-stage-glow" aria-hidden="true"></div>
            <c:choose>
                <c:when test="${not empty featuredPosts}">
                    <c:set var="heroPost" value="${featuredPosts[0]}"/>
                    <div class="hero-main-card">
                        <a class="stage-cover ${empty heroPost.coverUrl ? 'cover-fallback'.concat(' cat-').concat(heroPost.category.color) : ''}" href="${ctx}/post?id=${heroPost.id}">
                            <c:choose>
                                <c:when test="${not empty heroPost.coverUrl}">
                                    <img src="${ctx}${heroPost.coverUrl}" alt="${fn:escapeXml(heroPost.title)}">
                                </c:when>
                                <c:otherwise>
                                    <span class="cover-orb">${heroPost.category.icon}</span>
                                    <span class="cover-word">${heroPost.category.name}</span>
                                </c:otherwise>
                            </c:choose>
                            <span class="stage-badge">✦ 本周精选</span>
                        </a>
                        <div class="stage-info">
                            <span class="stage-cat">${heroPost.category.icon} ${heroPost.category.name}</span>
                            <h3><a href="${ctx}/post?id=${heroPost.id}"><c:out value="${heroPost.title}"/></a></h3>
                            <div class="stage-meta">
                                <c:choose>
                                    <c:when test="${not empty heroPost.author.avatarUrl}">
                                        <img class="avatar avatar-xs" src="${ctx}${heroPost.author.avatarUrl}" alt="">
                                    </c:when>
                                    <c:otherwise>
                                        <span class="avatar avatar-xs ${heroPost.author.avatarTone}" aria-hidden="true">${heroPost.author.initial}</span>
                                    </c:otherwise>
                                </c:choose>
                                <span><c:out value="${heroPost.author.nickname}"/></span>
                                <span class="meta-dot">·</span>
                                <span>♥ ${heroPost.likeCount}</span>
                                <span class="meta-dot">·</span>
                                <span>✎ ${heroPost.commentCount}</span>
                            </div>
                        </div>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="hero-main-card hero-main-empty">
                        <div class="stage-fallback-art">
                            <span>✦</span>
                            <strong>星游社</strong>
                            <small>等待第一篇故事</small>
                        </div>
                        <div class="stage-info">
                            <span class="stage-cat">GAMESHARE</span>
                            <h3>成为第一个分享热爱的玩家</h3>
                        </div>
                    </div>
                </c:otherwise>
            </c:choose>

            <div class="float-card float-top">
                <span class="float-icon heart">♥</span>
                <div><strong>+2 积分</strong><small>帖子被点赞</small></div>
            </div>
            <c:if test="${not empty latestPosts}">
                <c:set var="bubbleAuthor" value="${latestPosts[0].author}"/>
                <div class="float-card float-bottom">
                    <c:choose>
                        <c:when test="${not empty bubbleAuthor.avatarUrl}">
                            <img class="avatar avatar-sm" src="${ctx}${bubbleAuthor.avatarUrl}" alt="">
                        </c:when>
                        <c:otherwise>
                            <span class="avatar avatar-sm ${bubbleAuthor.avatarTone}" aria-hidden="true">${bubbleAuthor.initial}</span>
                        </c:otherwise>
                    </c:choose>
                    <div><strong><c:out value="${bubbleAuthor.nickname}"/></strong><small>刚刚加入了讨论</small></div>
                </div>
            </c:if>
            <div class="float-chip">✦ 每日签到 +10 积分</div>
        </div>
    </div>
</section>

<section class="shell home-section category-section">
    <div class="section-head">
        <div>
            <span class="section-kicker">EXPLORE BY MOOD</span>
            <h2>今天想聊点什么？</h2>
        </div>
        <a class="section-link" href="${ctx}/posts">查看全部帖子 <span>→</span></a>
    </div>
    <div class="category-rail">
        <c:forEach var="cat" items="${categories}">
            <a class="category-tile cat-border-${cat.color}" href="${ctx}/posts?category=${cat.id}">
                <span class="category-icon cat-bg-${cat.color}" aria-hidden="true">${cat.icon}</span>
                <span class="category-copy">
                    <strong>${cat.name}</strong>
                    <small><c:out value="${cat.description}"/></small>
                </span>
                <span class="category-count">${cat.postCount} 篇</span>
            </a>
        </c:forEach>
    </div>
</section>

<c:if test="${not empty featuredPosts}">
    <section class="shell home-section">
        <div class="section-head">
            <div>
                <span class="section-kicker">EDITOR'S PICKS</span>
                <h2>编辑精选 · 值得一读</h2>
            </div>
            <p class="section-desc">由社区热度与互动质量共同选出的本周好帖。</p>
        </div>
        <div class="post-grid featured-grid">
            <c:forEach var="post" items="${featuredPosts}">
                <c:set var="showStatus" value="${false}"/>
                <%@ include file="common/post-card.jspf" %>
            </c:forEach>
        </div>
    </section>
</c:if>

<section class="shell home-section">
    <div class="home-lower">
        <div class="home-main-col">
            <div class="section-head">
                <div>
                    <span class="section-kicker">FRESH FROM THE COMMUNITY</span>
                    <h2>最新讨论</h2>
                </div>
                <a class="section-link" href="${ctx}/posts">全部帖子 <span>→</span></a>
            </div>
            <c:choose>
                <c:when test="${not empty latestPosts}">
                    <div class="post-grid post-grid-2">
                        <c:forEach var="post" items="${latestPosts}">
                            <c:set var="showStatus" value="${false}"/>
                            <%@ include file="common/post-card.jspf" %>
                        </c:forEach>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="empty-state">
                        <div class="empty-art">✦</div>
                        <h3>这里还很安静</h3>
                        <p>成为第一个分享游戏故事的玩家吧。</p>
                        <a class="btn btn-primary" href="${ctx}/post/new">发布第一篇帖子</a>
                    </div>
                </c:otherwise>
            </c:choose>
            <div class="section-more">
                <a class="btn btn-ghost" href="${ctx}/posts">进入社区广场 <span>→</span></a>
            </div>
        </div>

        <aside class="home-sidebar">
            <div class="side-card checkin-card">
                <div class="side-card-head">
                    <span class="side-icon">✦</span>
                    <div><h3>每日签到</h3><p>每天来看看，积分慢慢攒</p></div>
                </div>
                <div class="checkin-body">
                    <div class="checkin-reward"><strong>+10</strong><small>积分 / 天</small></div>
                    <c:choose>
                        <c:when test="${empty loginUser}">
                            <a class="btn btn-primary btn-block" href="${ctx}/login">登录后签到</a>
                        </c:when>
                        <c:when test="${checkedInToday}">
                            <div class="checkin-done"><span>✓</span> 今日已签到</div>
                        </c:when>
                        <c:otherwise>
                            <form action="${ctx}/points/checkin" method="post">
                                <input type="hidden" name="_csrf" value="${fn:escapeXml(csrfToken)}">
                                <button type="submit" class="btn btn-primary btn-block">立即签到 +10</button>
                            </form>
                        </c:otherwise>
                    </c:choose>
                </div>
                <p class="side-note">签到积分会自动记入积分流水。</p>
            </div>

            <div class="side-card">
                <div class="side-card-head">
                    <span class="side-icon amber">♛</span>
                    <div><h3>星游榜</h3><p>当前积分领先的活跃玩家</p></div>
                </div>
                <div class="rank-list">
                    <c:forEach var="player" items="${topPlayers}" varStatus="s">
                        <a class="rank-row" href="${ctx}/user?id=${player.id}">
                            <span class="rank-no rank-${s.index + 1}">${s.index + 1}</span>
                            <c:choose>
                                <c:when test="${not empty player.avatarUrl}">
                                    <img class="avatar avatar-sm" src="${ctx}${player.avatarUrl}" alt="">
                                </c:when>
                                <c:otherwise>
                                    <span class="avatar avatar-sm ${player.avatarTone}" aria-hidden="true">${player.initial}</span>
                                </c:otherwise>
                            </c:choose>
                            <span class="rank-main">
                                <span class="rank-name">
                                    <c:out value="${player.nickname}"/>
                                    <c:if test="${not empty player.equippedTitle}">
                                        <span class="deco-title deco-${player.equippedTitleStyle} deco-xs">${player.equippedTitleIcon} <c:out value="${player.equippedTitle}"/></span>
                                    </c:if>
                                </span>
                                <span class="rank-sub">@<c:out value="${player.username}"/></span>
                            </span>
                            <span class="rank-points">${player.points}<small>分</small></span>
                        </a>
                    </c:forEach>
                </div>
            </div>

            <div class="side-card rules-mini">
                <div class="side-card-head">
                    <span class="side-icon mint">＋</span>
                    <div><h3>积分怎么赚？</h3><p>每一次互动都有回响</p></div>
                </div>
                <ul class="rules-mini-list">
                    <c:forEach var="rule" items="${pointsRules}" varStatus="s">
                        <c:if test="${s.index < 4}">
                            <li><span>${rule.name}</span><strong>+${rule.points}</strong></li>
                        </c:if>
                    </c:forEach>
                </ul>
                <a class="side-link" href="${ctx}/points">查看完整积分规则 <span>→</span></a>
            </div>
        </aside>
    </div>
</section>

<section class="shell home-section">
    <div class="cta-banner">
        <div>
            <span class="section-kicker">SHARE YOUR PLAY</span>
            <h2>你的游戏故事，值得被看见。</h2>
            <p>写下攻略、晒出高光，或只是记录今天的一局。社区里总有人懂你的快乐。</p>
        </div>
        <a class="btn btn-light btn-lg" href="${ctx}/post/new">开始创作 <span>→</span></a>
    </div>
</section>

<%@ include file="common/footer.jspf" %>
