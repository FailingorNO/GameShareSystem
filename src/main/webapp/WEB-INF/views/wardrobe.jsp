<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="gh" uri="http://gameshare.local/functions" %>
<c:set var="pageTitle" value="我的装扮"/>
<c:set var="activeNav" value="mall"/>
<%@ include file="common/header.jspf" %>

<section class="page-hero page-hero-sm">
    <div class="shell">
        <nav class="breadcrumb" aria-label="面包屑"><a href="${ctx}/home">首页</a><span>/</span><a href="${ctx}/mall">积分商城</a><span>/</span><span>我的装扮</span></nav>
        <div class="page-hero-row">
            <div>
                <span class="section-kicker">MY WARDROBE</span>
                <h1>我的装扮</h1>
                <p>称号和勋章各可启用一个。挑一个代表此刻心情的装扮，戴在你的昵称旁。</p>
            </div>
            <div class="hero-actions">
                <a class="btn btn-ghost" href="${ctx}/mall/orders">兑换记录</a>
                <a class="btn btn-primary" href="${ctx}/mall">去商城挑选 <span>→</span></a>
            </div>
        </div>
    </div>
</section>

<section class="shell section-tight">
    <div class="wardrobe-preview">
        <div class="wardrobe-preview-label"><span>LIVE PREVIEW</span><small>他人看到的展示效果</small></div>
        <div class="wardrobe-preview-user">
            <c:choose>
                <c:when test="${not empty loginUser.avatarUrl}">
                    <img class="avatar avatar-xl" src="${ctx}${loginUser.avatarUrl}" alt="">
                </c:when>
                <c:otherwise>
                    <span class="avatar avatar-xl ${loginUser.avatarTone}" aria-hidden="true">${loginUser.initial}</span>
                </c:otherwise>
            </c:choose>
            <div class="wardrobe-preview-text">
                <div class="wardrobe-preview-name">
                    <strong><c:out value="${loginUser.nickname}"/></strong>
                    <c:if test="${loginUser.admin}"><span class="role-pill role-admin">管理员</span></c:if>
                    <c:choose>
                        <c:when test="${not empty loginUser.equippedTitle}">
                            <span class="deco-title deco-${loginUser.equippedTitleStyle}">${loginUser.equippedTitleIcon} <c:out value="${loginUser.equippedTitle}"/></span>
                        </c:when>
                        <c:otherwise><span class="preview-empty-chip">未佩戴称号</span></c:otherwise>
                    </c:choose>
                    <c:choose>
                        <c:when test="${not empty loginUser.equippedBadge}">
                            <span class="deco-badge deco-${loginUser.equippedBadgeStyle}">${loginUser.equippedBadgeIcon} <c:out value="${loginUser.equippedBadge}"/></span>
                        </c:when>
                        <c:otherwise><span class="preview-empty-chip">未佩戴勋章</span></c:otherwise>
                    </c:choose>
                </div>
                <span class="wardrobe-preview-bio"><c:out value="${empty loginUser.bio ? '这位玩家还没有填写个人简介。' : loginUser.bio}"/></span>
            </div>
        </div>
        <div class="wardrobe-preview-tip">佩戴效果会同步显示在帖子详情、评论、个人主页和导航菜单中。</div>
    </div>

    <c:choose>
        <c:when test="${not empty ownedDecorations}">
            <div class="wardrobe-section-head">
                <div><span class="section-kicker">YOUR COLLECTION</span><h2>已拥有的装扮 <span class="count-badge">${fn:length(ownedDecorations)}</span></h2></div>
                <span class="wardrobe-hint">点击“佩戴 / 启用”即可生效，同类型装扮会自动切换</span>
            </div>

            <c:set var="hasTitle" value="${false}"/>
            <c:forEach var="deco" items="${ownedDecorations}">
                <c:if test="${deco.product.title}"><c:set var="hasTitle" value="${true}"/></c:if>
            </c:forEach>
            <c:if test="${hasTitle}">
                <h3 class="wardrobe-group-title"><span>✦</span> 个性称号</h3>
                <div class="wardrobe-grid">
                    <c:forEach var="deco" items="${ownedDecorations}">
                        <c:if test="${deco.product.title}">
                            <article class="wardrobe-card ${deco.equipped ? 'equipped' : ''}">
                                <div class="wardrobe-art deco-bg-${deco.product.styleKey}">
                                    <span class="wardrobe-art-icon">${deco.product.icon}</span>
                                    <span class="wardrobe-art-type">TITLE · 称号</span>
                                    <c:if test="${deco.equipped}"><span class="wardrobe-equipped-pill">● 佩戴中</span></c:if>
                                </div>
                                <div class="wardrobe-card-body">
                                    <div class="wardrobe-card-head">
                                        <h4><c:out value="${deco.product.name}"/></h4>
                                        <span class="deco-title deco-${deco.product.styleKey} deco-sm">${deco.product.icon} <c:out value="${deco.product.name}"/></span>
                                    </div>
                                    <p class="wardrobe-card-desc"><c:out value="${deco.product.description}"/></p>
                                    <div class="wardrobe-card-meta">
                                        <span>获得于 ${gh:fmt(deco.acquiredAt, 'yyyy-MM-dd')}</span>
                                        <span>订单 <c:out value="${deco.orderNo}"/></span>
                                    </div>
                                    <div class="wardrobe-card-actions">
                                        <a class="text-link" href="${ctx}/mall?type=TITLE">同款更多 <span>→</span></a>
                                        <form action="${ctx}/wardrobe/equip" method="post">
                                            <input type="hidden" name="_csrf" value="${fn:escapeXml(csrfToken)}">
                                            <input type="hidden" name="decorationId" value="${deco.id}">
                                            <c:choose>
                                                <c:when test="${deco.equipped}">
                                                    <input type="hidden" name="action" value="unequip">
                                                    <button type="submit" class="btn btn-ghost btn-sm">卸下</button>
                                                </c:when>
                                                <c:otherwise>
                                                    <input type="hidden" name="action" value="equip">
                                                    <button type="submit" class="btn btn-primary btn-sm">佩戴称号 <span>→</span></button>
                                                </c:otherwise>
                                            </c:choose>
                                        </form>
                                    </div>
                                </div>
                            </article>
                        </c:if>
                    </c:forEach>
                </div>
            </c:if>

            <c:set var="hasBadge" value="${false}"/>
            <c:forEach var="deco" items="${ownedDecorations}">
                <c:if test="${!deco.product.title}"><c:set var="hasBadge" value="${true}"/></c:if>
            </c:forEach>
            <c:if test="${hasBadge}">
                <h3 class="wardrobe-group-title"><span>✧</span> 闪亮勋章</h3>
                <div class="wardrobe-grid">
                    <c:forEach var="deco" items="${ownedDecorations}">
                        <c:if test="${!deco.product.title}">
                            <article class="wardrobe-card ${deco.equipped ? 'equipped' : ''}">
                                <div class="wardrobe-art deco-bg-${deco.product.styleKey}">
                                    <span class="wardrobe-art-icon">${deco.product.icon}</span>
                                    <span class="wardrobe-art-type">BADGE · 勋章</span>
                                    <c:if test="${deco.equipped}"><span class="wardrobe-equipped-pill">● 佩戴中</span></c:if>
                                </div>
                                <div class="wardrobe-card-body">
                                    <div class="wardrobe-card-head">
                                        <h4><c:out value="${deco.product.name}"/></h4>
                                        <span class="deco-badge deco-${deco.product.styleKey} deco-sm">${deco.product.icon} <c:out value="${deco.product.name}"/></span>
                                    </div>
                                    <p class="wardrobe-card-desc"><c:out value="${deco.product.description}"/></p>
                                    <div class="wardrobe-card-meta">
                                        <span>获得于 ${gh:fmt(deco.acquiredAt, 'yyyy-MM-dd')}</span>
                                        <span>订单 <c:out value="${deco.orderNo}"/></span>
                                    </div>
                                    <div class="wardrobe-card-actions">
                                        <a class="text-link" href="${ctx}/mall?type=BADGE">同款更多 <span>→</span></a>
                                        <form action="${ctx}/wardrobe/equip" method="post">
                                            <input type="hidden" name="_csrf" value="${fn:escapeXml(csrfToken)}">
                                            <input type="hidden" name="decorationId" value="${deco.id}">
                                            <c:choose>
                                                <c:when test="${deco.equipped}">
                                                    <input type="hidden" name="action" value="unequip">
                                                    <button type="submit" class="btn btn-ghost btn-sm">卸下</button>
                                                </c:when>
                                                <c:otherwise>
                                                    <input type="hidden" name="action" value="equip">
                                                    <button type="submit" class="btn btn-primary btn-sm">启用勋章 <span>→</span></button>
                                                </c:otherwise>
                                            </c:choose>
                                        </form>
                                    </div>
                                </div>
                            </article>
                        </c:if>
                    </c:forEach>
                </div>
            </c:if>
        </c:when>
        <c:otherwise>
            <div class="empty-state">
                <div class="empty-art">✦</div>
                <h3>你的装扮衣橱还是空的</h3>
                <p>去积分商城逛逛，用积分为自己换第一枚徽章或称号吧。</p>
                <a class="btn btn-primary" href="${ctx}/mall">去积分商城挑选</a>
            </div>
        </c:otherwise>
    </c:choose>
</section>

<%@ include file="common/footer.jspf" %>
