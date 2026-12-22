package com.gameshare.entity;

import java.time.LocalDateTime;

public class Notification {
    private long id;
    private long userId;
    private Long actorId;
    private String category;
    private String type;
    private String title;
    private String content;
    private String linkUrl;
    private String bizType;
    private String bizId;
    private boolean read;
    private LocalDateTime readAt;
    private LocalDateTime createdAt;
    private String actorNickname;
    private String actorAvatar;
    private String actorRole;

    public long getId() {
        return id;
    }

    public void setId(long id) {
        this.id = id;
    }

    public long getUserId() {
        return userId;
    }

    public void setUserId(long userId) {
        this.userId = userId;
    }

    public Long getActorId() {
        return actorId;
    }

    public void setActorId(Long actorId) {
        this.actorId = actorId;
    }

    public String getCategory() {
        return category;
    }

    public void setCategory(String category) {
        this.category = category;
    }

    public String getType() {
        return type;
    }

    public void setType(String type) {
        this.type = type;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getContent() {
        return content;
    }

    public void setContent(String content) {
        this.content = content;
    }

    public String getLinkUrl() {
        return linkUrl;
    }

    public void setLinkUrl(String linkUrl) {
        this.linkUrl = linkUrl;
    }

    public String getBizType() {
        return bizType;
    }

    public void setBizType(String bizType) {
        this.bizType = bizType;
    }

    public String getBizId() {
        return bizId;
    }

    public void setBizId(String bizId) {
        this.bizId = bizId;
    }

    public boolean isRead() {
        return read;
    }

    public void setRead(boolean read) {
        this.read = read;
    }

    public LocalDateTime getReadAt() {
        return readAt;
    }

    public void setReadAt(LocalDateTime readAt) {
        this.readAt = readAt;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(LocalDateTime createdAt) {
        this.createdAt = createdAt;
    }

    public String getActorNickname() {
        return actorNickname;
    }

    public void setActorNickname(String actorNickname) {
        this.actorNickname = actorNickname;
    }

    public String getActorAvatar() {
        return actorAvatar;
    }

    public void setActorAvatar(String actorAvatar) {
        this.actorAvatar = actorAvatar;
    }

    public String getActorRole() {
        return actorRole;
    }

    public void setActorRole(String actorRole) {
        this.actorRole = actorRole;
    }

    public boolean isSystem() {
        return "SYSTEM".equals(category);
    }

    public String getActorInitial() {
        if (actorNickname == null || actorNickname.isEmpty()) {
            return "✦";
        }
        return new String(Character.toChars(actorNickname.codePointAt(0))).toUpperCase();
    }

    public String getActorTone() {
        long id = actorId == null ? 0 : actorId;
        return "tone-" + (int) (Math.floorMod(id, 6L) + 1);
    }

    public String getTypeIcon() {
        switch (type == null ? "" : type) {
            case "POST_LIKED":
                return "♥";
            case "POST_COMMENT":
            case "COMMENT_REPLY":
                return "✎";
            case "NEW_FOLLOWER":
                return "＋";
            case "POST_APPROVED":
                return "✓";
            case "POST_REJECTED":
                return "!";
            case "REPORT_RESULT":
                return "⚑";
            default:
                return "✦";
        }
    }
}
