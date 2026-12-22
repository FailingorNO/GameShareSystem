package com.gameshare.entity;

import java.time.LocalDateTime;

public class ModerationLog {
    private long id;
    private long adminId;
    private String targetType;
    private long targetId;
    private String action;
    private String detail;
    private LocalDateTime createdAt;
    private String adminNickname;

    public long getId() {
        return id;
    }

    public void setId(long id) {
        this.id = id;
    }

    public long getAdminId() {
        return adminId;
    }

    public void setAdminId(long adminId) {
        this.adminId = adminId;
    }

    public String getTargetType() {
        return targetType;
    }

    public void setTargetType(String targetType) {
        this.targetType = targetType;
    }

    public long getTargetId() {
        return targetId;
    }

    public void setTargetId(long targetId) {
        this.targetId = targetId;
    }

    public String getAction() {
        return action;
    }

    public void setAction(String action) {
        this.action = action;
    }

    public String getDetail() {
        return detail;
    }

    public void setDetail(String detail) {
        this.detail = detail;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(LocalDateTime createdAt) {
        this.createdAt = createdAt;
    }

    public String getAdminNickname() {
        return adminNickname;
    }

    public void setAdminNickname(String adminNickname) {
        this.adminNickname = adminNickname;
    }

    public String getActionLabel() {
        if (action == null) {
            return "";
        }
        switch (action) {
            case "APPROVE_POST":
                return "通过帖子";
            case "REJECT_POST":
                return "驳回帖子";
            case "REPORT_DEDUCT":
                return "举报成立·扣分";
            case "REPORT_BAN":
                return "举报成立·禁评";
            case "REPORT_DISMISS":
                return "举报不成立";
            case "DISABLE_USER":
                return "停用账号";
            case "ENABLE_USER":
                return "恢复账号";
            case "BAN_COMMENT":
                return "封禁评论权限";
            case "UNBAN_COMMENT":
                return "解除评论封禁";
            case "SEND_NOTICE":
                return "发送系统通知";
            default:
                return action;
        }
    }
}
