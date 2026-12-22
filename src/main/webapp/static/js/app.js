(function () {
    "use strict";

    /* ---------------------------------------------------------------------
     * 移动端导航
     * ------------------------------------------------------------------- */
    var header = document.getElementById("siteHeader");
    var menuToggle = document.querySelector(".js-menu-toggle");
    if (header && menuToggle) {
        menuToggle.addEventListener("click", function () {
            var open = header.classList.toggle("nav-open");
            menuToggle.setAttribute("aria-expanded", open ? "true" : "false");
        });
        header.querySelectorAll(".main-nav a").forEach(function (link) {
            link.addEventListener("click", function () {
                header.classList.remove("nav-open");
                menuToggle.setAttribute("aria-expanded", "false");
            });
        });
        document.addEventListener("click", function (event) {
            if (!header.contains(event.target)) {
                header.classList.remove("nav-open");
                menuToggle.setAttribute("aria-expanded", "false");
            }
        });
    }

    /* ---------------------------------------------------------------------
     * 用户下拉菜单：点击外部/Esc 关闭，同时只保留一个 details 打开
     * ------------------------------------------------------------------- */
    var userPops = document.querySelectorAll(".user-pop");
    userPops.forEach(function (pop) {
        pop.addEventListener("toggle", function () {
            if (pop.open) {
                userPops.forEach(function (other) {
                    if (other !== pop) {
                        other.open = false;
                    }
                });
            }
        });
    });
    document.addEventListener("click", function (event) {
        userPops.forEach(function (pop) {
            if (pop.open && !pop.contains(event.target)) {
                pop.open = false;
            }
        });
    });
    document.addEventListener("keydown", function (event) {
        if (event.key === "Escape") {
            userPops.forEach(function (pop) { pop.open = false; });
            if (header) {
                header.classList.remove("nav-open");
            }
            if (menuToggle) {
                menuToggle.setAttribute("aria-expanded", "false");
            }
        }
    });

    /* ---------------------------------------------------------------------
     * Flash 提示
     * ------------------------------------------------------------------- */
    document.querySelectorAll(".toast").forEach(function (toast) {
        var close = toast.querySelector(".toast-close");
        var dismissed = false;
        function dismiss() {
            if (dismissed) {
                return;
            }
            dismissed = true;
            toast.classList.add("toast-hide");
            window.setTimeout(function () {
                if (toast.parentNode) {
                    toast.parentNode.removeChild(toast);
                }
            }, 260);
        }
        if (close) {
            close.addEventListener("click", dismiss);
        }
        window.setTimeout(dismiss, 8500);
    });

    /* ---------------------------------------------------------------------
     * 危险/重要操作确认，以及按钮级确认
     * ------------------------------------------------------------------- */
    document.addEventListener("submit", function (event) {
        var form = event.target;
        if (!(form instanceof HTMLFormElement)) {
            return;
        }
        var submitter = event.submitter || null;
        var message = form.getAttribute("data-confirm");
        if (!message && submitter && submitter.hasAttribute("data-confirm-button")) {
            message = submitter.getAttribute("data-confirm");
        }
        if (message && !window.confirm(message)) {
            event.preventDefault();
            return;
        }
        // 两次密码一致性校验（注册、重置密码）
        var pass = form.querySelector('input[name="password"]');
        var confirm = form.querySelector('input[name="confirmPassword"]');
        if (pass && confirm && confirm.value && pass.value !== confirm.value) {
            event.preventDefault();
            confirm.setCustomValidity("两次输入的密码不一致");
            confirm.reportValidity();
            return;
        }
    });
    document.querySelectorAll('input[name="confirmPassword"]').forEach(function (confirm) {
        confirm.addEventListener("input", function () {
            confirm.setCustomValidity("");
        });
    });

    /* ---------------------------------------------------------------------
     * 密码显示/隐藏
     * ------------------------------------------------------------------- */
    document.querySelectorAll(".js-toggle-password").forEach(function (button) {
        button.addEventListener("click", function () {
            var target = document.querySelector(button.getAttribute("data-target"));
            if (!target) {
                return;
            }
            var show = target.type === "password";
            target.type = show ? "text" : "password";
            button.textContent = show ? "隐藏" : "显示";
            button.setAttribute("aria-label", show ? "隐藏密码" : "显示密码");
        });
    });

    /* ---------------------------------------------------------------------
     * 字数统计
     * ------------------------------------------------------------------- */
    function updateCounter(input) {
        var key = input.getAttribute("data-count-input");
        if (!key) {
            return;
        }
        var output = document.querySelector('[data-count-output="' + key + '"]') ||
            document.getElementById(key + "Count");
        if (!output) {
            return;
        }
        var length = input.value.length;
        output.textContent = String(length);
        var max = parseInt(input.getAttribute("maxlength"), 10);
        if (!isNaN(max)) {
            var ratio = length / max;
            output.style.color = ratio >= 1 ? "#ff9aa8" : (ratio >= 0.9 ? "#ffd08c" : "");
        }
    }
    document.querySelectorAll("[data-count-input]").forEach(function (input) {
        updateCounter(input);
        input.addEventListener("input", function () { updateCounter(input); });
    });

    /* ---------------------------------------------------------------------
     * 评论：点击“回复”定位到评论框，支持 Ctrl/Cmd + Enter 发布
     * ------------------------------------------------------------------- */
    var commentForm = document.getElementById("commentForm");
    var commentContent = document.getElementById("commentContent");
    var replyParentId = document.getElementById("replyParentId");
    var replyTarget = document.getElementById("replyTarget");
    var replyTargetName = document.getElementById("replyTargetName");
    var cancelReply = document.getElementById("cancelReply");
    var defaultCommentPlaceholder = commentContent ? commentContent.getAttribute("placeholder") : "";

    function resetReplyTarget() {
        if (replyParentId) {
            replyParentId.value = "";
        }
        if (replyTarget) {
            replyTarget.hidden = true;
        }
        if (commentContent) {
            commentContent.placeholder = defaultCommentPlaceholder;
        }
    }
    document.querySelectorAll(".js-reply").forEach(function (button) {
        button.addEventListener("click", function () {
            if (!commentForm || !commentContent || !replyParentId) {
                return;
            }
            var id = button.getAttribute("data-parent-id");
            var name = button.getAttribute("data-parent-name") || "这位玩家";
            replyParentId.value = id;
            if (replyTargetName) {
                replyTargetName.textContent = "@" + name;
            }
            if (replyTarget) {
                replyTarget.hidden = false;
            }
            commentContent.placeholder = "回复 @" + name + "，友善表达你的看法…";
            commentForm.scrollIntoView({ behavior: "smooth", block: "center" });
            window.setTimeout(function () { commentContent.focus({ preventScroll: true }); }, 280);
        });
    });
    if (cancelReply) {
        cancelReply.addEventListener("click", function () {
            resetReplyTarget();
            if (commentContent) {
                commentContent.focus();
            }
        });
    }
    if (commentContent && commentForm) {
        commentContent.addEventListener("keydown", function (event) {
            if ((event.ctrlKey || event.metaKey) && event.key === "Enter") {
                event.preventDefault();
                if (commentContent.value.trim() && commentContent.checkValidity()) {
                    if (typeof commentForm.requestSubmit === "function") {
                        commentForm.requestSubmit();
                    } else {
                        commentForm.submit();
                    }
                }
            }
        });
        commentContent.addEventListener("input", function () {
            if (replyParentId && replyParentId.value && commentContent.value.trim() === "") {
                // 保留回复目标，只有点击取消回复或发送成功后页面刷新才清空
                return;
            }
        });
    }

    /* ---------------------------------------------------------------------
     * 头像预览
     * ------------------------------------------------------------------- */
    document.querySelectorAll("[data-avatar-preview]").forEach(function (input) {
        input.addEventListener("change", function () {
            var target = document.querySelector(input.getAttribute("data-avatar-preview"));
            if (!target || !input.files || !input.files[0]) {
                return;
            }
            var file = input.files[0];
            if (file.size > 2 * 1024 * 1024) {
                window.alert("头像图片不能超过 2MB，请选择更小的图片。");
                input.value = "";
                return;
            }
            if (!/^image\/(jpeg|png|gif|webp)$/.test(file.type)) {
                window.alert("头像仅支持 JPG、PNG、GIF、WEBP 格式。");
                input.value = "";
                return;
            }
            var reader = new FileReader();
            reader.onload = function () {
                var img = document.createElement("img");
                img.className = "avatar avatar-2xl";
                img.alt = "新头像预览";
                img.src = reader.result;
                target.innerHTML = "";
                target.appendChild(img);
            };
            reader.readAsDataURL(file);
        });
    });

    /* ---------------------------------------------------------------------
     * 帖子配图：多选预览、移除、数量校验与拖放
     * ------------------------------------------------------------------- */
    var postImages = document.getElementById("postImages");
    var preview = document.getElementById("postImagePreview");
    var uploadDrop = document.getElementById("postUploadDrop");
    var previewUrls = [];

    if (postImages && preview) {
        var MAX_IMAGES = 6;

        function keptExistingCount() {
            return document.querySelectorAll('input[name="keepImage"]:checked').length;
        }

        function setFiles(files) {
            try {
                var transfer = new DataTransfer();
                Array.prototype.slice.call(files).forEach(function (file) {
                    transfer.items.add(file);
                });
                postImages.files = transfer.files;
            } catch (e) {
                // 不支持 DataTransfer 的旧浏览器直接保留原始选择
            }
        }

        function currentFiles() {
            return Array.prototype.slice.call(postImages.files || []);
        }

        function renderPreview(note) {
            previewUrls.forEach(function (url) { URL.revokeObjectURL(url); });
            previewUrls = [];
            preview.innerHTML = "";
            var files = currentFiles();
            files.forEach(function (file, index) {
                var card = document.createElement("div");
                card.className = "preview-card";
                var img = document.createElement("img");
                img.alt = "待上传图片 " + (index + 1);
                var url = URL.createObjectURL(file);
                previewUrls.push(url);
                img.src = url;
                var remove = document.createElement("button");
                remove.type = "button";
                remove.className = "preview-remove";
                remove.setAttribute("aria-label", "移除这张图片");
                remove.textContent = "×";
                remove.addEventListener("click", function () {
                    var remaining = currentFiles().filter(function (_, i) { return i !== index; });
                    setFiles(remaining);
                    renderPreview();
                });
                var name = document.createElement("span");
                name.className = "preview-name";
                name.textContent = file.name;
                card.appendChild(img);
                card.appendChild(remove);
                card.appendChild(name);
                preview.appendChild(card);
            });
            if (note) {
                var noteEl = document.createElement("div");
                noteEl.className = "preview-limit-note";
                noteEl.textContent = note;
                preview.appendChild(noteEl);
            }
        }

        function acceptFiles(fileList) {
            var incoming = Array.prototype.slice.call(fileList || []);
            var kept = keptExistingCount();
            var allowed = Math.max(0, MAX_IMAGES - kept);
            var existing = currentFiles();
            var merged = existing.concat(incoming);
            var note = "";
            var tooMany = merged.length > allowed;
            if (tooMany) {
                merged = merged.slice(0, allowed);
                note = kept > 0
                    ? "最多保留和上传共 6 张图片（已保留 " + kept + " 张），超出的图片未加入。"
                    : "最多上传 6 张图片，超出的图片未加入。";
            }
            var invalid = merged.filter(function (file) {
                return !/^image\/(jpeg|png|gif|webp)$/.test(file.type);
            });
            if (invalid.length > 0) {
                merged = merged.filter(function (file) {
                    return /^image\/(jpeg|png|gif|webp)$/.test(file.type);
                });
                note = (note ? note + " " : "") + "仅支持 JPG、PNG、GIF、WEBP 图片，不支持的格式已忽略。";
            }
            var oversized = merged.filter(function (file) { return file.size > 5 * 1024 * 1024; });
            if (oversized.length > 0) {
                merged = merged.filter(function (file) { return file.size <= 5 * 1024 * 1024; });
                note = (note ? note + " " : "") + "单张图片不能超过 5MB，过大的图片已忽略。";
            }
            setFiles(merged);
            if (tooMany) {
                // 让 input 的 files 与裁剪后的列表同步
                try { postImages.files = postImages.files; } catch (e) { /* noop */ }
            }
            renderPreview(note);
        }

        postImages.addEventListener("change", function () {
            acceptFiles(postImages.files);
        });

        document.querySelectorAll('input[name="keepImage"]').forEach(function (checkbox) {
            checkbox.addEventListener("change", function () {
                var kept = keptExistingCount();
                var files = currentFiles();
                if (kept + files.length > MAX_IMAGES) {
                    checkbox.checked = false;
                    window.alert("帖子最多保留和上传共 6 张图片，请先移除部分待上传图片。");
                }
            });
        });

        if (uploadDrop) {
            ["dragenter", "dragover"].forEach(function (type) {
                uploadDrop.addEventListener(type, function (event) {
                    event.preventDefault();
                    event.stopPropagation();
                    uploadDrop.classList.add("is-dragover");
                });
            });
            ["dragleave", "dragend"].forEach(function (type) {
                uploadDrop.addEventListener(type, function (event) {
                    event.preventDefault();
                    uploadDrop.classList.remove("is-dragover");
                });
            });
            uploadDrop.addEventListener("drop", function (event) {
                event.preventDefault();
                event.stopPropagation();
                uploadDrop.classList.remove("is-dragover");
                if (event.dataTransfer && event.dataTransfer.files) {
                    acceptFiles(event.dataTransfer.files);
                }
            });
        }
    }

    /* ---------------------------------------------------------------------
     * 管理后台：系统通知表单
     * ------------------------------------------------------------------- */
    var recipientMode = document.getElementById("recipientMode");
    var targetUserField = document.getElementById("targetUserField");
    var targetUserId = document.getElementById("targetUserId");
    if (recipientMode && targetUserField && targetUserId) {
        function syncRecipientField() {
            var single = recipientMode.value === "USER";
            targetUserField.classList.toggle("is-muted", !single);
            targetUserId.required = single;
        }
        recipientMode.addEventListener("change", syncRecipientField);
        syncRecipientField();
    }

    var noticeTitle = document.getElementById("noticeTitle");
    var noticeContent = document.getElementById("noticeContent");
    var noticePreviewTitle = document.getElementById("noticePreviewTitle");
    var noticePreviewContent = document.getElementById("noticePreviewContent");
    if (noticeTitle && noticeContent && noticePreviewTitle && noticePreviewContent) {
        function updateNoticePreview() {
            noticePreviewTitle.textContent = noticeTitle.value.trim() || "通知标题会显示在这里";
            noticePreviewContent.textContent = noticeContent.value.trim() ||
                "通知正文会显示在这里，接收者点击后即可在消息中心查看完整内容。";
        }
        noticeTitle.addEventListener("input", updateNoticePreview);
        noticeContent.addEventListener("input", updateNoticePreview);
        updateNoticePreview();
    }

})();
