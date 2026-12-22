# 游戏社区交流系统数据库设计

> 数据库：`game_share` · MySQL 8.0+ · InnoDB · `utf8mb4` / `utf8mb4_unicode_ci` · 业务时区 `Asia/Shanghai`
>
> 对应实现：[sql/schema.sql](../sql/schema.sql)、[sql/seed.sql](../sql/seed.sql)、[scripts/generate_seed.py](../scripts/generate_seed.py)

## 1. 设计概览

系统围绕“用户—内容—互动—积分—装扮—通知—审核”七个核心域设计，共 **20 张表**：

| 域 | 表 | 数量 |
| --- | --- | ---: |
| 用户与关系 | `users`、`user_follows` | 2 |
| 社区内容 | `post_categories`、`tags`、`posts`、`post_images`、`post_tags` | 5 |
| 内容互动 | `post_likes`、`post_favorites`、`comments`、`comment_likes`、`comment_reports` | 5 |
| 积分体系 | `points_rules`、`point_ledgers`、`daily_checkins` | 3 |
| 积分商城 | `products`、`mall_orders`、`user_decorations` | 3 |
| 通知与审核 | `notifications`、`moderation_logs` | 2 |

### 设计约定

- **主键**：业务表统一使用 `BIGINT AUTO_INCREMENT`；纯关联表使用复合主键（如 `post_tags`、`post_likes` 的唯一约束）。
- **金额/积分**：使用 `INT`；余额不允许为负（业务层校验 + 用户行锁），违规扣分余额不足时扣至 0。`point_ledgers.change_amount` 可为负。
- **时间**：全部使用 `DATETIME`，默认值为 `CURRENT_TIMESTAMP`；连接会话统一 `SET time_zone = '+08:00'`，与 JDBC `serverTimezone=Asia/Shanghai` 保持一致。
- **字符集**：库、表、连接全部 `utf8mb4`，可直接存储中文、Emoji（分类图标与商品图标使用 Emoji/符号）。
- **外键**：强关联使用 InnoDB 外键，按业务语义选择 `CASCADE`、`RESTRICT` 或 `SET NULL`；删除帖子、评论主要采用软删除或状态字段，不物理删除历史。
- **状态字段**：状态用 `ENUM` 约束取值范围，业务层在状态变更前通过行锁确认合法流转。
- **不可变账本**：`point_ledgers` 只追加不修改；`moderation_logs` 只追加不修改；`mall_orders` 保存商品名称、类型、单价等下单时快照。
- **幂等**：所有会发放/扣减积分的行为都有唯一幂等键，避免重复请求造成重复发分或重复扣分。
- **演示数据**：[scripts/generate_seed.py](../scripts/generate_seed.py) 模拟积分账本并校验余额一致性；演示账号密码使用同样的 PBKDF2-HMAC-SHA256 格式。

## 2. ER 图

```mermaid
erDiagram
    USERS ||--o{ USER_FOLLOWS : "follower"
    USERS ||--o{ USER_FOLLOWS : "followee"
    USERS ||--o{ POSTS : "writes"
    USERS |o--o{ POSTS : "reviews"
    POST_CATEGORIES ||--o{ POSTS : "classifies"
    POSTS ||--o{ POST_IMAGES : "contains"
    POSTS ||--o{ POST_TAGS : "has"
    TAGS ||--o{ POST_TAGS : "tagged"
    POSTS ||--o{ POST_LIKES : "receives"
    USERS ||--o{ POST_LIKES : "gives"
    POSTS ||--o{ POST_FAVORITES : "receives"
    USERS ||--o{ POST_FAVORITES : "marks"
    POSTS ||--o{ COMMENTS : "has"
    USERS ||--o{ COMMENTS : "writes"
    COMMENTS ||--o{ COMMENTS : "root / replies"
    COMMENTS ||--o{ COMMENTS : "direct parent"
    USERS |o--o{ COMMENTS : "reply_to"
    COMMENTS ||--o{ COMMENT_LIKES : "receives"
    USERS ||--o{ COMMENT_LIKES : "gives"
    COMMENTS ||--o{ COMMENT_REPORTS : "reported in"
    USERS ||--o{ COMMENT_REPORTS : "reporter"
    USERS |o--o{ COMMENT_REPORTS : "handled_by"
    USERS ||--o{ POINT_LEDGERS : "owns"
    USERS ||--o{ DAILY_CHECKINS : "checks in"
    USERS ||--o{ MALL_ORDERS : "places"
    PRODUCTS ||--o{ MALL_ORDERS : "purchased as"
    PRODUCTS ||--o{ USER_DECORATIONS : "awarded as"
    MALL_ORDERS ||--|| USER_DECORATIONS : "grants"
    USERS ||--o{ USER_DECORATIONS : "owns"
    USERS ||--o{ NOTIFICATIONS : "receives"
    USERS |o--o{ NOTIFICATIONS : "actor"
    USERS ||--o{ MODERATION_LOGS : "admin performs"
```

> `points_rules` 是独立规则字典表，不被积分流水外键引用（流水保留 `source` 与 `source_label` 快照，规则停用或改名不影响历史账本）。

## 3. 表结构数据字典

> 约束缩写：`PK` 主键、`FK` 外键、`UK` 唯一键、`NN` NOT NULL、`AI` AUTO_INCREMENT。完整 DDL 见 [sql/schema.sql](../sql/schema.sql)。

### 3.1 `users` — 用户表

