<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="gh" uri="http://gameshare.local/functions" %>
<c:set var="pageTitle" value="积分商城"/>
<c:set var="activeNav" value="mall"/>
<%@ include file="common/header.jspf" %>

<section class="page-hero page-hero-sm">
    <div class="shell">
        <nav class="breadcrumb" aria-label="面包屑"><a href="${ctx}/home">首页</a><span>/</span><span>积分商城</span></nav>
        <div class="page-hero-row">
            <div>
                <span class="section-kicker">POINTS STORE</span>
                <h1>积分商城</h1>
                <p>用社区里攒下的积分，兑换一枚专属称号或勋章，让每一次发言都带着你的个性。</p>
            </div>
            <div class="hero-actions">
                <a class="btn btn-ghost" href="${ctx}/mall/orders">兑换记录</a>
                <a class="btn btn-primary" href="${ctx}/wardrobe">我的装扮 <span>→</span></a>
            </div>
        </div>
    </div>
</section>

<section class="shell section-tight">
    <div class="mall-banner">
        <div class="mall-balance">
            <span class="mall-balance-icon">✦</span>
            <div>
                <small>我的可用积分</small>
                <strong>${loginUser.points}<span>积分</span></strong>
            </div>
        </div>
        <div class="mall-banner-copy">
            <p><strong>虚拟装扮，即兑即用。</strong>称号和勋章各可启用一个，兑换后可随时在“我的装扮”中切换佩戴。</p>
            <span>兑换后立即发放、不可退换；每笔订单与积分扣减都会完整保留记录。</span>
        </div>
        <div class="mall-banner-actions">
            <a class="btn btn-light btn-sm" href="${ctx}/points">赚积分 <span>→</span></a>
            <span class="mall-owned-count">已拥有 <strong>${ownedCount}</strong> 件</span>
        </div>
    </div>

    <div class="mall-toolbar">
        <div class="filter-chips">
            <a class="filter-chip ${typeFilter == 'ALL' ? 'active' : ''}" href="${ctx}/mall">全部装扮</a>
            <a class="filter-chip ${typeFilter == 'TITLE' ? 'active' : ''}" href="${ctx}/mall?type=TITLE">✦ 个性称号</a>
            <a class="filter-chip ${typeFilter == 'BADGE' ? 'active' : ''}" href="${ctx}/mall?type=BADGE">✧ 闪亮勋章</a>
        </div>
        <span class="mall-toolbar-note">共 ${fn:length(products)} 件在售装扮</span>
    </div>

    <c:choose>
        <c:when test="${not empty products}">
            <div class="product-grid">
                <c:forEach var="product" items="${products}">
                    <article class="product-card ${product.owned ? 'owned' : ''} ${product.equipped ? 'equipped' : ''}">
                        <div class="product-art deco-bg-${product.styleKey}">
                            <span class="product-orbit" aria-hidden="true"></span>
                            <span class="product-icon" aria-hidden="true">${product.icon}</span>
                            <span class="product-type">${product.typeLabel}</span>
                            <c:choose>
                                <c:when test="${product.equipped}"><span class="product-state equipped">● 佩戴中</span></c:when>
                                <c:when test="${product.owned}"><span class="product-state owned">✓ 已拥有</span></c:when>
                                <c:otherwise><span class="product-state">NO.${product.id}</span></c:otherwise>
                            </c:choose>
                        </div>
                        <div class="product-body">
                            <div class="product-title-row">
                                <h3><c:out value="${product.name}"/></h3>
                                <span class="product-price">✦ ${product.price}</span>
                            </div>
                            <p class="product-desc"><c:out value="${product.description}"/></p>
                            <div class="product-preview">
                                <span class="preview-label">佩戴效果</span>
                                <c:choose>
                                    <c:when test="${product.title}">
                                        <span class="deco-title deco-${product.styleKey}">${product.icon} <c:out value="${product.name}"/></span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="deco-badge deco-${product.styleKey}">${product.icon} <c:out value="${product.name}"/></span>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                            <div class="product-foot">
                                <span class="product-stock">
                                    <c:choose>
                                        <c:when test="${product.stock > 0}">剩余库存 <strong>${product.stock}</strong></c:when>
                                        <c:otherwise><span class="text-danger">已兑完</span></c:otherwise>
                                    </c:choose>
                                </span>
                                <c:choose>
                                    <c:when test="${product.owned}">
                                        <a class="btn btn-ghost btn-sm" href="${ctx}/wardrobe">${product.equipped ? '已启用 · 去管理' : '去佩戴'} <span>→</span></a>
                                    </c:when>
                                    <c:when test="${product.stock <= 0}">
                                        <button class="btn btn-disabled btn-sm" type="button" disabled>已兑完</button>
                                    </c:when>
                                    <c:when test="${loginUser.points < product.price}">
                                        <span class="btn btn-disabled btn-sm" title="还差 ${product.price - loginUser.points} 积分">积分不足 · 差 ${product.price - loginUser.points}</span>
                                    </c:when>
                                    <c:otherwise>
                                        <form action="${ctx}/mall/redeem" method="post" data-confirm="确定使用 ${product.price} 积分兑换「${fn:escapeXml(product.name)}」吗？兑换后立即发放，不支持退换。">
                                            <input type="hidden" name="_csrf" value="${fn:escapeXml(csrfToken)}">
                                            <input type="hidden" name="productId" value="${product.id}">
                                            <button type="submit" class="btn btn-primary btn-sm">立即兑换 <span>→</span></button>
                                        </form>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </div>
                    </article>
                </c:forEach>
            </div>
            <div class="mall-footnote">
                <span>ⓘ</span>
                <p>积分不足？<a href="${ctx}/points">每日签到</a>、<a href="${ctx}/post/new">发布帖子</a>、给喜欢的帖子<a href="${ctx}/posts">点赞</a>都可以获得积分。违规评论被举报成立后会被扣除积分。</p>
            </div>
        </c:when>
        <c:otherwise>
            <div class="empty-state">
                <div class="empty-art">✦</div>
                <h3>这个分类暂时没有在售装扮</h3>
                <p>去看看其他类型的称号和勋章吧。</p>
                <a class="btn btn-primary" href="${ctx}/mall">查看全部装扮</a>
            </div>
        </c:otherwise>
    </c:choose>
</section>

<%@ include file="common/footer.jspf" %>
