<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="gh" uri="http://gameshare.local/functions" %>
<c:set var="pageTitle" value="${isEdit ? '编辑帖子' : '发布帖子'}"/>
<c:set var="activeNav" value="community"/>
<%@ include file="common/header.jspf" %>

<section class="page-hero page-hero-sm editor-hero">
    <div class="shell">
        <nav class="breadcrumb" aria-label="面包屑">
            <a href="${ctx}/home">首页</a><span>/</span>
            <a href="${ctx}/posts">社区广场</a><span>/</span>
            <span>${isEdit ? '编辑帖子' : '发布帖子'}</span>
        </nav>
        <div class="page-hero-row">
            <div>
                <span class="section-kicker">${isEdit ? 'REFINE YOUR STORY' : 'SHARE YOUR PLAY'}</span>
                <h1>${isEdit ? '编辑帖子' : '写下你的游戏故事'}</h1>
                <p>
                    <c:choose>
                        <c:when test="${isEdit}">修改后的帖子会重新进入审核，审核通过后再次公开展示。</c:when>
                        <c:otherwise>发布成功后进入审核，管理员通过后即可展示在社区首页。</c:otherwise>
                    </c:choose>
                </p>
            </div>
            <a class="btn btn-ghost" href="${ctx}/my/posts">← 返回我的帖子</a>
        </div>
    </div>
</section>