| 字段 | 类型 | 约束/默认 | 说明 |
| --- | --- | --- | --- |
| `id` | BIGINT | PK, AI | 用户 ID |
| `username` | VARCHAR(20) | NN, UK | 登录用户名，3-20 位字母/数字/下划线（业务校验） |
| `nickname` | VARCHAR(24) | NN | 社区展示昵称，可修改 |
| `email` | VARCHAR(120) | NN, UK | 邮箱，登录与账号安全使用，不公开展示 |
| `password_hash` | VARCHAR(255) | NN | `pbkdf2$120000$saltBase64$hashBase64` |
| `role` | ENUM('USER','ADMIN') | NN, DEFAULT 'USER' | 普通用户 / 管理员 |
| `avatar_url` | VARCHAR(255) | NULL | 头像访问路径 `/uploads/avatars/...` |
| `bio` | VARCHAR(300) | NN, DEFAULT '' | 个人简介 |
| `points` | INT | NN, DEFAULT 0 | 当前积分余额（冗余余额，与流水最终余额一致） |
| `status` | ENUM('ACTIVE','DISABLED') | NN, DEFAULT 'ACTIVE' | 账号状态 |
| `comment_banned_until` | DATETIME | NULL | 评论权限封禁截止时间；NULL 或已过期表示可评论 |
| `first_login_rewarded` | TINYINT(1) | NN, DEFAULT 0 | 是否已发放首次登录奖励 |
| `token_version` | INT | NN, DEFAULT 1 | 会话版本；停用/重置密码时 +1，使旧会话失效 |
| `login_count` | INT | NN, DEFAULT 0 | 累计登录次数 |
| `last_login_at` | DATETIME | NULL | 最近登录时间 |
| `created_at` | DATETIME | NN, DEFAULT CURRENT_TIMESTAMP | 注册时间 |
| `updated_at` | DATETIME | NN, DEFAULT CURRENT_TIMESTAMP ON UPDATE | 更新时间 |

索引：`idx_users_role_status(role,status)`、`idx_users_points(points)`。

### 3.2 `user_follows` — 用户关注关系表

| 字段 | 类型 | 约束/默认 | 说明 |
| --- | --- | --- | --- |
| `follower_id` | BIGINT | PK, FK→users.id (CASCADE) | 关注者 |
| `followee_id` | BIGINT | PK, FK→users.id (CASCADE) | 被关注者 |
| `created_at` | DATETIME | NN, DEFAULT CURRENT_TIMESTAMP | 关注时间 |

索引：`idx_follows_followee(followee_id, created_at)`。业务层禁止关注自己；`INSERT IGNORE` + 主键防重复关注。

### 3.3 `post_categories` — 帖子分类表

| 字段 | 类型 | 约束/默认 | 说明 |
| --- | --- | --- | --- |
| `id` | BIGINT | PK, AI | 分类 ID |
| `name` | VARCHAR(30) | NN, UK | 分类名称（如攻略心得） |
| `slug` | VARCHAR(40) | NN, UK | 英文标识（guides 等） |
| `icon` | VARCHAR(16) | NN, DEFAULT '🎮' | 图标（Emoji） |
| `description` | VARCHAR(120) | NN, DEFAULT '' | 分类描述 |
| `color` | VARCHAR(20) | NN, DEFAULT 'violet' | 前端主题色键（受控样式枚举） |
| `sort_order` | INT | NN, DEFAULT 0 | 排序值，越小越靠前 |
| `created_at` | DATETIME | NN, DEFAULT CURRENT_TIMESTAMP | 创建时间 |

索引：`idx_categories_sort(sort_order, id)`。

### 3.4 `tags` — 话题标签表

| 字段 | 类型 | 约束/默认 | 说明 |
| --- | --- | --- | --- |
| `id` | BIGINT | PK, AI | 标签 ID |
| `name` | VARCHAR(20) | NN, UK | 标签名（全局唯一，去空格、去重后入库） |
| `created_at` | DATETIME | NN, DEFAULT CURRENT_TIMESTAMP | 创建时间 |

### 3.5 `posts` — 帖子表

| 字段 | 类型 | 约束/默认 | 说明 |
| --- | --- | --- | --- |
| `id` | BIGINT | PK, AI | 帖子 ID |
| `user_id` | BIGINT | NN, FK→users.id (RESTRICT) | 作者 |
| `category_id` | BIGINT | NN, FK→post_categories.id (RESTRICT) | 分类 |
| `title` | VARCHAR(80) | NN | 标题，2-80 字（业务校验） |
| `content` | MEDIUMTEXT | NN | 正文纯文本，10-10000 字（业务校验）；展示时转义并保留换行 |
| `status` | ENUM('PENDING','APPROVED','REJECTED') | NN, DEFAULT 'PENDING' | 审核状态 |
| `reject_reason` | VARCHAR(300) | NULL | 驳回原因 |
| `like_count` | INT | NN, DEFAULT 0 | 有效点赞数（冗余计数） |
| `favorite_count` | INT | NN, DEFAULT 0 | 收藏数（冗余计数） |
| `comment_count` | INT | NN, DEFAULT 0 | 当前可见评论数，含楼中楼（冗余计数） |
| `view_count` | INT | NN, DEFAULT 0 | 浏览次数 |
| `reviewed_by` | BIGINT | NULL, FK→users.id (SET NULL) | 审核管理员 |
| `reviewed_at` | DATETIME | NULL | 审核时间 |
| `deleted_at` | DATETIME | NULL | 软删除时间；非 NULL 即视为已删除 |
| `created_at` | DATETIME | NN, DEFAULT CURRENT_TIMESTAMP | 发布时间 |
| `updated_at` | DATETIME | NN, DEFAULT CURRENT_TIMESTAMP ON UPDATE | 更新时间（编辑后重置审核字段时也会更新） |

索引：`idx_posts_public(status, deleted_at, created_at)`（首页/搜索列表）、`idx_posts_user(user_id, status, created_at)`（我的帖子/个人主页）、`idx_posts_category(category_id, status, deleted_at)`（分类筛选）、`idx_posts_reviewer(reviewed_by)`。

### 3.6 `post_images` — 帖子图片表（一对多）

