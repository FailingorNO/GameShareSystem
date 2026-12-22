<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="gh" uri="http://gameshare.local/functions" %>
<c:set var="pageTitle" value="积分中心"/>
<c:set var="activeNav" value="mall"/>
<%@ include file="common/header.jspf" %>

<section class="page-hero page-hero-sm">
    <div class="shell">
        <nav class="breadcrumb" aria-label="面包屑"><a href="${ctx}/home">首页</a><span>/</span><span>积分中心</span></nav>
        <div class="page-hero-row">
            <div>
                <span class="section-kicker">POINTS &amp; REWARDS</span>
                <h1>积分中心</h1>
                <p>每一次签到、分享与互动都会被记录，每一笔积分变动都有迹可循。</p>
            </div>
            <div class="hero-actions">
                <a class="btn btn-ghost" href="${ctx}/mall/orders">兑换记录</a>
                <a class="btn btn-primary" href="${ctx}/mall">去积分商城 <span>→</span></a>
            </div>
        </div>
    </div>
</section>

<section class="shell section-tight">
    <div class="wallet-banner">
        <div class="wallet-main">
            <span class="wallet-label">我的可用积分</span>
            <div class="wallet-balance"><span class="wallet-star">✦</span><strong>${loginUser.points}</strong><small>积分</small></div>
            <p>完成每日签到、发布帖子与真诚互动，让积分慢慢积累。所有积分都可以在积分商城兑换称号和勋章。</p>
            <div class="wallet-links">
                <a href="${ctx}/mall">挑选装扮 <span>→</span></a>
                <a href="${ctx}/wardrobe">我的装扮 <span>→</span></a>
                <a href="${ctx}/mall/orders">兑换订单 <span>→</span></a>
            </div>
        </div>
        <div class="wallet-checkin">
            <div class="wallet-checkin-head">
                <span class="side-icon amber">✦</span>
                <div><strong>每日签到</strong><small>每天来看看，+10 积分</small></div>
            </div>
            <div class="wallet-checkin-count"><strong>${checkinCountThisMonth}</strong><span>本月已签到（天）</span></div>
            <c:choose>
                <c:when test="${checkedInToday}">
                    <div class="checkin-done checkin-done-light"><span>✓</span> 今天已签到，明天再来</div>
                </c:when>
                <c:otherwise>
                    <form action="${ctx}/points/checkin" method="post">
                        <input type="hidden" name="_csrf" value="${fn:escapeXml(csrfToken)}">
                        <button type="submit" class="btn btn-light btn-block">立即签到 +10</button>
                    </form>
                </c:otherwise>
            </c:choose>
        </div>
    </div>

    <div class="points-layout">
        <div class="ledger-panel">
            <div class="panel-head panel-head-row">
                <div>
                    <span class="section-kicker">POINTS LEDGER</span>
                    <h2>积分流水</h2>
                    <p>共 <strong>${pageResult.totalItems}</strong> 条记录，按时间从新到旧排列。</p>
                </div>
                <span class="panel-badge">只增不改 · 全程留痕</span>
            </div>
            <c:choose>
                <c:when test="${not empty pageResult.items}">
                    <div class="ledger-table">
                        <div class="ledger-head">
                            <span>来源与说明</span><span>时间</span><span>变动</span><span>余额</span>
                        </div>
                        <c:forEach var="ledger" items="${pageResult.items}">
                            <div class="ledger-row">
                                <div class="ledger-main">
                                    <span class="ledger-icon ${ledger.gain ? 'gain' : 'spend'}">${ledger.gain ? '＋' : '－'}</span>
                                    <div>
                                        <strong><c:out value="${ledger.sourceLabel}"/></strong>
                                        <p><c:out value="${ledger.description}"/></p>
                                    </div>
                                </div>
                                <div class="ledger-time">${gh:fmt(ledger.createdAt, 'yyyy-MM-dd HH:mm')}</div>
                                <div class="ledger-change ${ledger.gain ? 'gain' : 'spend'}">${ledger.gain ? '+' : ''}${ledger.changeAmount}</div>
                                <div class="ledger-balance">${ledger.balanceAfter}</div>
                            </div>
                        </c:forEach>
                    </div>
                    <%@ include file="common/pagination.jspf" %>
                </c:when>
                <c:otherwise>
                    <div class="empty-state empty-state-compact">
                        <div class="empty-art">✦</div>
                        <h3>还没有积分流水</h3>
                        <p>完成每日签到或发布第一篇帖子，就能在这里看到第一笔记录。</p>
                        <a class="btn btn-primary" href="${ctx}/post/new">去发布帖子</a>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>

        <aside class="rules-panel">
            <div class="side-card rules-card">
                <div class="side-card-head">
                    <span class="side-icon">✦</span>
                    <div><h3>积分获取规则</h3><p>积分只通过社区行为获得</p></div>
                </div>
                <div class="rules-list">
                    <c:forEach var="rule" items="${rules}">
                        <div class="rule-item ${rule.enabled ? '' : 'rule-disabled'}">
                            <div class="rule-top">
                                <strong>${rule.name}</strong>
                                <span class="rule-points">+${rule.points}</span>
                            </div>
                            <p>${rule.description}</p>
                            <small>
                                <c:choose>
                                    <c:when test="${empty rule.dailyLimit}">每人仅一次 / 不限次，按幂等键防重复</c:when>
                                    <c:otherwise>每日最多获得 ${rule.dailyLimit} 次奖励</c:otherwise>
                                </c:choose>
                                <c:if test="${!rule.enabled}"> · 当前已停用</c:if>
                            </small>
                        </div>
                    </c:forEach>
                </div>
                <div class="rules-note">
                    <span>ⓘ</span>
                    <p>取消点赞不会扣回已发放的积分；同一帖子再次点赞不会重复发放。兑换与违规扣分同样会逐笔记录。</p>
                </div>
            </div>
        </aside>
    </div>
</section>

<%@ include file="common/footer.jspf" %>
