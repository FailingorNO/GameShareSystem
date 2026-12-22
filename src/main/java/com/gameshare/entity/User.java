package com.gameshare.entity;

import java.time.LocalDateTime;

/** 用户实体；equipped* 字段为当前佩戴装扮的只读展示信息。 */
public class User {
    private long id;
    private String username;
    private String nickname;
    private String email;
    private String passwordHash;
    private String role;
    private String avatarUrl;
    private String bio;
    private int points;
    private String status;
    private LocalDateTime commentBannedUntil;
    private boolean firstLoginRewarded;
    private int tokenVersion;
    private int loginCount;
    private LocalDateTime lastLoginAt;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    private String equippedTitle;
    private String equippedTitleIcon;
    private String equippedTitleStyle;
    private String equippedBadge;
    private String equippedBadgeIcon;
    private String equippedBadgeStyle;
    private int postCount;
    private int commentCount;

    public long getId() {
        return id;
    }

    public void setId(long id) {
        this.id = id;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getNickname() {
        return nickname;
    }

    public void setNickname(String nickname) {
        this.nickname = nickname;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getPasswordHash() {
        return passwordHash;
    }

    public void setPasswordHash(String passwordHash) {
        this.passwordHash = passwordHash;
    }

    public String getRole() {
        return role;
    }

    public void setRole(String role) {
        this.role = role;
    }

    public String getAvatarUrl() {
        return avatarUrl;
    }

    public void setAvatarUrl(String avatarUrl) {
        this.avatarUrl = avatarUrl;
    }

    public String getBio() {
        return bio;
    }

    public void setBio(String bio) {
        this.bio = bio;
    }

    public int getPoints() {
        return points;
    }

    public void setPoints(int points) {
        this.points = points;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public LocalDateTime getCommentBannedUntil() {
        return commentBannedUntil;
    }

    public void setCommentBannedUntil(LocalDateTime commentBannedUntil) {
        this.commentBannedUntil = commentBannedUntil;
    }

    public boolean isFirstLoginRewarded() {
        return firstLoginRewarded;
    }

    public void setFirstLoginRewarded(boolean firstLoginRewarded) {
        this.firstLoginRewarded = firstLoginRewarded;
    }

    public int getTokenVersion() {
        return tokenVersion;
    }

    public void setTokenVersion(int tokenVersion) {
        this.tokenVersion = tokenVersion;
    }

    public int getLoginCount() {
        return loginCount;
    }

    public void setLoginCount(int loginCount) {
        this.loginCount = loginCount;
    }

    public LocalDateTime getLastLoginAt() {
        return lastLoginAt;
    }

    public void setLastLoginAt(LocalDateTime lastLoginAt) {
        this.lastLoginAt = lastLoginAt;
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

    public String getEquippedTitle() {
        return equippedTitle;
    }

    public void setEquippedTitle(String equippedTitle) {
        this.equippedTitle = equippedTitle;
    }

    public String getEquippedTitleIcon() {
        return equippedTitleIcon;
    }

    public void setEquippedTitleIcon(String equippedTitleIcon) {
        this.equippedTitleIcon = equippedTitleIcon;
    }

    public String getEquippedTitleStyle() {
        return equippedTitleStyle;
    }

    public void setEquippedTitleStyle(String equippedTitleStyle) {
        this.equippedTitleStyle = equippedTitleStyle;
    }

    public String getEquippedBadge() {
        return equippedBadge;
    }

    public void setEquippedBadge(String equippedBadge) {
        this.equippedBadge = equippedBadge;
    }

    public String getEquippedBadgeIcon() {
        return equippedBadgeIcon;
    }

    public void setEquippedBadgeIcon(String equippedBadgeIcon) {
        this.equippedBadgeIcon = equippedBadgeIcon;
    }

    public String getEquippedBadgeStyle() {
        return equippedBadgeStyle;
    }

    public void setEquippedBadgeStyle(String equippedBadgeStyle) {
        this.equippedBadgeStyle = equippedBadgeStyle;
    }

    public int getPostCount() {
        return postCount;
    }

    public void setPostCount(int postCount) {
        this.postCount = postCount;
    }

    public int getCommentCount() {
        return commentCount;
    }

    public void setCommentCount(int commentCount) {
        this.commentCount = commentCount;
    }

    // -------- 供 JSP EL 使用的便捷属性 --------

    public boolean isAdmin() {
        return "ADMIN".equals(role);
    }

    public boolean isActive() {
        return "ACTIVE".equals(status);
    }

    public boolean isCommentBanned() {
        return commentBannedUntil != null && commentBannedUntil.isAfter(LocalDateTime.now());
    }

    public String getInitial() {
        if (nickname == null || nickname.isEmpty()) {
            return "?";
        }
        int cp = nickname.codePointAt(0);
        return new String(Character.toChars(cp)).toUpperCase();
    }

    public String getAvatarTone() {
        return "tone-" + (int) (Math.floorMod(id, 6L) + 1);
    }

    public String getLevelLabel() {
        return "Lv." + Math.max(1, 1 + points / 100);
    }
}