| 字段 | 类型 | 约束/默认 | 说明 |
| --- | --- | --- | --- |
| `id` | BIGINT | PK, AI | 图片记录 ID |
| `post_id` | BIGINT | NN, FK→posts.id (CASCADE) | 所属帖子 |
| `image_url` | VARCHAR(255) | NN | 图片站内访问路径（`/uploads/posts/yyyyMM/uuid.ext`，演示数据为 `/static/img/seed/...svg`） |
| `sort_order` | SMALLINT | NN, DEFAULT 0 | 排序，0 为首图/列表封面 |
| `created_at` | DATETIME | NN, DEFAULT CURRENT_TIMESTAMP | 上传时间 |

索引：`idx_post_images_post(post_id, sort_order)`。每帖最多 6 张（业务层限制）。

### 3.7 `post_tags` — 帖子-标签关联表（多对多）

| 字段 | 类型 | 约束/默认 | 说明 |
| --- | --- | --- | --- |
| `post_id` | BIGINT | PK, FK→posts.id (CASCADE) | 帖子 |
| `tag_id` | BIGINT | PK, FK→tags.id (CASCADE) | 标签 |

索引：`idx_post_tags_tag(tag_id)`。复合主键防重复。

### 3.8 `post_likes` — 帖子点赞表

| 字段 | 类型 | 约束/默认 | 说明 |
| --- | --- | --- | --- |
| `id` | BIGINT | PK, AI | 点赞记录 ID |
| `post_id` | BIGINT | NN, FK→posts.id (CASCADE) | 帖子 |
| `user_id` | BIGINT | NN, FK→users.id (CASCADE) | 点赞用户 |
| `active` | TINYINT(1) | NN, DEFAULT 1 | 当前是否点赞；取消时置 0 并保留行用于防重复发分 |
| `created_at` | DATETIME | NN, DEFAULT CURRENT_TIMESTAMP | 首次点赞时间 |
| `updated_at` | DATETIME | NN, DEFAULT CURRENT_TIMESTAMP ON UPDATE | 最近状态变更时间 |

唯一键：`uk_post_likes_post_user(post_id, user_id)`；索引 `idx_post_likes_user(user_id, active)`。**不物理删除**：首次点赞发分一次，取消不扣回，再次点赞不再发分/通知。

### 3.9 `post_favorites` — 帖子收藏表

| 字段 | 类型 | 约束/默认 | 说明 |
| --- | --- | --- | --- |
| `user_id` | BIGINT | PK, FK→users.id (CASCADE) | 收藏用户 |
| `post_id` | BIGINT | PK, FK→posts.id (CASCADE) | 帖子 |
| `created_at` | DATETIME | NN, DEFAULT CURRENT_TIMESTAMP | 收藏时间 |

索引：`idx_post_favorites_post(post_id)`。收藏不产生积分。

### 3.10 `comments` — 评论表（楼中楼）

| 字段 | 类型 | 约束/默认 | 说明 |
| --- | --- | --- | --- |
| `id` | BIGINT | PK, AI | 评论 ID |
| `post_id` | BIGINT | NN, FK→posts.id (CASCADE) | 所属帖子 |
| `user_id` | BIGINT | NN, FK→users.id (RESTRICT) | 评论作者 |
| `root_id` | BIGINT | NULL, FK→comments.id (CASCADE) | 所属顶层评论；顶层评论为 NULL |
| `parent_id` | BIGINT | NULL, FK→comments.id (CASCADE) | 直接回复的评论；顶层为 NULL |
| `reply_to_user_id` | BIGINT | NULL, FK→users.id (SET NULL) | 被回复用户，用于展示“回复 @昵称” |
| `content` | VARCHAR(500) | NN | 评论内容，1-500 字，纯文本，展示时转义 |
| `like_count` | INT | NN, DEFAULT 0 | 评论点赞数 |
| `status` | ENUM('VISIBLE','REMOVED') | NN, DEFAULT 'VISIBLE' | 评论状态；被判定违规后为 REMOVED |
| `created_at` | DATETIME | NN, DEFAULT CURRENT_TIMESTAMP | 发表时间 |
| `updated_at` | DATETIME | NN, DEFAULT CURRENT_TIMESTAMP ON UPDATE | 更新时间 |

索引：`idx_comments_post(post_id, root_id, status, created_at)`、`idx_comments_user(user_id, created_at)`、`idx_comments_root(root_id)`、`idx_comments_parent(parent_id)`、`idx_comments_reply_to(reply_to_user_id)`。

**楼中楼语义**：

- 顶层评论：`root_id = NULL, parent_id = NULL, reply_to_user_id = NULL`。
- 回复顶层评论：`root_id = 被回复顶层评论 id, parent_id = 被回复评论 id, reply_to_user_id = 被回复评论作者`。
- 回复楼中楼：`root_id = 原顶层评论 id, parent_id = 直接回复的评论 id, reply_to_user_id = 直接父评论作者`；同一 `root_id` 下的回复按时间平铺展示，并用“回复 @昵称”标注直接回复对象，形成两级展示的楼中楼。
- 顶层评论分页（每页 10 条），同一顶层评论的全部回复一并加载；被移除评论保留占位以维持楼中楼上下文。

### 3.11 `comment_likes` — 评论点赞表

| 字段 | 类型 | 约束/默认 | 说明 |
| --- | --- | --- | --- |
| `comment_id` | BIGINT | PK, FK→comments.id (CASCADE) | 评论 |
| `user_id` | BIGINT | PK, FK→users.id (CASCADE) | 点赞用户 |
| `created_at` | DATETIME | NN, DEFAULT CURRENT_TIMESTAMP | 点赞时间 |

索引：`idx_comment_likes_user(user_id)`。不可给自己的评论点赞；评论点赞不发积分。

### 3.12 `comment_reports` — 评论举报表

