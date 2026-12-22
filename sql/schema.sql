-- ============================================================
-- 游戏社区交流系统（GameShare）数据库结构
-- 适用：MySQL 8.0+ / InnoDB / utf8mb4
-- 注意：本脚本会重建 game_share 数据库，请勿在生产数据上直接执行。
-- 用法：mysql --default-character-set=utf8mb4 -uroot -p < sql/schema.sql
-- ============================================================

SET NAMES utf8mb4;
SET time_zone = '+08:00';

DROP DATABASE IF EXISTS `game_share`;
CREATE DATABASE `game_share`
    DEFAULT CHARACTER SET utf8mb4
    DEFAULT COLLATE utf8mb4_unicode_ci;
USE `game_share`;

-- ------------------------------------------------------------
-- 1. 用户表
-- ------------------------------------------------------------
CREATE TABLE `users` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '用户主键',
    `username` VARCHAR(20) NOT NULL COMMENT '登录用户名（3-20 位字母/数字/下划线）',
    `nickname` VARCHAR(24) NOT NULL COMMENT '社区展示昵称',
    `email` VARCHAR(120) NOT NULL COMMENT '邮箱',
    `password_hash` VARCHAR(255) NOT NULL COMMENT 'PBKDF2-HMAC-SHA256 密码摘要',
    `role` ENUM('USER','ADMIN') NOT NULL DEFAULT 'USER' COMMENT '角色：普通用户 / 管理员',
    `avatar_url` VARCHAR(255) NULL COMMENT '头像访问路径',
    `bio` VARCHAR(300) NOT NULL DEFAULT '' COMMENT '个人简介',
    `points` INT NOT NULL DEFAULT 0 COMMENT '当前积分余额（与积分流水保持一致）',
    `status` ENUM('ACTIVE','DISABLED') NOT NULL DEFAULT 'ACTIVE' COMMENT '账号状态',
    `comment_banned_until` DATETIME NULL COMMENT '评论权限封禁截止时间，NULL 表示正常',
    `first_login_rewarded` TINYINT(1) NOT NULL DEFAULT 0 COMMENT '是否已发放首次登录奖励',
    `token_version` INT NOT NULL DEFAULT 1 COMMENT '会话版本号，重置密码后自增使旧会话失效',
    `login_count` INT NOT NULL DEFAULT 0 COMMENT '累计登录次数',
    `last_login_at` DATETIME NULL COMMENT '最近登录时间',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_users_username` (`username`),
    UNIQUE KEY `uk_users_email` (`email`),
    KEY `idx_users_role_status` (`role`, `status`),
    KEY `idx_users_points` (`points`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户表';

-- ------------------------------------------------------------
-- 2. 用户关注关系表
-- ------------------------------------------------------------
CREATE TABLE `user_follows` (
    `follower_id` BIGINT NOT NULL COMMENT '关注者',
    `followee_id` BIGINT NOT NULL COMMENT '被关注者',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`follower_id`, `followee_id`),
    KEY `idx_follows_followee` (`followee_id`, `created_at`),
    CONSTRAINT `fk_follows_follower` FOREIGN KEY (`follower_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_follows_followee` FOREIGN KEY (`followee_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户关注关系表';

-- ------------------------------------------------------------
-- 3. 帖子分类表
-- ------------------------------------------------------------
CREATE TABLE `post_categories` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `name` VARCHAR(30) NOT NULL COMMENT '分类名称',
    `slug` VARCHAR(40) NOT NULL COMMENT 'URL 友好的英文标识',
    `icon` VARCHAR(16) NOT NULL DEFAULT '🎮' COMMENT '分类图标（emoji）',
    `description` VARCHAR(120) NOT NULL DEFAULT '' COMMENT '分类说明',
    `color` VARCHAR(20) NOT NULL DEFAULT 'violet' COMMENT '前端主题色键',
    `sort_order` INT NOT NULL DEFAULT 0,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_categories_name` (`name`),
    UNIQUE KEY `uk_categories_slug` (`slug`),
    KEY `idx_categories_sort` (`sort_order`, `id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='帖子分类表';

-- ------------------------------------------------------------
-- 4. 标签表与帖子-标签关联表
-- ------------------------------------------------------------
CREATE TABLE `tags` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `name` VARCHAR(20) NOT NULL COMMENT '标签名称（全局唯一）',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_tags_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='帖子标签表';

