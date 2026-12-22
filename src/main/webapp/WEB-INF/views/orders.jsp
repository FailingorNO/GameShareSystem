<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="gh" uri="http://gameshare.local/functions" %>
<c:set var="pageTitle" value="兑换记录"/>
<c:set var="activeNav" value="mall"/>
<%@ include file="common/header.jspf" %>

<section class="page-hero page-hero-sm">
    <div class="shell">
        <nav class="breadcrumb" aria-label="面包屑"><a href="${ctx}/home">首页</a><span>/</span><a href="${ctx}/mall">积分商城</a><span>/</span><span>兑换记录</span></nav>
        <div class="page-hero-row">
            <div>
                <span class="section-kicker">REDEMPTION ORDERS</span>
                <h1>兑换记录</h1>
                <p>每一笔积分兑换都会生成订单并永久留存，商品名称与价格均为兑换当时的快照。</p>
            </div>
            <div class="hero-actions">
                <a class="btn btn-ghost" href="${ctx}/wardrobe">我的装扮</a>
                <a class="btn btn-primary" href="${ctx}/mall">继续逛商城 <span>→</span></a>
            </div>
        </div>
    </div>
</section>

<section class="shell section-tight">
    <c:choose>
        <c:when test="${not empty pageResult.items}">
            <div class="result-line">共完成 <strong>${pageResult.totalItems}</strong> 笔兑换</div>
            <div class="order-list">
                <c:forEach var="order" items="${pageResult.items}">
                    <article class="order-card">
                        <div class="order-art deco-bg-${order.styleKey}">
                            <span>${order.icon}</span>
                        </div>
                        <div class="order-main">
                            <div class="order-title-row">
                                <h3><c:out value="${order.productName}"/></h3>
                                <span class="order-type">${order.typeLabel}</span>
                                <span class="order-status"><span>●</span> ${order.status == 'COMPLETED' ? '已完成' : order.status}</span>
                            </div>
                            <div class="order-meta">
                                <span>订单号 <code><c:out value="${order.orderNo}"/></code></span>
                                <span>兑换时间 ${gh:fmt(order.createdAt, 'yyyy-MM-dd HH:mm')}</span>
                                <span>数量 × ${order.quantity}</span>
                            </div>
                        </div>
                        <div class="order-amount">
                            <strong>-${order.totalPoints}</strong>
                            <span>积分</span>
                            <small>单价 ${order.unitPrice}</small>
                        </div>
                    </article>
                </c:forEach>
            </div>
            <%@ include file="common/pagination.jspf" %>
        </c:when>
        <c:otherwise>
            <div class="empty-state">
                <div class="empty-art">✦</div>
                <h3>还没有兑换过装扮</h3>
                <p>去积分商城看看，用攒下的积分换一枚喜欢的称号或勋章吧。</p>
                <a class="btn btn-primary" href="${ctx}/mall">去积分商城</a>
            </div>
        </c:otherwise>
    </c:choose>
</section>

<%@ include file="common/footer.jspf" %>