| 字段 | 类型 | 约束/默认 | 说明 |
| --- | --- | --- | --- |
| `id` | BIGINT | PK, AI | 举报 ID |
| `comment_id` | BIGINT | NN, FK→comments.id (CASCADE) | 被举报评论 |
| `reporter_id` | BIGINT | NN, FK→users.id (RESTRICT) | 举报人 |
| `reason_code` | ENUM('SPAM','ABUSE','ILLEGAL','SPOILER','OTHER') | NN | 举报原因：广告引流 / 人身攻击辱骂 / 违法违规 / 恶意剧透 / 其他 |
| `detail` | VARCHAR(300) | NN, DEFAULT '' | 补充说明 |
| `status` | ENUM('PENDING','UPHELD','DISMISSED') | NN, DEFAULT 'PENDING' | 待处理 / 举报成立 / 未发现不良言行 |
| `handled_by` | BIGINT | NULL, FK→users.id (SET NULL) | 处理管理员 |
| `handled_at` | DATETIME | NULL | 处理时间 |
| `resolution_note` | VARCHAR(300) | NULL | 管理员处理意见 |
| `created_at` | DATETIME | NN, DEFAULT CURRENT_TIMESTAMP | 举报时间 |

唯一键：`uk_reports_comment_reporter(comment_id, reporter_id)`（同一用户对同一评论仅可举报一次）；索引 `idx_reports_status(status, created_at)`、`idx_reports_reporter(reporter_id)`、`idx_reports_handler(handled_by)`。

### 3.13 `points_rules` — 积分获取规则表

| 字段 | 类型 | 约束/默认 | 说明 |
| --- | --- | --- | --- |
| `code` | VARCHAR(32) | PK | 规则编码（也是流水 `source`） |
| `name` | VARCHAR(40) | NN | 规则名称 |
| `points` | INT | NN | 单次奖励积分（正数） |
| `daily_limit` | INT | NULL | 每日最多获得奖励的次数；NULL 表示不限次（仍受幂等键限制） |
| `enabled` | TINYINT(1) | NN, DEFAULT 1 | 是否启用 |
| `description` | VARCHAR(200) | NN, DEFAULT '' | 展示说明 |
| `sort_order` | INT | NN, DEFAULT 0 | 展示顺序 |

初始规则：`REGISTER_LOGIN` 100（NULL）、`DAILY_CHECKIN` 10（1）、`PUBLISH_POST` 5（5）、`LIKE_POST` 1（30）、`POST_LIKED` 2（30）。

### 3.14 `point_ledgers` — 积分流水表（不可变账本）

| 字段 | 类型 | 约束/默认 | 说明 |
| --- | --- | --- | --- |
| `id` | BIGINT | PK, AI | 流水 ID |
| `user_id` | BIGINT | NN, FK→users.id (CASCADE) | 所属用户 |
| `change_amount` | INT | NN | 变动积分：正数获得，负数扣减 |
| `balance_after` | INT | NN | 本次变动后的余额 |
| `source` | VARCHAR(32) | NN | 来源编码，如 `REGISTER_LOGIN`、`MALL_REDEEM`、`REPORT_PENALTY` |
| `source_label` | VARCHAR(40) | NN | 来源中文名快照 |
| `biz_type` | VARCHAR(32) | NULL | 业务类型：`USER` / `POST` / `COMMENT` / `ORDER` / `CHECKIN` 等 |
| `biz_id` | VARCHAR(64) | NULL | 业务主键或标识（帖子 id、订单号、评论 id 等） |
| `description` | VARCHAR(255) | NN | 流水说明 |
| `idempotency_key` | VARCHAR(128) | NN, UK | 幂等键，防重复发分/扣分 |
| `created_at` | DATETIME | NN, DEFAULT CURRENT_TIMESTAMP | 发生时间 |

索引：`idx_ledgers_user_time(user_id, created_at)`、`idx_ledgers_user_source(user_id, source, created_at)`（每日上限统计）。

### 3.15 `daily_checkins` — 每日签到表

| 字段 | 类型 | 约束/默认 | 说明 |
| --- | --- | --- | --- |
| `id` | BIGINT | PK, AI | 签到记录 ID |
| `user_id` | BIGINT | NN, FK→users.id (CASCADE) | 用户 |
| `checkin_date` | DATE | NN | 签到自然日（`Asia/Shanghai`） |
| `points` | INT | NN | 当日发放积分（快照） |
| `created_at` | DATETIME | NN, DEFAULT CURRENT_TIMESTAMP | 签到时间 |

唯一键：`uk_checkins_user_date(user_id, checkin_date)`；索引 `idx_checkins_date(checkin_date)`。

### 3.16 `products` — 积分商城虚拟商品表

| 字段 | 类型 | 约束/默认 | 说明 |
| --- | --- | --- | --- |
| `id` | BIGINT | PK, AI | 商品 ID |
| `name` | VARCHAR(60) | NN | 商品名称（称号/勋章名） |
| `type` | ENUM('TITLE','BADGE') | NN | 类型：称号 / 勋章 |
| `description` | VARCHAR(255) | NN | 商品描述 |
| `price` | INT | NN | 兑换所需积分 |
| `icon` | VARCHAR(16) | NN, DEFAULT '✦' | 展示图标（符号/Emoji） |
| `style_key` | VARCHAR(20) | NN, DEFAULT 'violet' | 前端样式键（violet/amber/cyan/mint/gold/rose 等） |
| `stock` | INT | NN, DEFAULT 0 | 剩余库存；兑换时原子扣减 |
| `status` | ENUM('ON_SALE','OFF_SHELF') | NN, DEFAULT 'ON_SALE' | 上架/下架 |
| `sort_order` | INT | NN, DEFAULT 0 | 排序 |
| `created_at` | DATETIME | NN, DEFAULT CURRENT_TIMESTAMP | 创建时间 |
| `updated_at` | DATETIME | NN, DEFAULT CURRENT_TIMESTAMP ON UPDATE | 更新时间 |

索引：`idx_products_sale(type, status, sort_order)`。

### 3.17 `mall_orders` — 兑换订单表

