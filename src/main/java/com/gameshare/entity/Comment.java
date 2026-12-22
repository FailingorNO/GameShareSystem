package com.gameshare.entity;

import com.gameshare.util.ValidationUtil;

import java.time.LocalDateTime;

public class Comment {
    private long id;
    private long postId;
    private long userId;
    private Long rootId;
    private Long parentId;
    private Long replyToUserId;
    private String content;
    private int likeCount;
    private String status;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    private String userNickname;
    private String userAvatar;
    private String userRole;
    private String replyToNickname;
    private boolean liked;

    public long getId() {
        return id;
    }

    public void setId(long id) {
        this.id = id;
    }

    public long getPostId() {
        return postId;
    }

    public void setPostId(long postId) {
        this.postId = postId;
    }

    public long getUserId() {
        return userId;
    }

    public void setUserId(long userId) {
        this.userId = userId;
    }

    public Long getRootId() {
        return rootId;
    }

    public void setRootId(Long rootId) {
        this.rootId = rootId;
    }

    public Long getParentId() {
        return parentId;
    }

    public void setParentId(Long parentId) {
        this.parentId = parentId;
    }

    public Long getReplyToUserId() {
        return replyToUserId;
    }

    public void setReplyToUserId(Long replyToUserId) {
        this.replyToUserId = replyToUserId;
    }

    public String getContent() {
        return content;
    }

    public void setContent(String content) {
        this.content = content;
    }

    public int getLikeCount() {
        return likeCount;
    }

    public void setLikeCount(int likeCount) {
        this.likeCount = likeCount;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(LocalDateTime createdAt) {
        this.createdAt = createdAt;
    }

    public LocalDateTime getUpdatedAt() {
        return updatedAt;
    }

    public void setUpdatedAt(LocalDateTime updatedAt) {
        this.updatedAt = updatedAt;
    }

    public String getUserNickname() {
        return userNickname;
    }

    public void setUserNickname(String userNickname) {
        this.userNickname = userNickname;
    }

    public String getUserAvatar() {
        return userAvatar;
    }

    public void setUserAvatar(String userAvatar) {
        this.userAvatar = userAvatar;
    }

    public String getUserRole() {
        return userRole;
    }

    public void setUserRole(String userRole) {
        this.userRole = userRole;
    }

    public String getReplyToNickname() {
        return replyToNickname;
    }

    public void setReplyToNickname(String replyToNickname) {
        this.replyToNickname = replyToNickname;
    }

    public boolean isLiked() {
        return liked;
    }

    public void setLiked(boolean liked) {
        this.liked = liked;
    }

    public boolean isRemoved() {
        return "REMOVED".equals(status);
    }

    public boolean isReply() {
        return rootId != null;
    }

    public String getInitial() {
        if (userNickname == null || userNickname.isEmpty()) {
            return "?";
        }
        return new String(Character.toChars(userNickname.codePointAt(0))).toUpperCase();
    }

    public String getAvatarTone() {
        return "tone-" + (int) (Math.floorMod(userId, 6L) + 1);
    }

    public boolean isAdmin() {
        return "ADMIN".equals(userRole);
    }

    public String getExcerpt() {
        return ValidationUtil.truncate(content, 50);
    }
}