-- ------------------------------------------------------------
-- 5. 帖子表
-- ------------------------------------------------------------
CREATE TABLE `posts` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `user_id` BIGINT NOT NULL COMMENT '作者',
    `category_id` BIGINT NOT NULL COMMENT '分类',
    `title` VARCHAR(80) NOT NULL,
    `content` MEDIUMTEXT NOT NULL COMMENT '正文（纯文本，展示时转义并保留换行）',
    `status` ENUM('PENDING','APPROVED','REJECTED') NOT NULL DEFAULT 'PENDING' COMMENT '审核状态',
    `reject_reason` VARCHAR(300) NULL COMMENT '驳回原因',
    `like_count` INT NOT NULL DEFAULT 0,
    `favorite_count` INT NOT NULL DEFAULT 0,
    `comment_count` INT NOT NULL DEFAULT 0 COMMENT '当前可见评论总数（含回复）',
    `view_count` INT NOT NULL DEFAULT 0,
    `reviewed_by` BIGINT NULL COMMENT '审核管理员',
    `reviewed_at` DATETIME NULL,
    `deleted_at` DATETIME NULL COMMENT '软删除时间',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_posts_public` (`status`, `deleted_at`, `created_at`),
    KEY `idx_posts_user` (`user_id`, `status`, `created_at`),
    KEY `idx_posts_category` (`category_id`, `status`, `deleted_at`),
    KEY `idx_posts_reviewer` (`reviewed_by`),
    CONSTRAINT `fk_posts_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT,
    CONSTRAINT `fk_posts_category` FOREIGN KEY (`category_id`) REFERENCES `post_categories` (`id`) ON DELETE RESTRICT,
    CONSTRAINT `fk_posts_reviewer` FOREIGN KEY (`reviewed_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='帖子表';

CREATE TABLE `post_images` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `post_id` BIGINT NOT NULL,
    `image_url` VARCHAR(255) NOT NULL COMMENT '站内图片访问路径',
    `sort_order` SMALLINT NOT NULL DEFAULT 0,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_post_images_post` (`post_id`, `sort_order`),
    CONSTRAINT `fk_post_images_post` FOREIGN KEY (`post_id`) REFERENCES `posts` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='帖子图片表（一对多）';

CREATE TABLE `post_tags` (
    `post_id` BIGINT NOT NULL,
    `tag_id` BIGINT NOT NULL,
    PRIMARY KEY (`post_id`, `tag_id`),
    KEY `idx_post_tags_tag` (`tag_id`),
    CONSTRAINT `fk_post_tags_post` FOREIGN KEY (`post_id`) REFERENCES `posts` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_post_tags_tag` FOREIGN KEY (`tag_id`) REFERENCES `tags` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='帖子-标签多对多关联表';

-- ------------------------------------------------------------
-- 6. 帖子点赞 / 收藏
-- ------------------------------------------------------------
CREATE TABLE `post_likes` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `post_id` BIGINT NOT NULL,
    `user_id` BIGINT NOT NULL,
    `active` TINYINT(1) NOT NULL DEFAULT 1 COMMENT '是否处于点赞状态；保留历史行用于防重复刷分',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '首次点赞时间',
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_post_likes_post_user` (`post_id`, `user_id`),
    KEY `idx_post_likes_user` (`user_id`, `active`),
    CONSTRAINT `fk_post_likes_post` FOREIGN KEY (`post_id`) REFERENCES `posts` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_post_likes_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='帖子点赞表';

CREATE TABLE `post_favorites` (
    `user_id` BIGINT NOT NULL,
    `post_id` BIGINT NOT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`user_id`, `post_id`),
    KEY `idx_post_favorites_post` (`post_id`),
    CONSTRAINT `fk_post_favorites_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_post_favorites_post` FOREIGN KEY (`post_id`) REFERENCES `posts` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='帖子收藏表';

-- ------------------------------------------------------------
-- 7. 评论（支持楼中楼：root_id 顶层楼，parent_id 直接父评论）
-- ------------------------------------------------------------
CREATE TABLE `comments` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `post_id` BIGINT NOT NULL,
    `user_id` BIGINT NOT NULL COMMENT '评论作者',
    `root_id` BIGINT NULL COMMENT '所属顶层评论；顶层评论为 NULL',
    `parent_id` BIGINT NULL COMMENT '直接回复的评论；顶层评论为 NULL',
    `reply_to_user_id` BIGINT NULL COMMENT '被回复的用户（用于展示“回复 @昵称”）',
    `content` VARCHAR(500) NOT NULL,
    `like_count` INT NOT NULL DEFAULT 0,
    `status` ENUM('VISIBLE','REMOVED') NOT NULL DEFAULT 'VISIBLE' COMMENT '审核处置后移除为 REMOVED',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_comments_post` (`post_id`, `root_id`, `status`, `created_at`),
    KEY `idx_comments_user` (`user_id`, `created_at`),
    KEY `idx_comments_root` (`root_id`),
    KEY `idx_comments_parent` (`parent_id`),
    KEY `idx_comments_reply_to` (`reply_to_user_id`),
    CONSTRAINT `fk_comments_post` FOREIGN KEY (`post_id`) REFERENCES `posts` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_comments_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT,
    CONSTRAINT `fk_comments_root` FOREIGN KEY (`root_id`) REFERENCES `comments` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_comments_parent` FOREIGN KEY (`parent_id`) REFERENCES `comments` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_comments_reply_to` FOREIGN KEY (`reply_to_user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='评论表（楼中楼通过 root_id / parent_id 实现）';

CREATE TABLE `comment_likes` (
    `comment_id` BIGINT NOT NULL,
    `user_id` BIGINT NOT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`comment_id`, `user_id`),
    KEY `idx_comment_likes_user` (`user_id`),
    CONSTRAINT `fk_comment_likes_comment` FOREIGN KEY (`comment_id`) REFERENCES `comments` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_comment_likes_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='评论点赞表';

-- ------------------------------------------------------------
-- 8. 评论举报表：同一用户对同一评论只能举报一次
-- ------------------------------------------------------------
CREATE TABLE `comment_reports` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `comment_id` BIGINT NOT NULL,
    `reporter_id` BIGINT NOT NULL,
    `reason_code` ENUM('SPAM','ABUSE','ILLEGAL','SPOILER','OTHER') NOT NULL COMMENT '举报原因',
    `detail` VARCHAR(300) NOT NULL DEFAULT '' COMMENT '补充说明',
    `status` ENUM('PENDING','UPHELD','DISMISSED') NOT NULL DEFAULT 'PENDING',
    `handled_by` BIGINT NULL,
    `handled_at` DATETIME NULL,
    `resolution_note` VARCHAR(300) NULL COMMENT '管理员处理意见',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_reports_comment_reporter` (`comment_id`, `reporter_id`),
    KEY `idx_reports_status` (`status`, `created_at`),
    KEY `idx_reports_reporter` (`reporter_id`),
    KEY `idx_reports_handler` (`handled_by`),
    CONSTRAINT `fk_reports_comment` FOREIGN KEY (`comment_id`) REFERENCES `comments` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_reports_reporter` FOREIGN KEY (`reporter_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT,
    CONSTRAINT `fk_reports_handler` FOREIGN KEY (`handled_by`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='评论举报表';

-- ------------------------------------------------------------
-- 9. 积分规则 / 积分流水 / 每日签到
-- ------------------------------------------------------------
CREATE TABLE `points_rules` (
    `code` VARCHAR(32) NOT NULL COMMENT '规则编码，也是积分流水的 source',
    `name` VARCHAR(40) NOT NULL,
    `points` INT NOT NULL COMMENT '单次奖励积分',
    `daily_limit` INT NULL COMMENT '每日最多获得奖励的次数，NULL 表示不限次',
    `enabled` TINYINT(1) NOT NULL DEFAULT 1,
    `description` VARCHAR(200) NOT NULL DEFAULT '',
    `sort_order` INT NOT NULL DEFAULT 0,
    PRIMARY KEY (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='积分获取规则表';

CREATE TABLE `point_ledgers` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `user_id` BIGINT NOT NULL,
    `change_amount` INT NOT NULL COMMENT '正数为获得，负数为扣减',
    `balance_after` INT NOT NULL COMMENT '本次变动后的余额',
    `source` VARCHAR(32) NOT NULL COMMENT '来源编码，如 REGISTER_LOGIN / MALL_REDEEM / REPORT_PENALTY',
    `source_label` VARCHAR(40) NOT NULL COMMENT '来源中文名快照',
    `biz_type` VARCHAR(32) NULL COMMENT '业务类型',
    `biz_id` VARCHAR(64) NULL COMMENT '业务主键',
    `description` VARCHAR(255) NOT NULL,
    `idempotency_key` VARCHAR(128) NOT NULL COMMENT '幂等键，防止同一行为重复发分/扣分',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_ledgers_idempotency` (`idempotency_key`),
    KEY `idx_ledgers_user_time` (`user_id`, `created_at`),
    KEY `idx_ledgers_user_source` (`user_id`, `source`, `created_at`),
    CONSTRAINT `fk_ledgers_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='积分流水表（所有积分变动的不可变账本）';

CREATE TABLE `daily_checkins` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `user_id` BIGINT NOT NULL,
    `checkin_date` DATE NOT NULL,
    `points` INT NOT NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_checkins_user_date` (`user_id`, `checkin_date`),
    KEY `idx_checkins_date` (`checkin_date`),
    CONSTRAINT `fk_checkins_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='每日签到表';

-- ------------------------------------------------------------
-- 10. 积分商城：商品、兑换订单、用户装扮
-- ------------------------------------------------------------
CREATE TABLE `products` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `name` VARCHAR(60) NOT NULL,
    `type` ENUM('TITLE','BADGE') NOT NULL COMMENT 'TITLE=称号，BADGE=勋章',
    `description` VARCHAR(255) NOT NULL,
    `price` INT NOT NULL COMMENT '兑换所需积分',
    `icon` VARCHAR(16) NOT NULL DEFAULT '✦' COMMENT '展示图标',
    `style_key` VARCHAR(20) NOT NULL DEFAULT 'violet' COMMENT '前端样式键',
    `stock` INT NOT NULL DEFAULT 0 COMMENT '剩余库存',
    `status` ENUM('ON_SALE','OFF_SHELF') NOT NULL DEFAULT 'ON_SALE',
    `sort_order` INT NOT NULL DEFAULT 0,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_products_sale` (`type`, `status`, `sort_order`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='积分商城虚拟商品表';

CREATE TABLE `mall_orders` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `order_no` VARCHAR(32) NOT NULL COMMENT '兑换订单号',
    `user_id` BIGINT NOT NULL,
    `product_id` BIGINT NOT NULL,
    `product_name` VARCHAR(60) NOT NULL COMMENT '商品名称快照',
    `product_type` ENUM('TITLE','BADGE') NOT NULL COMMENT '商品类型快照',
    `unit_price` INT NOT NULL COMMENT '兑换时单价快照',
    `quantity` INT NOT NULL DEFAULT 1,
    `total_points` INT NOT NULL COMMENT '订单消耗积分',
    `status` ENUM('COMPLETED','CANCELLED') NOT NULL DEFAULT 'COMPLETED',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_orders_order_no` (`order_no`),
    KEY `idx_orders_user_time` (`user_id`, `created_at`),
    KEY `idx_orders_product` (`product_id`),
    CONSTRAINT `fk_orders_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT,
    CONSTRAINT `fk_orders_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='积分商城兑换订单表';

CREATE TABLE `user_decorations` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `user_id` BIGINT NOT NULL,
    `product_id` BIGINT NOT NULL,
    `order_id` BIGINT NOT NULL,
    `is_equipped` TINYINT(1) NOT NULL DEFAULT 0 COMMENT '同一用户同类型装扮同时只启用一个',
    `acquired_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `equipped_at` DATETIME NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_decorations_user_product` (`user_id`, `product_id`),
    KEY `idx_user_decorations_user_equipped` (`user_id`, `is_equipped`),
    KEY `idx_user_decorations_order` (`order_id`),
    CONSTRAINT `fk_user_decorations_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_user_decorations_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE RESTRICT,
    CONSTRAINT `fk_user_decorations_order` FOREIGN KEY (`order_id`) REFERENCES `mall_orders` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户已拥有的虚拟装扮表';

-- ------------------------------------------------------------
-- 11. 通知表：SYSTEM 平台/审核通知，INTERACTION 互动通知
-- ------------------------------------------------------------
CREATE TABLE `notifications` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `user_id` BIGINT NOT NULL COMMENT '接收者',
    `actor_id` BIGINT NULL COMMENT '触发互动的用户，系统通知为 NULL',
    `category` ENUM('SYSTEM','INTERACTION') NOT NULL,
    `type` VARCHAR(32) NOT NULL COMMENT 'POST_LIKED / POST_COMMENT / COMMENT_REPLY / NEW_FOLLOWER / POST_APPROVED / POST_REJECTED / REPORT_RESULT / PLATFORM_NOTICE 等',
    `title` VARCHAR(100) NOT NULL,
    `content` VARCHAR(500) NOT NULL,
    `link_url` VARCHAR(255) NULL COMMENT '站内相对链接',
    `biz_type` VARCHAR(32) NULL,
    `biz_id` VARCHAR(64) NULL,
    `is_read` TINYINT(1) NOT NULL DEFAULT 0,
    `read_at` DATETIME NULL,
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_notifications_user_read` (`user_id`, `is_read`, `created_at`),
    KEY `idx_notifications_user_category` (`user_id`, `category`, `created_at`),
    KEY `idx_notifications_actor` (`actor_id`),
    CONSTRAINT `fk_notifications_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_notifications_actor` FOREIGN KEY (`actor_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户通知表';

-- ------------------------------------------------------------
-- 12. 审核操作日志
-- ------------------------------------------------------------
CREATE TABLE `moderation_logs` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `admin_id` BIGINT NOT NULL,
    `target_type` ENUM('POST','COMMENT','USER','NOTICE') NOT NULL,
    `target_id` BIGINT NOT NULL,
    `action` VARCHAR(32) NOT NULL COMMENT 'APPROVE_POST / REJECT_POST / REPORT_DEDUCT / REPORT_BAN / REPORT_DISMISS / DISABLE_USER 等',
    `detail` VARCHAR(500) NOT NULL DEFAULT '',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_modlogs_target` (`target_type`, `target_id`),
    KEY `idx_modlogs_admin_time` (`admin_id`, `created_at`),
    CONSTRAINT `fk_modlogs_admin` FOREIGN KEY (`admin_id`) REFERENCES `users` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='管理员审核与账号处置日志';