| 字段 | 类型 | 约束/默认 | 说明 |
| --- | --- | --- | --- |
| `id` | BIGINT | PK, AI | 订单 ID |
| `order_no` | VARCHAR(32) | NN, UK | 订单号，如 `GS` + `yyyyMMddHHmmss` + 4 位随机数 |
| `user_id` | BIGINT | NN, FK→users.id (RESTRICT) | 下单用户 |
| `product_id` | BIGINT | NN, FK→products.id (RESTRICT) | 商品 |
| `product_name` | VARCHAR(60) | NN | 商品名称快照 |
| `product_type` | ENUM('TITLE','BADGE') | NN | 商品类型快照 |
| `unit_price` | INT | NN | 下单时单价快照 |
| `quantity` | INT | NN, DEFAULT 1 | 数量（当前固定 1） |
| `total_points` | INT | NN | 订单总消耗积分 |
| `status` | ENUM('COMPLETED','CANCELLED') | NN, DEFAULT 'COMPLETED' | 订单状态（当前兑换立即完成，无退款取消入口） |
| `created_at` | DATETIME | NN, DEFAULT CURRENT_TIMESTAMP | 兑换时间 |

索引：`idx_orders_user_time(user_id, created_at)`、`idx_orders_product(product_id)`。

### 3.18 `user_decorations` — 用户拥有装扮表

| 字段 | 类型 | 约束/默认 | 说明 |
| --- | --- | --- | --- |
| `id` | BIGINT | PK, AI | 用户装扮记录 ID |
| `user_id` | BIGINT | NN, FK→users.id (CASCADE) | 拥有者 |
| `product_id` | BIGINT | NN, FK→products.id (RESTRICT) | 商品 |
| `order_id` | BIGINT | NN, FK→mall_orders.id (RESTRICT) | 来源兑换订单 |
| `is_equipped` | TINYINT(1) | NN, DEFAULT 0 | 是否启用/佩戴 |
| `acquired_at` | DATETIME | NN, DEFAULT CURRENT_TIMESTAMP | 获得时间 |
| `equipped_at` | DATETIME | NULL | 最近启用时间 |

唯一键：`uk_user_decorations_user_product(user_id, product_id)`（同一装扮不可重复拥有）；索引 `idx_user_decorations_user_equipped(user_id, is_equipped)`、`idx_user_decorations_order(order_id)`。同一用户同一类型（TITLE/BADGE）同时只启用一个：`MallService.equip` 在事务中先卸下同类型再启用目标。

### 3.19 `notifications` — 通知表

| 字段 | 类型 | 约束/默认 | 说明 |
| --- | --- | --- | --- |
| `id` | BIGINT | PK, AI | 通知 ID |
| `user_id` | BIGINT | NN, FK→users.id (CASCADE) | 接收者 |
| `actor_id` | BIGINT | NULL, FK→users.id (SET NULL) | 触发互动的用户；系统/平台/审核通知为 NULL |
| `category` | ENUM('SYSTEM','INTERACTION') | NN | 系统通知 / 互动通知 |
| `type` | VARCHAR(32) | NN | `POST_LIKED`、`POST_COMMENT`、`COMMENT_REPLY`、`NEW_FOLLOWER`、`POST_APPROVED`、`POST_REJECTED`、`REPORT_RESULT`、`PLATFORM_NOTICE`、`ACCOUNT_NOTICE` |
| `title` | VARCHAR(100) | NN | 通知标题 |
| `content` | VARCHAR(500) | NN | 通知正文 |
| `link_url` | VARCHAR(255) | NULL | 站内相对链接（如 `/post?id=1#comment-2`） |
| `biz_type` | VARCHAR(32) | NULL | 业务类型（POST/COMMENT/USER/NOTICE/ACCOUNT） |
| `biz_id` | VARCHAR(64) | NULL | 业务主键 |
| `is_read` | TINYINT(1) | NN, DEFAULT 0 | 是否已读 |
| `read_at` | DATETIME | NULL | 阅读时间 |
| `created_at` | DATETIME | NN, DEFAULT CURRENT_TIMESTAMP | 通知时间 |

索引：`idx_notifications_user_read(user_id, is_read, created_at)`（未读数/未读筛选）、`idx_notifications_user_category(user_id, category, created_at)`（分类筛选）、`idx_notifications_actor(actor_id)`。

### 3.20 `moderation_logs` — 审核与处置日志表

| 字段 | 类型 | 约束/默认 | 说明 |
| --- | --- | --- | --- |
| `id` | BIGINT | PK, AI | 日志 ID |
| `admin_id` | BIGINT | NN, FK→users.id (RESTRICT) | 操作管理员 |
| `target_type` | ENUM('POST','COMMENT','USER','NOTICE') | NN | 目标类型 |
| `target_id` | BIGINT | NN | 目标 ID（NOTICE 群发为 0，定向为目标用户 id） |
| `action` | VARCHAR(32) | NN | 操作编码：`APPROVE_POST`、`REJECT_POST`、`REPORT_DEDUCT`、`REPORT_BAN`、`REPORT_DISMISS`、`DISABLE_USER`、`ENABLE_USER`、`BAN_COMMENT`、`UNBAN_COMMENT`、`SEND_NOTICE` |
| `detail` | VARCHAR(500) | NN, DEFAULT '' | 处置说明/原因/处理意见 |
| `created_at` | DATETIME | NN, DEFAULT CURRENT_TIMESTAMP | 操作时间 |

索引：`idx_modlogs_target(target_type, target_id)`、`idx_modlogs_admin_time(admin_id, created_at)`。

## 4. 状态与枚举

### 4.1 用户

- `role`: `USER`（普通用户） / `ADMIN`（管理员）。
- `status`: `ACTIVE`（正常） / `DISABLED`（停用）。停用后登录被拒绝，已有会话被过滤器注销。
- 评论权限不单独设状态，而用 `comment_banned_until` 时间表示：`> NOW()` 时禁止发表评论/回复；过期自动恢复；管理员解除时置 NULL。

### 4.2 帖子状态机