<section class="shell section-tight">
    <c:if test="${not empty formError}">
        <div class="form-error-banner" role="alert">
            <span>!</span>
            <div><strong>提交未成功</strong><p><c:out value="${formError}"/></p></div>
        </div>
    </c:if>

    <div class="editor-layout">
        <form class="editor-card" action="${ctx}${isEdit ? '/post/edit' : '/post/new'}" method="post" enctype="multipart/form-data" id="postForm">
            <input type="hidden" name="_csrf" value="${fn:escapeXml(csrfToken)}">
            <c:if test="${isEdit}">
                <input type="hidden" name="id" value="${form.id}">
            </c:if>

            <div class="form-section">
                <div class="form-section-head">
                    <span class="form-step">01</span>
                    <div><h2>基础信息</h2><p>一个清晰、有吸引力的标题能让大家更快发现你的分享。</p></div>
                </div>
                <div class="field">
                    <div class="field-label-row">
                        <label for="title">帖子标题 <em>*</em></label>
                        <span class="char-count"><span data-count-output="title">${fn:length(form.title)}</span> / 80</span>
                    </div>
                    <input type="text" id="title" name="title" value="${fn:escapeXml(form.title)}" maxlength="80" required
                           data-count-input="title" placeholder="例如：《星海边境》开荒两周，我整理了这份不踩坑的新手路线">
                    <p class="field-hint">2 - 80 个字符，建议写清楚游戏名和内容看点。</p>
                </div>
                <div class="field-row">
                    <div class="field">
                        <label for="categoryId">帖子分类 <em>*</em></label>
                        <div class="select-wrap">
                            <select id="categoryId" name="categoryId" required>
                                <option value="" ${empty form.categoryId ? 'selected' : ''} disabled>请选择帖子分类</option>
                                <c:forEach var="cat" items="${categories}">
                                    <option value="${cat.id}" ${form.categoryId == cat.id ? 'selected' : ''}>${cat.icon} ${cat.name} · ${cat.description}</option>
                                </c:forEach>
                            </select>
                        </div>
                        <p class="field-hint">选对分类，更容易被同好发现。</p>
                    </div>
                    <div class="field">
                        <label for="tags">话题标签 <span class="optional">选填</span></label>
                        <input type="text" id="tags" name="tags" value="${fn:escapeXml(tagsText)}" maxlength="120"
                               placeholder="如：星海边境, 新手攻略, 开荒路线">
                        <p class="field-hint">用逗号分隔，最多 5 个，每个标签不超过 20 个字符。</p>
                    </div>
                </div>
            </div>

            <div class="form-section">
                <div class="form-section-head">
                    <span class="form-step">02</span>
                    <div><h2>正文内容</h2><p>把过程、细节和真实感受写下来，就是对其他玩家最好的帮助。</p></div>
                </div>
                <div class="field">
                    <div class="field-label-row">
                        <label for="content">正文 <em>*</em></label>
                        <span class="char-count"><span data-count-output="content">${fn:length(form.content)}</span> / 10000</span>
                    </div>
                    <textarea id="content" name="content" rows="16" maxlength="10000" required
                              data-count-input="content"
                              placeholder="可以按“背景 / 路线 / 关键细节 / 总结”的结构来写，让内容更易读…"><c:out value="${form.content}"/></textarea>
                    <p class="field-hint">10 - 10000 个字符。支持换行，保存后会按原样排版并自动转义特殊字符。</p>
                </div>
            </div>

            <div class="form-section">
                <div class="form-section-head">
                    <span class="form-step">03</span>
                    <div><h2>帖子配图 <span class="optional">选填</span></h2><p>支持 JPG / PNG / GIF / WEBP，单张不超过 5MB，最多 ${maxImages} 张。</p></div>
                </div>
                <c:if test="${not empty existingImages}">
                    <div class="field">
                        <label>已上传的图片</label>
                        <p class="field-hint">取消勾选“保留”即可在保存后删除对应图片。</p>
                        <div class="existing-images">
                            <c:forEach var="img" items="${existingImages}">
                                <label class="existing-image">
                                    <img src="${ctx}${img.imageUrl}" alt="已上传配图">
                                    <span class="existing-image-check">
                                        <input type="checkbox" name="keepImage" value="${img.id}" ${keptImageIds.contains(img.id) ? 'checked' : ''}>
                                        保留这张
                                    </span>
                                </label>
                            </c:forEach>
                        </div>
                    </div>
                </c:if>
                <div class="field">
                    <label for="postImages">${empty existingImages ? '上传配图' : '继续添加图片'}</label>
                    <label class="upload-drop" for="postImages" id="postUploadDrop">
                        <span class="upload-icon" aria-hidden="true">⇧</span>
                        <span class="upload-copy">
                            <strong>点击选择图片，或把图片拖到这里</strong>
                            <small>JPG / PNG / GIF / WEBP · 单张 ≤ 5MB · 最多选择 6 张</small>
                        </span>
                        <span class="btn btn-ghost btn-sm">选择图片</span>
                    </label>
                    <input type="file" id="postImages" name="newImages" accept="image/jpeg,image/png,image/gif,image/webp" multiple class="visually-hidden-file">
                    <div class="image-preview-grid" id="postImagePreview" aria-live="polite"></div>
                    <p class="field-hint">图片将按上传顺序展示，第一张作为列表封面。</p>
                </div>
            </div>

            <div class="editor-submit">
                <div class="editor-submit-note">
                    <span>ⓘ</span>
                    <p>提交即表示你同意社区友善交流规范，帖子将通过管理员审核后公开展示。</p>
                </div>
                <div class="editor-submit-actions">
                    <c:choose>
                        <c:when test="${isEdit}">
                            <a class="btn btn-ghost" href="${ctx}/post?id=${form.id}">取消</a>
                        </c:when>
                        <c:otherwise>
                            <a class="btn btn-ghost" href="${ctx}/my/posts">取消</a>
                        </c:otherwise>
                    </c:choose>
                    <button type="submit" class="btn btn-primary btn-lg" id="postSubmitBtn">
                        ${isEdit ? '保存修改并提交审核' : '发布帖子并提交审核'} <span>→</span>
                    </button>
                </div>
            </div>
        </form>

        <aside class="editor-side">
            <div class="side-card">
                <div class="side-card-head">
                    <span class="side-icon">✦</span>
                    <div><h3>创作小贴士</h3><p>让好内容被更多人看见</p></div>
                </div>
                <ol class="editor-tips">
                    <li><strong>标题具体一点</strong><span>带上游戏名、版本或场景，比“分享一个攻略”更容易被搜索到。</span></li>
                    <li><strong>正文分段清晰</strong><span>用空行和小标题拆开长内容，手机阅读也会更轻松。</span></li>
                    <li><strong>配图注意隐私</strong><span>上传前记得遮挡游戏 ID、联系方式等个人信息。</span></li>
                    <li><strong>尊重原创与他人</strong><span>转载请注明出处，不发布广告引流和攻击性内容。</span></li>
                </ol>
            </div>
            <div class="side-card review-flow">
                <h3>发布流程</h3>
                <div class="flow-step"><span>1</span><div><strong>提交帖子</strong><small>内容保存为“待审核”，并获得发帖积分</small></div></div>
                <div class="flow-line"></div>
                <div class="flow-step"><span>2</span><div><strong>管理员审核</strong><small>审核通过、公开展示；未通过会告知原因</small></div></div>
                <div class="flow-line"></div>
                <div class="flow-step"><span>3</span><div><strong>参与互动</strong><small>收到点赞、评论与回复时会在通知中心提醒</small></div></div>
            </div>
            <div class="side-card points-hint">
                <span class="side-icon amber">＋</span>
                <div><strong>发帖奖励 +5 积分</strong><p>每日最多奖励 5 次，编辑帖子不会重复发放。</p></div>
            </div>
        </aside>
    </div>
</section>

<%@ include file="common/footer.jspf" %>
