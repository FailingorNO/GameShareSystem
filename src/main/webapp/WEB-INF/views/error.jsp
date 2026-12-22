<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<c:set var="status" value="${requestScope['javax.servlet.error.status_code']}"/>
<c:set var="detail" value="${requestScope['javax.servlet.error.message']}"/>
<c:if test="${empty status}"><c:set var="status" value="500"/></c:if>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${status} · 星游社</title>
    <link rel="stylesheet" href="${ctx}/static/css/app.css">
</head>
<body class="error-body">
<main class="error-shell">
    <a class="brand error-brand" href="${ctx}/home">
        <span class="brand-mark" aria-hidden="true">
            <svg viewBox="0 0 48 48" fill="none">
                <circle cx="24" cy="24" r="16" stroke="currentColor" stroke-width="2.4" opacity=".55"/>
                <path d="M9 28c7-7 23-12 34-8" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"/>
                <path d="M24 9l3.4 8.4L36 20l-7 5.8L30.8 36 24 31.2 17.2 36 19 25.8 12 20l8.6-2.6L24 9z" fill="currentColor"/>
            </svg>
        </span>
        <span class="brand-text"><strong>星游社</strong><small>GAMESHARE</small></span>
    </a>
    <div class="error-card">
        <div class="error-orbit" aria-hidden="true"></div>
        <div class="error-code">${status}</div>
        <span class="section-kicker">LOST IN THE STARFIELD</span>
        <c:choose>
            <c:when test="${status == 403}">
                <h1>这片区域暂时不对你开放</h1>
                <p>请确认你已使用正确的账号登录。审核中心、用户管理和平台通知等后台功能只有管理员可以访问。</p>
                <c:if test="${not empty detail}"><div class="error-detail"><c:out value="${detail}"/></div></c:if>
            </c:when>
            <c:when test="${status == 404}">
                <h1>这条链接似乎走丢了</h1>
                <p>页面可能已被删除、移动，或者地址输入有误。回到社区首页，继续寻找感兴趣的话题吧。</p>
            </c:when>
            <c:otherwise>
                <h1>服务器开了个小差</h1>
                <p>系统处理请求时遇到了问题，请稍后重试。如果问题一直出现，请联系社区管理员并告知操作时间。</p>
            </c:otherwise>
        </c:choose>
        <div class="error-actions">
            <a class="btn btn-primary btn-lg" href="${ctx}/home">返回首页 <span>→</span></a>
            <a class="btn btn-ghost btn-lg" href="${ctx}/posts">去社区广场</a>
        </div>
        <div class="error-help">
            <span>需要帮助？</span>
            <c:choose>
                <c:when test="${not empty sessionScope.loginUserId}"><a href="${ctx}/notifications">查看消息中心</a></c:when>
                <c:otherwise><a href="${ctx}/login">登录账号</a> <span>·</span> <a href="${ctx}/register">注册新账号</a></c:otherwise>
            </c:choose>
        </div>
    </div>
    <p class="error-foot">© ${pageContext.request.serverName} · 星游社 游戏社区交流系统（GameShare）</p>
</main>
</body>
</html>