```mermaid
stateDiagram-v2
    [*] --> PENDING: 发布
    PENDING --> APPROVED: 管理员通过
    PENDING --> REJECTED: 管理员驳回(需填原因)
    REJECTED --> PENDING: 作者编辑保存
    APPROVED --> PENDING: 作者编辑保存(重新审核)
    PENDING --> [*]: 软删除 deleted_at
    APPROVED --> [*]: 软删除 deleted_at
    REJECTED --> [*]: 软删除 deleted_at
```

- `PENDING` 待审核：仅作者与管理员可访问详情；不计入首页公共列表；不可评论/点赞/收藏。
- `APPROVED` 已通过：公开展示；可互动。
- `REJECTED` 未通过：仅作者与管理员可访问；可通过编辑重新提交。
- 删除不改 `status`，而是写入 `deleted_at`，所有公开与后台查询均过滤已删除帖子；重新提交不会恢复已删除帖子。

### 4.3 评论 / 举报 / 订单 / 商品

| 字段 | 取值 | 含义 |
| --- | --- | --- |
| `comments.status` | `VISIBLE` / `REMOVED` | 正常展示 / 因违规被管理员移除（保留占位） |
| `comment_reports.status` | `PENDING` / `UPHELD` / `DISMISSED` | 待复核 / 举报成立 / 未发现不良言行 |
| `products.type` | `TITLE` / `BADGE` | 称号 / 勋章 |
| `products.status` | `ON_SALE` / `OFF_SHELF` | 在售 / 下架 |
| `mall_orders.status` | `COMPLETED` / `CANCELLED` | 已完成（当前主流程） / 已取消（预留） |
| `notifications.category` | `SYSTEM` / `INTERACTION` | 平台/审核系统通知 / 互动通知 |

### 4.4 通知类型

- 系统类 `SYSTEM`：`PLATFORM_NOTICE`（平台公告）、`ACCOUNT_NOTICE`（账号/评论权限调整）、`POST_APPROVED`、`POST_REJECTED`、`REPORT_RESULT`（举报处理结果/违规处理通知）。
- 互动类 `INTERACTION`：`POST_LIKED`、`POST_COMMENT`、`COMMENT_REPLY`、`NEW_FOLLOWER`。

## 5. 关键业务流程、事务与幂等设计

> 所有 `Database.tx(...)` 内的工作共用同一 JDBC 连接；异常回滚，正常提交。AI = `AUTO_INCREMENT`。

### 5.1 注册与首次登录奖励

1. 注册：校验用户名/邮箱/密码 -> 事务内检查 `username`、`email` 唯一 -> 插入 `users`（`points=0`、`first_login_rewarded=0`、`role='USER'`、`status='ACTIVE'`）。
2. 登录：事务内 `SELECT ... FOR UPDATE` 按用户名/邮箱查找 -> 校验 PBKDF2 -> 检查 `ACTIVE` -> `touchLogin`。
3. 若 `first_login_rewarded=0`：调用 `PointsService.grant(..., "REGISTER_LOGIN", "REGISTER_LOGIN:{uid}", "USER", uid, ...)` 发 100 积分并写流水；置 `first_login_rewarded=1`。幂等键保证即使并发请求也最多一条。
4. 登录成功：使旧会话失效并创建新会话，保存 `loginUserId` 与 `authVersion = token_version`。

### 5.2 每日签到

- 事务：`SELECT ... FOR UPDATE` 锁用户 -> 读取 `DAILY_CHECKIN` 规则且要求启用 -> `LocalDate.now(Asia/Shanghai)` -> 检查 `daily_checkins(user_id, checkin_date)` -> 插入签到行 -> 余额 +10、更新 `users.points` -> 写流水 `change_amount=+10, balance_after=after, source='DAILY_CHECKIN', idempotency_key='DAILY_CHECKIN:{uid}:{date}'`。
- 唯一键 + 行锁 + 幂等键共同防止重复签到/重复发分。

### 5.3 发帖、编辑、删除

| 操作 | 事务内步骤 | 积分 |
| --- | --- | --- |
| 发布 | 校验分类存在 -> 插入 `posts`（`PENDING`）-> 插入 `post_images`（按顺序）-> 去重/新增 `tags` 并重建 `post_tags` -> 发 `PUBLISH_POST`（幂等键 `PUBLISH_POST:{postId}`，每日上限 5） | +5（上限内） |
| 编辑 | 锁帖子 -> 校验作者本人且未删除 -> 重建图片（保留提交的已有图片 id + 新上传图片，≤6 张）-> 重建标签 -> 更新标题/正文/分类，置 `PENDING`、清空驳回原因与审核字段 | 不发放、不扣回 |
| 删除 | 锁帖子 -> 校验作者本人且未删除 -> `deleted_at=NOW()` | 不扣回 |
| 审核 | 锁帖子 -> 仅 `PENDING` 可处理 -> `APPROVED` 或 `REJECTED`（需原因）-> 写 `moderation_logs` -> 写作者系统通知 | 不发放/不扣回 |

### 5.4 帖子点赞（幂等防刷核心）

事务步骤：

1. 锁定帖子行，要求 `APPROVED` 且未删除；不能给自己的帖子点赞。
2. 读取 `post_likes(post_id,user_id)` 状态：
   - **无记录**：插入 `active=1`，`like_count + 1`；调用 `PointsService.grant` 给点赞人 `LIKE_POST`（幂等键 `LIKE_POST:{uid}:{postId}`）；给作者 `POST_LIKED`（幂等键 `POST_LIKED:{authorId}:{postId}:{likerId}`）；插入作者互动通知。
   - **已点赞 (`active=1`)**：更新 `active=0`，`like_count - 1`；不写积分流水、不撤回历史通知。
   - **历史取消 (`active=0`)**：更新 `active=1`，`like_count + 1`；不再发分、不再重复通知。
3. 点赞人自己的奖励和作者奖励分别受各自的每日上限（30 次）限制，达上限仅不发分，不影响点赞关系与计数。

### 5.5 收藏、评论与楼中楼

