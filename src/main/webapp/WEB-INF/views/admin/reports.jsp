<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="gh" uri="http://gameshare.local/functions" %>
<c:set var="pageTitle" value="评论举报复核"/>
<c:set var="activeNav" value="admin"/>
<%@ include file="../common/header.jspf" %>

<section class="page-hero page-hero-sm admin-hero">
    <div class="shell">
        <nav class="breadcrumb" aria-label="面包屑"><a href="${ctx}/home">首页</a><span>/</span><a href="${ctx}/admin">审核工作台</a><span>/</span><span>评论举报复核</span></nav>
        <div class="page-hero-row">
            <div>
                <span class="section-kicker">REPORT REVIEW CENTER</span>
                <h1>评论举报复核</h1>
                <p>评论可自由发表，无需事先审核；被举报后由管理员人工复核，并给出明确处置与反馈。</p>
            </div>
            <div class="hero-actions">
                <a class="btn btn-ghost" href="${ctx}/admin/posts?status=PENDING">帖子审核队列</a>
                <a class="btn btn-primary" href="${ctx}/admin">返回工作台 <span>→</span></a>
            </div>
        </div>
    </div>
</section>

<section class="shell section-tight">
    <div class="report-summary-strip">
        <div class="report-summary-count">
            <strong>${fn:length(pendingReports)}</strong>
            <span>条被举报评论待复核</span>
        </div>
        <p>请结合评论原文和举报说明作出处理：<strong>扣积分</strong>或<strong>封禁评论权限</strong>会同时移除评论；如果复核后认为<strong>未发现不良言行</strong>，请选择反馈选项，评论将保持正常展示。每条处理结果都会通知评论作者与举报人。</p>
    </div>

    <c:choose>
        <c:when test="${not empty pendingReports}">
            <div class="report-card-list">
                <c:forEach var="rv" items="${pendingReports}">
                    <article class="report-card" id="comment-${rv.comment.id}">
                        <div class="report-card-head">
                            <div class="report-author">
                                <c:choose>
                                    <c:when test="${not empty rv.comment.userAvatar}">
                                        <img class="avatar avatar-md" src="${ctx}${rv.comment.userAvatar}" alt="">
                                    </c:when>
                                    <c:otherwise>
                                        <span class="avatar avatar-md ${rv.comment.avatarTone}" aria-hidden="true">${rv.comment.initial}</span>
                                    </c:otherwise>
                                </c:choose>
                                <div>
                                    <div class="report-author-name">
                                        <a href="${ctx}/user?id=${rv.comment.userId}" target="_blank" rel="noopener"><c:out value="${rv.comment.userNickname}"/></a>
                                        <c:if test="${rv.comment.admin}"><span class="role-pill role-admin">管理员</span></c:if>
                                    </div>
                                    <div class="report-author-meta">
                                        评论 #${rv.comment.id} · ${gh:fmt(rv.comment.createdAt, 'yyyy-MM-dd HH:mm')} · 评论于《<c:out value="${rv.postTitle}"/>》
                                    </div>
                                </div>
                            </div>
                            <div class="report-head-right">
                                <span class="report-pending-pill">⚑ 待复核</span>
                                <a class="text-link" href="${ctx}/post?id=${rv.postId}#comment-${rv.comment.id}" target="_blank" rel="noopener">查看原帖上下文 <span>↗</span></a>
                            </div>
                        </div>

                        <blockquote class="report-quote report-quote-large">
                            <span class="quote-mark" aria-hidden="true">“</span>
                            <c:out value="${rv.comment.content}"/>
                        </blockquote>

                        <div class="report-reasons-box">
                            <div class="report-reasons-title">
                                <span>举报信息</span>
                                <strong>${fn:length(rv.reports)} 位用户举报</strong>
                            </div>
                            <div class="reporter-list">
                                <c:forEach var="r" items="${rv.reports}">
                                    <div class="reporter-item">
                                        <c:choose>
                                            <c:when test="${not empty r.reporterAvatar}">
                                                <img class="avatar avatar-xs" src="${ctx}${r.reporterAvatar}" alt="">
                                            </c:when>
                                            <c:otherwise>
                                                <span class="avatar avatar-xs tone-2" aria-hidden="true">${fn:substring(r.reporterNickname, 0, 1)}</span>
                                            </c:otherwise>
                                        </c:choose>
                                        <div class="reporter-item-main">
                                            <div>
                                                <strong><c:out value="${r.reporterNickname}"/></strong>
                                                <span class="reason-tag"><c:out value="${r.reasonLabel}"/></span>
                                                <small>${gh:fmt(r.createdAt, 'MM-dd HH:mm')}</small>
                                            </div>
                                            <p><c:out value="${empty r.detail ? '举报人未填写补充说明。' : r.detail}"/></p>
                                        </div>
                                    </div>
                                </c:forEach>
                            </div>
                        </div>

                        <div class="resolve-box">
                            <div class="resolve-box-head">
                                <h3>复核处理</h3>
                                <p>三种处置任选其一，将同时处理这条评论的全部待处理举报。</p>
                            </div>
                            <div class="resolve-grid">
                                <form action="${ctx}/admin/reports" method="post" class="resolve-option resolve-deduct" data-confirm="确定判定该评论违规并扣除作者积分吗？评论将被移除。">
                                    <input type="hidden" name="_csrf" value="${fn:escapeXml(csrfToken)}">
                                    <input type="hidden" name="commentId" value="${rv.comment.id}">
                                    <input type="hidden" name="action" value="DEDUCT">
                                    <input type="hidden" name="returnUrl" value="${fn:escapeXml(returnUrl)}">
                                    <div class="resolve-option-head">
                                        <span class="resolve-icon">－</span>
                                        <div><h4>判定违规 · 扣积分</h4><p>移除评论，并扣除评论作者积分；余额不足时扣至 0 为止。</p></div>
                                    </div>
                                    <label class="resolve-input">
                                        <span>扣除积分</span>
                                        <span class="input-with-suffix"><input type="number" name="penaltyPoints" min="1" max="100" value="20" required><small>分</small></span>
                                    </label>
                                    <label class="resolve-input">
                                        <span>处理意见（选填）</span>
                                        <input type="text" name="note" maxlength="300" placeholder="如：含人身攻击言论，予以移除并扣分">
                                    </label>
                                    <button type="submit" class="btn btn-danger btn-block">扣积分并移除评论</button>
                                </form>

                                <form action="${ctx}/admin/reports" method="post" class="resolve-option resolve-ban" data-confirm="确定判定该评论违规并封禁作者评论权限吗？评论将被移除。">
                                    <input type="hidden" name="_csrf" value="${fn:escapeXml(csrfToken)}">
                                    <input type="hidden" name="commentId" value="${rv.comment.id}">
                                    <input type="hidden" name="action" value="BAN">
                                    <input type="hidden" name="returnUrl" value="${fn:escapeXml(returnUrl)}">
                                    <div class="resolve-option-head">
                                        <span class="resolve-icon">⚑</span>
                                        <div><h4>判定违规 · 封禁评论权限</h4><p>移除评论，并从当前时间起暂停作者的评论与回复权限。</p></div>
                                    </div>
                                    <label class="resolve-input">
                                        <span>封禁天数</span>
                                        <span class="input-with-suffix"><input type="number" name="banDays" min="1" max="365" value="7" required><small>天</small></span>
                                    </label>
                                    <label class="resolve-input">
                                        <span>处理意见（选填）</span>
                                        <input type="text" name="note" maxlength="300" placeholder="如：多次发布攻击性言论，暂停评论权限">
                                    </label>
                                    <button type="submit" class="btn btn-outline-warn btn-block">封禁评论权限并移除评论</button>
                                </form>

                                <form action="${ctx}/admin/reports" method="post" class="resolve-option resolve-dismiss" data-confirm="确定反馈“未发现不良言行”吗？评论将保持正常展示，举报人与评论作者都会收到通知。">
                                    <input type="hidden" name="_csrf" value="${fn:escapeXml(csrfToken)}">
                                    <input type="hidden" name="commentId" value="${rv.comment.id}">
                                    <input type="hidden" name="action" value="DISMISS">
                                    <input type="hidden" name="returnUrl" value="${fn:escapeXml(returnUrl)}">
                                    <div class="resolve-option-head">
                                        <span class="resolve-icon">✓</span>
                                        <div><h4>未发现不良言行</h4><p>评论无需处置，保持正常展示；向举报人反馈复核意见，并告知评论作者。</p></div>
                                    </div>
                                    <label class="resolve-input">
                                        <span>反馈意见（选填）</span>
                                        <input type="text" name="note" maxlength="300" placeholder="默认：经复核未发现不良言行。">
                                    </label>
                                    <div class="dismiss-spacer"></div>
                                    <button type="submit" class="btn btn-success btn-block">反馈“未发现不良言行”</button>
                                </form>
                            </div>
                        </div>
                    </article>
                </c:forEach>
            </div>
        </c:when>
        <c:otherwise>
            <div class="empty-state">
                <div class="empty-art">✓</div>
                <h3>目前没有待复核的举报</h3>
                <p>所有被举报的评论都已处理完毕，新的举报会出现在这里。</p>
                <a class="btn btn-ghost" href="${ctx}/admin">返回审核工作台</a>
            </div>
        </c:otherwise>
    </c:choose>

    <section class="panel-card report-history" id="history">
        <div class="panel-head panel-head-row">
            <div>
                <span class="section-kicker">MODERATION HISTORY</span>
                <h2>举报处理历史</h2>
                <p>最近 12 条评论举报处置记录，所有处理均留有管理员、时间与处理意见。</p>
            </div>
            <span class="panel-badge">操作日志</span>
        </div>
        <c:choose>
            <c:when test="${not empty resolvedLogs}">
                <div class="history-list">
                    <c:forEach var="log" items="${resolvedLogs}">
                        <div class="history-row">
                            <span class="history-action-tag action-${fn:toLowerCase(log.action)}">${log.actionLabel}</span>
                            <div class="history-main">
                                <p>${fn:escapeXml(log.detail)}</p>
                                <small>对象：评论 #${log.targetId} · 操作人：<c:out value="${log.adminNickname}"/> · ${gh:fmt(log.createdAt, 'yyyy-MM-dd HH:mm')}</small>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </c:when>
            <c:otherwise>
                <div class="mini-empty"><span>ⓘ</span><div><strong>暂无处理历史</strong><p>完成一次举报复核后，处置记录会显示在这里。</p></div></div>
            </c:otherwise>
        </c:choose>
    </section>
</section>

<%@ include file="../common/footer.jspf" %>