- 收藏：事务内锁帖子 -> 存在则删除并 `favorite_count-1`，否则 `INSERT IGNORE` 并在实际插入时 `+1`；无积分。
- 评论：事务内校验作者状态与评论封禁时间 -> 锁帖子要求 `APPROVED` -> 若带 `parentId` 则锁父评论并校验属于同一帖子且未 REMOVED -> 计算 `root_id = parent.root_id ?? parent.id`、`reply_to_user_id = parent.user_id` -> 插入评论 -> `posts.comment_count + 1` -> 顶层评论通知帖子作者（`POST_COMMENT`），楼中楼回复通知直接父评论作者（`COMMENT_REPLY`）；自己回复/评论自己不通知。
- 评论分页：按顶层评论分页；回复通过 `root_id IN (...)` 批量加载。
- 评论点赞：事务内锁评论 -> 要求评论未移除且帖子仍公开 -> 不能点赞自己的评论 -> 已赞则删除并 `-1`，未赞则插入（`INSERT IGNORE` 防并发重复）并在实际插入时 `+1`。

### 5.6 举报与管理员复核

1. **举报**：事务内锁评论，校验评论未移除、非本人评论、帖子仍公开 -> 检查 `(comment_id, reporter_id)` 唯一 -> 插入 `comment_reports`（`PENDING`）。同一用户重复举报会被拒绝；多位用户可举报同一评论。
2. **管理员处理**（`ModerationService.resolveReport`，事务）：
   - 锁评论行；锁定该评论所有 `PENDING` 举报（`SELECT ... FOR UPDATE`）；若没有待处理举报则提示已处理。
   - **`DEDUCT`**：调用 `PointsService.penalizeForReport` 锁定作者行，实际扣分 `min(设定分值, 当前余额)`，写 `REPORT_PENALTY` 流水（幂等键 `REPORT_PENALTY:COMMENT:{commentId}`）-> 将评论置 `REMOVED` 并在实际移除时 `posts.comment_count-1` -> 该评论所有待处理举报置 `UPHELD`，写 `handled_by/handled_at/resolution_note` -> 通知作者和所有举报人 -> 写 `moderation_logs(action='REPORT_DEDUCT')`。
   - **`BAN`**：锁定作者行，更新 `comment_banned_until = DATE_ADD(GREATEST(COALESCE(原截止,NOW()), NOW()), INTERVAL banDays DAY)`（若原封禁未到期则顺延）-> 评论移除并减计数 -> 举报置 `UPHELD` -> 通知作者（含截止时间）和举报人 -> 写日志 `REPORT_BAN`。
   - **`DISMISS`**：不改变评论与用户 -> 举报置 `DISMISSED` -> 通知所有举报人“未发现不良言行”（反馈意见）并告知评论作者 -> 写日志 `REPORT_DISMISS`。
3. 管理员在用户管理页也可直接封禁/解除普通用户的评论权限，写日志并发送 `ACCOUNT_NOTICE`。

### 5.7 积分商城兑换与装扮启用

1. 事务：`SELECT ... FOR UPDATE` 锁商品 -> 校验 `ON_SALE` 且库存 >0 -> 锁用户 -> 检查未拥有（`user_decorations` 唯一键）-> 检查积分足够 -> 原子扣库存（`UPDATE ... SET stock=stock-1 WHERE stock>=1`）-> 生成订单号并插入 `mall_orders` -> `PointsService.debitForRedemption` 锁用户、更新余额、写 `MALL_REDEEM` 流水（幂等键 `MALL_REDEEM:{orderNo}`）-> 插入 `user_decorations`（`is_equipped=0`）。
2. 启用：事务内确认该装扮属于当前用户 -> 将同类型其他装扮 `is_equipped=0, equipped_at=NULL` -> 当前装扮 `is_equipped=1, equipped_at=NOW()`。
3. 卸下：确认属于当前用户后 `is_equipped=0, equipped_at=NULL`。
4. 页面展示（`UserService.applyDecorations` / `ProductDao.listEquipped`）实时读取当前启用装扮，展示在导航、帖子、评论、个人主页等位置。

### 5.8 普通用户账号管理与公告

- 停用：锁普通用户 -> `status='DISABLED'`，`token_version+1`（旧会话立即失效）-> 写 `moderation_logs(DISABLE_USER)`。
- 恢复：锁普通用户 -> `status='ACTIVE'`，`token_version+1` -> 写日志 -> 发 `ACCOUNT_NOTICE`。
- 管理员账号不在可管理范围内：业务层先校验目标 `role='USER'`，否则拒绝。
- 平台通知：`ALL` 读取所有 `role='USER' AND status='ACTIVE'` 的用户，逐条插入 `notifications(category='SYSTEM', type='PLATFORM_NOTICE')`；`USER` 仅允许状态正常的普通用户；整体在一个事务内完成并写 `SEND_NOTICE` 日志。

### 5.9 幂等键汇总

| 行为 | 幂等键 | 唯一约束位置 |
| --- | --- | --- |
| 首次登录奖励 | `REGISTER_LOGIN:{userId}` | `point_ledgers.idempotency_key` |
| 每日签到 | `DAILY_CHECKIN:{userId}:{yyyy-MM-dd}` | 积分幂等键 + `daily_checkins(user_id, checkin_date)` |
| 发帖奖励 | `PUBLISH_POST:{postId}` | 积分幂等键 |
| 点赞他人 | `LIKE_POST:{userId}:{postId}` | 积分幂等键 + `post_likes` 唯一键 + 状态机 |
| 帖子被点赞 | `POST_LIKED:{authorId}:{postId}:{likerId}` | 积分幂等键 + 点赞状态机 |
| 商城兑换 | `MALL_REDEEM:{orderNo}` | 积分幂等键 + 订单号唯一键 + `user_decorations(user_id, product_id)` |
| 举报违规扣分 | `REPORT_PENALTY:COMMENT:{commentId}` | 积分幂等键 + 举报行锁 + 处理状态 |
| 用户举报同一评论 | — | `comment_reports(comment_id, reporter_id)` 唯一键 |

## 6. 冗余字段与一致性

| 冗余字段 | 维护方式 | 说明 |
| --- | --- | --- |
| `users.points` | 每次积分变动在事务内先锁用户行，再改余额并写流水 | 所有变动来源包括首次登录、签到、发帖、点赞、被点赞、商城兑换、违规扣分；余额为 0 时违规扣分实际扣 0 |
| `posts.like_count` | 点赞状态变化时在同一事务中 `GREATEST(like_count ± 1, 0)` | 取消/重新点赞同步 |
| `posts.favorite_count` | 收藏插入/删除同一事务中调整 | — |
| `posts.comment_count` | 新增可见评论 `+1`；管理员移除可见评论 `-1` | 删除评论的实际行数为 0 时不重复减 |
| `comments.like_count` | 评论点赞插入/删除同一事务中调整 | — |
| `users.first_login_rewarded` | 首次登录发分事务中置 1 | 标记与流水幂等键双保险 |
| `product.stock` | 兑换事务内条件更新扣减 | 不允许超卖 |

**一致性校验 SQL 示例**（演示数据也通过生成器断言）：

```sql
-- 每个用户当前积分 = 其最后一条流水的 balance_after
SELECT u.id, u.username, u.points, l.balance_after
FROM users u
JOIN point_ledgers l ON l.id = (
  SELECT MAX(id) FROM point_ledgers WHERE user_id = u.id
);

-- 每个用户积分余额 = 其全部流水变动之和
SELECT u.id, u.points, SUM(l.change_amount) AS ledger_sum
FROM users u JOIN point_ledgers l ON l.user_id = u.id
GROUP BY u.id, u.points
HAVING u.points <> ledger_sum;
```

## 7. 索引与查询设计说明

- 公开帖子列表/搜索：`status='APPROVED' AND deleted_at IS NULL`，按 `created_at DESC` 或热度表达式排序，配合 `idx_posts_public`。
- 关键词搜索：`p.title LIKE ? OR p.content LIKE ? OR EXISTS(post_tags + tags LIKE ?)`；标签过滤通过 `tags.name` 唯一索引和 `post_tags` 主键/标签索引完成。LIKE 关键词转义 `%`、`_`、`\\`，避免通配符注入语义。
- 我的帖子按作者+状态筛选：`idx_posts_user(user_id, status, created_at)`。
- 后台审核队列按状态+创建时间：`idx_posts_public` 可复用；审核人外键索引避免外键检查全表扫描。
- 通知未读数/未读筛选/分类筛选：覆盖两类列表查询与 `COUNT(*) WHERE user_id=? AND is_read=0`。
- 积分每日上限统计：`idx_ledgers_user_source(user_id, source, created_at)` 支持按当日范围计数。
- 评论列表：`idx_comments_post(post_id, root_id, status, created_at)` 支持顶层分页与回复批量加载；自引用外键列均单独或前缀建有索引。
- 外键列均建有对应索引（InnoDB 创建外键时也会要求），避免更新/删除父表时锁范围过大。

## 8. 演示数据概览

重置后 `game_share` 的初始体量：

| 表 | 行数 | 说明 |
| --- | ---: | --- |
| `users` | 7 | 1 管理员 + 6 普通用户（其中 1 个已停用） |
| `post_categories` | 6 | 攻略心得、游戏评测、开黑交友、硬件外设、同人创作、闲聊杂谈 |
| `tags` | 21 | 由 9 篇演示帖子使用的标签去重得到 |
| `posts` | 9 | 6 篇已通过 + 2 篇待审核 + 1 篇已驳回 |
| `post_images` | 9 | 项目内置 SVG 演示配图 |
| `comments` | 12 | 含楼中楼回复与 1 条已移除评论 |
| `comment_reports` | 3 | 2 条待处理（评论 #11）+ 1 条已成立（评论 #12） |
| `post_likes` | 20 | 覆盖 6 篇公开帖子，全部为 `active=1` |
| `post_favorites` | 11 | — |
| `user_follows` | 6 | — |
| `points_rules` | 5 | 5 条积分规则 |
| `point_ledgers` | 81 | 覆盖所有积分来源类型，余额与 `users.points` 一致 |
| `daily_checkins` | 18 | 各演示用户近几日的签到记录 |
| `products` | 8 | 4 个称号 + 4 个勋章，初始库存 500（已按订单扣减） |
| `mall_orders` | 5 | 演示兑换订单 |
| `user_decorations` | 5 | 与订单一一对应，均已启用 |
| `notifications` | 58 | 系统通知 20 条 + 互动通知 38 条 |
| `moderation_logs` | 9 | 演示审核/处置记录 |

> 上述统计可通过 `SELECT COUNT(*)` 在各表复核；`scripts/init-db.ps1` 可随时重建演示状态。

## 9. 扩展建议

- 需要找回密码时：新增 `password_reset_tokens` 表（token 摘要、用户、过期时间、使用时间）并接入邮件/短信服务；当前实现为登录后凭当前密码重置。
- 需要审核图片时：可为 `post_images` 增加 `audit_status`，在帖子审核时一并展示图片缩略图；当前帖子审核包含配图预览。
- 需要商品/分类管理时：直接对 `products`、`post_categories` 增加后台 CRUD 页面；表结构已支持上下架与排序。
- 高并发场景下可将积分流水按时间归档/分区，或为 `notifications` 按月归档；本课程项目数据量无需分区。
- `points_rules.daily_limit` 若调整为 0 或负数，业务层 `count >= limit` 会立即达到上限；建议在后台规则维护时限制为 NULL 或正整数（当前通过 SQL 脚本维护）。

---

**文档版本**：1.0 · 与 [sql/schema.sql](../sql/schema.sql) 保持一致 · 20 张表 · MySQL 8.0 / InnoDB / utf8mb4
