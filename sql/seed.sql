-- ============================================================
-- 游戏社区交流系统（GameShare）演示数据
-- 由 scripts/generate_seed.py 生成；执行前请先执行 sql/schema.sql。
-- 所有演示普通用户密码：User@123456；管理员 admin 密码：Admin@123456
-- ============================================================

SET NAMES utf8mb4;
SET time_zone = '+08:00';
USE `game_share`;

START TRANSACTION;

INSERT INTO `users` (`id`, `username`, `nickname`, `email`, `password_hash`, `role`, `avatar_url`, `bio`, `points`, `status`, `comment_banned_until`, `first_login_rewarded`, `token_version`, `login_count`, `last_login_at`, `created_at`, `updated_at`) VALUES
  (1, 'admin', '星屿管理员', 'admin@gameshare.local', 'pbkdf2$120000$WsQbkev+5koxId7jaFU8Rg==$jX46PdQ6MKkKR2aKUy/aLFXKHn5IaLV8zlhCBe+/uVQ=', 'ADMIN', NULL, '维护社区秩序，也和大家一起聊游戏。', 60, 'ACTIVE', NULL, 1, 1, 42, DATE_SUB(NOW(), INTERVAL 60 MINUTE), DATE_SUB(NOW(), INTERVAL 50000 MINUTE), DATE_SUB(NOW(), INTERVAL 60 MINUTE)),
  (2, 'linxiaoyu', '林间小鱼', 'linxiaoyu@example.com', 'pbkdf2$120000$Bp0130pAYOqr1ska5TTEgg==$wlPFKuin+QWb2FZz/OFwIJ01L0pk5vevAWRB+381XfA=', 'USER', NULL, '偏爱开放世界与叙事游戏，偶尔写点开荒攻略。', 18, 'ACTIVE', NULL, 1, 1, 16, DATE_SUB(NOW(), INTERVAL 180 MINUTE), DATE_SUB(NOW(), INTERVAL 44000 MINUTE), DATE_SUB(NOW(), INTERVAL 180 MINUTE)),
  (3, 'chenmo', '陈默不沉默', 'chenmo@example.com', 'pbkdf2$120000$twlwH3Sv7NJUDDItsWyQ2g==$daQRuXJELzKtGUikKqhv8ooEKLVYRo51pYnIzxsIs5E=', 'USER', NULL, '主玩辅助，快乐开黑，拒绝压力。', 70, 'ACTIVE', NULL, 1, 1, 12, DATE_SUB(NOW(), INTERVAL 300 MINUTE), DATE_SUB(NOW(), INTERVAL 36000 MINUTE), DATE_SUB(NOW(), INTERVAL 300 MINUTE)),
  (4, 'mochi', '麻薯团子', 'mochi@example.com', 'pbkdf2$120000$AM0o/2Ho5HMfczvcGRRVcg==$c5qOXcC9stNUtOp0W6jz0jbMflMzuDPVLgxumrYDTpA=', 'USER', NULL, '独立游戏爱好者，猫比游戏重要。', 108, 'ACTIVE', NULL, 1, 1, 18, DATE_SUB(NOW(), INTERVAL 120 MINUTE), DATE_SUB(NOW(), INTERVAL 32000 MINUTE), DATE_SUB(NOW(), INTERVAL 120 MINUTE)),
  (5, 'northwind', '北风过境', 'northwind@example.com', 'pbkdf2$120000$pqsjOrMqg023Oqgf5kbkLw==$Z8kcJqovO3FUceBaSswm+oDxVCjLZS66pX/dIi5g8iE=', 'USER', NULL, '深渊常驻选手，偶尔折腾桌面外设。', 136, 'ACTIVE', NULL, 1, 1, 9, DATE_SUB(NOW(), INTERVAL 360 MINUTE), DATE_SUB(NOW(), INTERVAL 26000 MINUTE), DATE_SUB(NOW(), INTERVAL 360 MINUTE)),
  (6, 'nightowl', '夜猫子阿七', 'nightowl@example.com', 'pbkdf2$120000$UCzW+/+DkGTxC04uGZIzfA==$1Z/HX8TSMHUBnmro9T9w5239PaLDFbkogze1nQFGk+o=', 'USER', NULL, '只在深夜上线，喜欢发现冷门支线。', 123, 'ACTIVE', NULL, 1, 1, 7, DATE_SUB(NOW(), INTERVAL 240 MINUTE), DATE_SUB(NOW(), INTERVAL 17300 MINUTE), DATE_SUB(NOW(), INTERVAL 240 MINUTE)),
  (7, 'ghostplayer', '幽灵玩家', 'ghostplayer@example.com', 'pbkdf2$120000$apaaEk+aaHz8P4XEIYLiDw==$pefuIu7W0WVSPPAgGtXNGh2OzvfV8zXsDjmG82E5Y4w=', 'USER', NULL, '该账号因违反社区规范已被停用。', 90, 'DISABLED', DATE_ADD(NOW(), INTERVAL 6 DAY), 1, 1, 3, DATE_SUB(NOW(), INTERVAL 1560 MINUTE), DATE_SUB(NOW(), INTERVAL 20000 MINUTE), DATE_SUB(NOW(), INTERVAL 600 MINUTE));

INSERT INTO `post_categories` (`id`, `name`, `slug`, `icon`, `description`, `color`, `sort_order`, `created_at`) VALUES
  (1, '攻略心得', 'guides', '🧭', '通关路线、配装与进阶技巧', 'violet', 10, DATE_SUB(NOW(), INTERVAL 50000 MINUTE)),
  (2, '游戏评测', 'reviews', '🎯', '新游体验与真诚推荐', 'amber', 20, DATE_SUB(NOW(), INTERVAL 50000 MINUTE)),
  (3, '开黑交友', 'teams', '🎧', '找到同频队友，快乐上分', 'cyan', 30, DATE_SUB(NOW(), INTERVAL 50000 MINUTE)),
  (4, '硬件外设', 'gear', '🖥️', '装备、桌面与外设分享', 'blue', 40, DATE_SUB(NOW(), INTERVAL 50000 MINUTE)),
  (5, '同人创作', 'creations', '🎨', '同人图、故事与游戏文化', 'rose', 50, DATE_SUB(NOW(), INTERVAL 50000 MINUTE)),
  (6, '闲聊杂谈', 'chat', '💬', '游戏内外的日常与脑洞', 'emerald', 60, DATE_SUB(NOW(), INTERVAL 50000 MINUTE));

INSERT INTO `tags` (`id`, `name`, `created_at`) VALUES
  (1, '星海边境', DATE_SUB(NOW(), INTERVAL 48000 MINUTE)),
  (2, '新手攻略', DATE_SUB(NOW(), INTERVAL 48000 MINUTE)),
  (3, '开荒路线', DATE_SUB(NOW(), INTERVAL 48000 MINUTE)),
  (4, '开黑', DATE_SUB(NOW(), INTERVAL 48000 MINUTE)),
  (5, '组队', DATE_SUB(NOW(), INTERVAL 48000 MINUTE)),
  (6, '独立游戏', DATE_SUB(NOW(), INTERVAL 48000 MINUTE)),
  (7, '游戏评测', DATE_SUB(NOW(), INTERVAL 48000 MINUTE)),
  (8, '治愈系', DATE_SUB(NOW(), INTERVAL 48000 MINUTE)),
  (9, '深渊', DATE_SUB(NOW(), INTERVAL 48000 MINUTE)),
  (10, '低配阵容', DATE_SUB(NOW(), INTERVAL 48000 MINUTE)),
  (11, '攻略', DATE_SUB(NOW(), INTERVAL 48000 MINUTE)),
  (12, '桌面改造', DATE_SUB(NOW(), INTERVAL 48000 MINUTE)),
  (13, '外设', DATE_SUB(NOW(), INTERVAL 48000 MINUTE)),
  (14, '电竞房', DATE_SUB(NOW(), INTERVAL 48000 MINUTE)),
  (15, '键位设置', DATE_SUB(NOW(), INTERVAL 48000 MINUTE)),
  (16, '支线收集', DATE_SUB(NOW(), INTERVAL 48000 MINUTE)),
  (17, '潮汐回响', DATE_SUB(NOW(), INTERVAL 48000 MINUTE)),
  (18, '日常', DATE_SUB(NOW(), INTERVAL 48000 MINUTE)),
  (19, '同人创作', DATE_SUB(NOW(), INTERVAL 48000 MINUTE)),
  (20, '风之旅人', DATE_SUB(NOW(), INTERVAL 48000 MINUTE)),
  (21, '插画', DATE_SUB(NOW(), INTERVAL 48000 MINUTE));

INSERT INTO `posts` (`id`, `user_id`, `category_id`, `title`, `content`, `status`, `reject_reason`, `like_count`, `favorite_count`, `comment_count`, `view_count`, `reviewed_by`, `reviewed_at`, `deleted_at`, `created_at`, `updated_at`) VALUES
  (1, 2, 1, '《星海边境》开荒两周，我整理了这份不踩坑的新手路线', '开荒《星海边境》两周，踩过的坑比跃迁次数还多。这篇把路线、资源点和配装顺序一次讲清楚，准备入坑的朋友可以直接抄作业。

【第一段：落地舱 → 灯塔港】
优先点亮灯塔传送点，再回头清支线。不要一开始就追着主线跑，港口铁匠的“轻量推进器”能让你少绕至少三小时的路。

【第二段：资源分配】
前期星尘只升推进器和扫描仪，武器够用就行。隐藏补给点通常藏在断桥下方或高塔背面，看到发蓝光的藤蔓记得下去看看。

【第三段：第三章隐藏路线】
从灯塔右侧断桥跳下，沿岩壁落到第二层平台。带上两个氧气罐，在洞口等潮汐退去后进入，可以拿到“旧航标”和一张稀有蓝图。

最后提醒：每周五刷新的潮汐事件会改变部分地形，路线不是永远固定。祝大家都能顺利抵达星海尽头！', 'APPROVED', NULL, 4, 4, 4, 428, 1, DATE_SUB(NOW(), INTERVAL 8420 MINUTE), NULL, DATE_SUB(NOW(), INTERVAL 8640 MINUTE), DATE_SUB(NOW(), INTERVAL 8420 MINUTE)),
  (2, 3, 3, '周末开黑车队招人｜主玩辅助，脾气好不压力', '坐标：星海边境 · 周末晚间车队
时间：周六、周日 20:00 - 23:00（可只来一小时，不强制全勤）
位置：主玩辅助，也能补位，段位要求不高，听指挥、愿意沟通就行。

我们不追求连胜，更不喜欢打完复盘甩锅。希望你是：
• 开麦可以，不方便开麦也没关系，打字沟通同样欢迎；
• 不压力队友，不挂机，不恶意抢资源；
• 遇到新人愿意多讲两句，而不是一句“这都不会”结束。

有意向的朋友可以在评论区留一下常玩位置和在线时间，或者直接关注我，上线看到就会回关。车队位置有限，先到先得，但气氛永远比段位重要～', 'APPROVED', NULL, 3, 0, 3, 186, 1, DATE_SUB(NOW(), INTERVAL 5640 MINUTE), NULL, DATE_SUB(NOW(), INTERVAL 5900 MINUTE), DATE_SUB(NOW(), INTERVAL 5640 MINUTE)),
  (3, 4, 2, '今年最让我惊喜的独立游戏：一场写给旧时光的情书', '这几年玩过不少大制作，但年底回看，最想认真写一写的反而是这款只有五个小时流程的独立游戏《旧日车站》。

故事从一个停运的小站开始：主角在雨夜等一班不会再来的列车，却意外收到了一封寄给十年前的自己的信。游戏没有复杂的战斗和数值，更多时候是在月台、候车室和旧铁轨之间慢慢走，和站台上的人聊几句，然后捡起他们遗落的物件。

真正打动我的是它的克制。配乐只在几个关键时刻出现，最后一幕钢琴响起的时候，前面所有看似平淡的对话都有了回声。通关后我在标题界面坐了很久，像刚和一位老朋友道别。

如果你也喜欢《去月球》《风之旅人》这类重情绪体验的作品，很推荐试一试。流程不长，建议留一个不被打扰的晚上，戴上耳机慢慢玩。', 'APPROVED', NULL, 4, 2, 2, 352, 1, DATE_SUB(NOW(), INTERVAL 4200 MINUTE), NULL, DATE_SUB(NOW(), INTERVAL 4500 MINUTE), DATE_SUB(NOW(), INTERVAL 4200 MINUTE)),
  (4, 5, 1, '手残党也能冲！深渊 12 层低配阵容与走位细节', '深渊 12 层卡了三天，换了几套阵容后发现低配也能稳定满星，关键是别贪输出。

【阵容】主 C 用活动送的雷系弓手（0 命即可），副 C 带开局四星火法，辅助位选择增伤 + 护盾，奶妈用三星水奶。武器优先堆充能，不需要专武。

【上半】开场先清两侧小怪，避免它们给精英叠盾。精英抬手动作很明显，看到蓝光就横向闪避，不要往后翻，容易踩到边缘。

【下半】留好大招进第二波，boss 第一次蓄力时用护盾硬吃，第二次必须打断。只要循环不乱，剩 30 秒左右就能结束。

希望对同样卡关的朋友有帮助。面板和圣遗物词条我放在评论区置顶，欢迎大家交流更好的打法。', 'APPROVED', NULL, 3, 2, 1, 274, 1, DATE_SUB(NOW(), INTERVAL 2700 MINUTE), NULL, DATE_SUB(NOW(), INTERVAL 3000 MINUTE), DATE_SUB(NOW(), INTERVAL 2700 MINUTE)),
  (5, 2, 4, '桌面改造计划：百元预算也能拥有的氛围感电竞角', '搬进新房间后一直想收拾一个舒服的游戏角落，但预算有限，最后总共花了不到 300 元，效果比想象中好很多。

① 桌面：原有的白色书桌不换，加了一张灰色毛毡桌垫，键盘声会小很多，冬天手腕也不冰。
② 灯光：屏幕挂灯负责照明，桌后贴一条暖色灯带，晚上关大灯只开这两盏，氛围感立刻出来。
③ 收纳：显示器增高架下面放掌机和手柄，线材全部用魔术贴绑在桌腿后面，桌面只留键鼠和一个小盆栽。
④ 装饰：洞洞板是二手淘的，挂了耳机、徽章和几张游戏明信片，零碎小物终于有地方放。

给想改造的朋友一个建议：先做减法，再买新东西。把桌面清空，列出来每天真正会用到的东西，剩下的收进抽屉，往往不用花很多钱就能看起来清爽很多。', 'APPROVED', NULL, 3, 1, 0, 238, 1, DATE_SUB(NOW(), INTERVAL 1440 MINUTE), NULL, DATE_SUB(NOW(), INTERVAL 1620 MINUTE), DATE_SUB(NOW(), INTERVAL 1440 MINUTE)),
  (6, 3, 6, '分享一套自用的键位设置，欢迎交流', '最近把常用的几个键位重新排了一遍，把技能、互动和背包都挪到了左手更容易够到的位置。用了一周，手指确实没那么累了。

主要改动：
• 交互从 F 改到 E，减少手指跨度；
• 闪避放到鼠标侧键，紧急情况下反应更快；
• 背包从 Tab 改到 ` 键，避免战斗中误触；
• 截图快捷键保留，终于不会漏掉好看的过场。

适应期大概三天，前几局可能会按错，过了就回不去了。等我再整理一下完整键位图，之后补在评论里，也欢迎大家分享自己的方案。', 'PENDING', NULL, 0, 0, 0, 0, NULL, NULL, NULL, DATE_SUB(NOW(), INTERVAL 150 MINUTE), DATE_SUB(NOW(), INTERVAL 150 MINUTE)),
  (7, 6, 1, '星海边境新版本「潮汐回响」支线全收集路线（持续更新）', '新版本「潮汐回响」上线后，星海边境多了不少限时支线。昨晚花了三个小时把潮汐港到雾礁群岛的支线跑了一遍，整理了一条比较顺的收集路线。

建议从潮汐港北侧码头出发，先触发老船长的支线，再沿着退潮后的礁石一路向东。途中三个漂流瓶分别位于：断桥下的木箱旁、雾礁灯塔二层、以及最东侧沉船甲板上。全部收集后回到港口交付，可以拿到限定头像框和一段隐藏剧情。

注意部分支线只在游戏内夜晚出现，如果发现 NPC 不在原地，可以先去做别的任务，等天黑再回来。后续如果发现更优路线，我会继续更新在评论区。', 'PENDING', NULL, 0, 0, 0, 0, NULL, NULL, NULL, DATE_SUB(NOW(), INTERVAL 55 MINUTE), DATE_SUB(NOW(), INTERVAL 55 MINUTE)),
  (8, 6, 6, '随便发点东西', '随便发点东西', 'REJECTED', '标题和正文信息过于简略，请补充具体内容后重新提交。', 0, 0, 0, 2, 1, DATE_SUB(NOW(), INTERVAL 1240 MINUTE), NULL, DATE_SUB(NOW(), INTERVAL 1380 MINUTE), DATE_SUB(NOW(), INTERVAL 1240 MINUTE)),
  (9, 4, 5, '画了一张《风之旅人》同人：如果风也有形状', '“如果风也有形状，会是什么样子？”
画这张同人时的灵感来自《风之旅人》里最后的雪山。一直觉得游戏里那些没有台词的相遇很浪漫：你们不知道彼此是谁，却默契地并肩走过一段路。

用了暖金和雾蓝做主色，把围巾画成一条流动的光带，希望它能替旅人记住沿途的风声。画了大概六个晚上，线稿改了三版，最后决定保留一些不那么规整的笔触。

原图会放在第一张，细节图在第二张。欢迎拿去当壁纸，转载请注明出处就好。也欢迎在评论区聊聊你最喜欢的游戏瞬间～', 'APPROVED', NULL, 3, 2, 1, 216, 1, DATE_SUB(NOW(), INTERVAL 480 MINUTE), NULL, DATE_SUB(NOW(), INTERVAL 620 MINUTE), DATE_SUB(NOW(), INTERVAL 480 MINUTE));

INSERT INTO `post_images` (`post_id`, `image_url`, `sort_order`, `created_at`) VALUES
  (1, '/static/img/seed/starfront.svg', 0, DATE_SUB(NOW(), INTERVAL 8640 MINUTE)),
  (1, '/static/img/seed/route-map.svg', 1, DATE_SUB(NOW(), INTERVAL 8640 MINUTE)),
  (2, '/static/img/seed/party.svg', 0, DATE_SUB(NOW(), INTERVAL 5900 MINUTE)),
  (3, '/static/img/seed/indie.svg', 0, DATE_SUB(NOW(), INTERVAL 4500 MINUTE)),
  (4, '/static/img/seed/abyss.svg', 0, DATE_SUB(NOW(), INTERVAL 3000 MINUTE)),
  (5, '/static/img/seed/setup.svg', 0, DATE_SUB(NOW(), INTERVAL 1620 MINUTE)),
  (5, '/static/img/seed/setup2.svg', 1, DATE_SUB(NOW(), INTERVAL 1620 MINUTE)),
  (9, '/static/img/seed/art.svg', 0, DATE_SUB(NOW(), INTERVAL 620 MINUTE)),
  (9, '/static/img/seed/art-detail.svg', 1, DATE_SUB(NOW(), INTERVAL 620 MINUTE));

INSERT INTO `post_tags` (`post_id`, `tag_id`) VALUES
  (1, 1),
  (1, 2),
  (1, 3),
  (2, 4),
  (2, 5),
  (2, 1),
  (3, 6),
  (3, 7),
  (3, 8),
  (4, 9),
  (4, 10),
  (4, 11),
  (5, 12),
  (5, 13),
  (5, 14),
  (6, 15),
  (6, 13),
  (7, 1),
  (7, 16),
  (7, 17),
  (8, 18),
  (9, 19),
  (9, 20),
  (9, 21);

INSERT INTO `post_likes` (`post_id`, `user_id`, `active`, `created_at`, `updated_at`) VALUES
  (1, 3, 1, DATE_SUB(NOW(), INTERVAL 8000 MINUTE), DATE_SUB(NOW(), INTERVAL 8000 MINUTE)),
  (1, 4, 1, DATE_SUB(NOW(), INTERVAL 7600 MINUTE), DATE_SUB(NOW(), INTERVAL 7600 MINUTE)),
  (1, 5, 1, DATE_SUB(NOW(), INTERVAL 6500 MINUTE), DATE_SUB(NOW(), INTERVAL 6500 MINUTE)),
  (1, 6, 1, DATE_SUB(NOW(), INTERVAL 1200 MINUTE), DATE_SUB(NOW(), INTERVAL 1200 MINUTE)),
  (2, 2, 1, DATE_SUB(NOW(), INTERVAL 5400 MINUTE), DATE_SUB(NOW(), INTERVAL 5400 MINUTE)),
  (2, 4, 1, DATE_SUB(NOW(), INTERVAL 5000 MINUTE), DATE_SUB(NOW(), INTERVAL 5000 MINUTE)),
  (2, 5, 1, DATE_SUB(NOW(), INTERVAL 3900 MINUTE), DATE_SUB(NOW(), INTERVAL 3900 MINUTE)),
  (3, 2, 1, DATE_SUB(NOW(), INTERVAL 4000 MINUTE), DATE_SUB(NOW(), INTERVAL 4000 MINUTE)),
  (3, 3, 1, DATE_SUB(NOW(), INTERVAL 3600 MINUTE), DATE_SUB(NOW(), INTERVAL 3600 MINUTE)),
  (3, 5, 1, DATE_SUB(NOW(), INTERVAL 3300 MINUTE), DATE_SUB(NOW(), INTERVAL 3300 MINUTE)),
  (3, 6, 1, DATE_SUB(NOW(), INTERVAL 1400 MINUTE), DATE_SUB(NOW(), INTERVAL 1400 MINUTE)),
  (4, 2, 1, DATE_SUB(NOW(), INTERVAL 2500 MINUTE), DATE_SUB(NOW(), INTERVAL 2500 MINUTE)),
  (4, 3, 1, DATE_SUB(NOW(), INTERVAL 2200 MINUTE), DATE_SUB(NOW(), INTERVAL 2200 MINUTE)),
  (4, 4, 1, DATE_SUB(NOW(), INTERVAL 1500 MINUTE), DATE_SUB(NOW(), INTERVAL 1500 MINUTE)),
  (5, 3, 1, DATE_SUB(NOW(), INTERVAL 1300 MINUTE), DATE_SUB(NOW(), INTERVAL 1300 MINUTE)),
  (5, 4, 1, DATE_SUB(NOW(), INTERVAL 1100 MINUTE), DATE_SUB(NOW(), INTERVAL 1100 MINUTE)),
  (5, 5, 1, DATE_SUB(NOW(), INTERVAL 800 MINUTE), DATE_SUB(NOW(), INTERVAL 800 MINUTE)),
  (9, 2, 1, DATE_SUB(NOW(), INTERVAL 420 MINUTE), DATE_SUB(NOW(), INTERVAL 420 MINUTE)),
  (9, 5, 1, DATE_SUB(NOW(), INTERVAL 300 MINUTE), DATE_SUB(NOW(), INTERVAL 300 MINUTE)),
  (9, 6, 1, DATE_SUB(NOW(), INTERVAL 200 MINUTE), DATE_SUB(NOW(), INTERVAL 200 MINUTE));

INSERT INTO `post_favorites` (`user_id`, `post_id`, `created_at`) VALUES
  (3, 1, DATE_SUB(NOW(), INTERVAL 8100 MINUTE)),
  (4, 1, DATE_SUB(NOW(), INTERVAL 7200 MINUTE)),
  (5, 1, DATE_SUB(NOW(), INTERVAL 6200 MINUTE)),
  (6, 1, DATE_SUB(NOW(), INTERVAL 1100 MINUTE)),
  (2, 3, DATE_SUB(NOW(), INTERVAL 3800 MINUTE)),
  (6, 3, DATE_SUB(NOW(), INTERVAL 1300 MINUTE)),
  (2, 4, DATE_SUB(NOW(), INTERVAL 2300 MINUTE)),
  (4, 4, DATE_SUB(NOW(), INTERVAL 1400 MINUTE)),
  (5, 5, DATE_SUB(NOW(), INTERVAL 700 MINUTE)),
  (3, 9, DATE_SUB(NOW(), INTERVAL 400 MINUTE)),
  (6, 9, DATE_SUB(NOW(), INTERVAL 180 MINUTE));

INSERT INTO `user_follows` (`follower_id`, `followee_id`, `created_at`) VALUES
  (3, 2, DATE_SUB(NOW(), INTERVAL 5800 MINUTE)),
  (2, 4, DATE_SUB(NOW(), INTERVAL 3600 MINUTE)),
  (4, 2, DATE_SUB(NOW(), INTERVAL 4896 MINUTE)),
  (5, 3, DATE_SUB(NOW(), INTERVAL 3888 MINUTE)),
  (5, 2, DATE_SUB(NOW(), INTERVAL 3500 MINUTE)),
  (6, 2, DATE_SUB(NOW(), INTERVAL 2016 MINUTE));

INSERT INTO `comments` (`id`, `post_id`, `user_id`, `root_id`, `parent_id`, `reply_to_user_id`, `content`, `like_count`, `status`, `created_at`, `updated_at`) VALUES
  (1, 1, 3, NULL, NULL, NULL, '刚好准备入坑，这份路线太及时了！想问一下第三章的隐藏补给点需要什么前置吗？', 3, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 5760 MINUTE), DATE_SUB(NOW(), INTERVAL 5760 MINUTE)),
  (2, 1, 2, 1, 1, 3, '不需要前置，沿着灯塔右侧的断桥跳下去就能看到，记得带两个氧气罐～', 4, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 5600 MINUTE), DATE_SUB(NOW(), INTERVAL 5600 MINUTE)),
  (3, 1, 3, 1, 2, 2, '收到！今晚就去试试，谢谢鱼姐！', 1, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 5480 MINUTE), DATE_SUB(NOW(), INTERVAL 5480 MINUTE)),
  (4, 1, 4, NULL, NULL, NULL, '已收藏，周末开荒就照着这个走。', 2, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 4320 MINUTE), DATE_SUB(NOW(), INTERVAL 4320 MINUTE)),
  (5, 2, 5, NULL, NULL, NULL, '周末晚上八点有空，主玩输出，可以来吗？', 2, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 4440 MINUTE), DATE_SUB(NOW(), INTERVAL 4440 MINUTE)),
  (6, 2, 3, 5, 5, 5, '当然可以，缺的就是输出位，先加个关注～', 1, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 4200 MINUTE), DATE_SUB(NOW(), INTERVAL 4200 MINUTE)),
  (7, 3, 2, NULL, NULL, NULL, '玩到结局那一段真的鼻子一酸，配乐太犯规了。', 2, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 3168 MINUTE), DATE_SUB(NOW(), INTERVAL 3168 MINUTE)),
  (8, 3, 4, 7, 7, 2, '我也是！尤其是最后一幕钢琴响起来的时候。', 1, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 3000 MINUTE), DATE_SUB(NOW(), INTERVAL 3000 MINUTE)),
  (9, 4, 4, NULL, NULL, NULL, '低配阵容也能过！我的辅助终于不用坐冷板凳了。', 1, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 1440 MINUTE), DATE_SUB(NOW(), INTERVAL 1440 MINUTE)),
  (10, 9, 6, NULL, NULL, NULL, '配色好温柔，已设为壁纸。', 1, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 360 MINUTE), DATE_SUB(NOW(), INTERVAL 360 MINUTE)),
  (11, 2, 6, NULL, NULL, NULL, '这车队看起来也不怎么样，别浪费时间了，想上分还是找代练吧。', 0, 'VISIBLE', DATE_SUB(NOW(), INTERVAL 120 MINUTE), DATE_SUB(NOW(), INTERVAL 120 MINUTE)),
  (12, 3, 7, NULL, NULL, NULL, '这游戏画面也就那样，吹的人是不是没玩过好游戏？', 0, 'REMOVED', DATE_SUB(NOW(), INTERVAL 2880 MINUTE), DATE_SUB(NOW(), INTERVAL 1440 MINUTE));

INSERT INTO `comment_likes` (`comment_id`, `user_id`, `created_at`) VALUES
  (1, 2, DATE_SUB(NOW(), INTERVAL 5750 MINUTE)),
  (1, 4, DATE_SUB(NOW(), INTERVAL 5730 MINUTE)),
  (1, 5, DATE_SUB(NOW(), INTERVAL 5710 MINUTE)),
  (2, 3, DATE_SUB(NOW(), INTERVAL 5590 MINUTE)),
  (2, 4, DATE_SUB(NOW(), INTERVAL 5570 MINUTE)),
  (2, 5, DATE_SUB(NOW(), INTERVAL 5550 MINUTE)),
  (2, 6, DATE_SUB(NOW(), INTERVAL 5530 MINUTE)),
  (3, 2, DATE_SUB(NOW(), INTERVAL 5470 MINUTE)),
  (4, 2, DATE_SUB(NOW(), INTERVAL 4310 MINUTE)),
  (4, 3, DATE_SUB(NOW(), INTERVAL 4290 MINUTE)),
  (5, 2, DATE_SUB(NOW(), INTERVAL 4430 MINUTE)),
  (5, 3, DATE_SUB(NOW(), INTERVAL 4410 MINUTE)),
  (6, 5, DATE_SUB(NOW(), INTERVAL 4190 MINUTE)),
  (7, 3, DATE_SUB(NOW(), INTERVAL 3158 MINUTE)),
  (7, 4, DATE_SUB(NOW(), INTERVAL 3138 MINUTE)),
  (8, 2, DATE_SUB(NOW(), INTERVAL 2990 MINUTE)),
  (9, 5, DATE_SUB(NOW(), INTERVAL 1430 MINUTE)),
  (10, 4, DATE_SUB(NOW(), INTERVAL 350 MINUTE));

INSERT INTO `comment_reports` (`comment_id`, `reporter_id`, `reason_code`, `detail`, `status`, `handled_by`, `handled_at`, `resolution_note`, `created_at`) VALUES
  (11, 3, 'ABUSE', '对车队成员进行贬低，语气具有攻击性。', 'PENDING', NULL, NULL, NULL, DATE_SUB(NOW(), INTERVAL 100 MINUTE)),
  (11, 5, 'SPAM', '评论中引导寻找代练，疑似广告引流。', 'PENDING', NULL, NULL, NULL, DATE_SUB(NOW(), INTERVAL 90 MINUTE)),
  (12, 4, 'ABUSE', '贬低其他玩家，影响评论区氛围。', 'UPHELD', 1, DATE_SUB(NOW(), INTERVAL 1440 MINUTE), '举报成立：移除评论，扣除 20 积分，并封禁评论权限 7 天。', DATE_SUB(NOW(), INTERVAL 2400 MINUTE));

INSERT INTO `points_rules` (`code`, `name`, `points`, `daily_limit`, `enabled`, `description`, `sort_order`) VALUES
  ('REGISTER_LOGIN', '首次登录奖励', 100, NULL, 1, '首次注册并登录成功，赠送 100 积分。', 10),
  ('DAILY_CHECKIN', '每日签到', 10, 1, 1, '每天签到一次，每次 +10 积分，按自然日计算。', 20),
  ('PUBLISH_POST', '发布帖子', 5, 5, 1, '成功发布一篇帖子奖励 5 积分，每日最多奖励 5 次；编辑、删除不重复发分。', 30),
  ('LIKE_POST', '点赞他人', 1, 30, 1, '首次点赞他人帖子奖励 1 积分，取消后再次点赞不重复奖励，每日最多 30 次。', 40),
  ('POST_LIKED', '帖子被点赞', 2, 30, 1, '你的帖子首次被其他玩家点赞时奖励 2 积分，每日最多 30 次。', 50);

INSERT INTO `point_ledgers` (`user_id`, `change_amount`, `balance_after`, `source`, `source_label`, `biz_type`, `biz_id`, `description`, `idempotency_key`, `created_at`) VALUES
  (1, 100, 100, 'REGISTER_LOGIN', '首次登录奖励', 'USER', '1', '首次注册并登录成功，赠送 100 积分。', 'REGISTER_LOGIN:1', DATE_SUB(NOW(), INTERVAL 50000 MINUTE)),
  (1, 160, 260, 'ADMIN_GRANT', '社区贡献奖励', 'USER', '1', '作为社区管理员参与内测与社区共建的奖励。', 'ADMIN_GRANT:1', DATE_SUB(NOW(), INTERVAL 28800 MINUTE)),
  (1, 10, 270, 'DAILY_CHECKIN', '每日签到', 'CHECKIN', '20000', '每日签到奖励。', 'DAILY_CHECKIN:1:20000', DATE_SUB(NOW(), INTERVAL 20000 MINUTE)),
  (1, 10, 280, 'DAILY_CHECKIN', '每日签到', 'CHECKIN', '18560', '每日签到奖励。', 'DAILY_CHECKIN:1:18560', DATE_SUB(NOW(), INTERVAL 18560 MINUTE)),
  (1, -120, 160, 'MALL_REDEEM', '积分商城兑换', 'ORDER', 'GS2026000001', '兑换称号「星海旅人」，消耗 120 积分。', 'MALL_REDEEM:GS2026000001', DATE_SUB(NOW(), INTERVAL 17000 MINUTE)),
  (1, -100, 60, 'MALL_REDEEM', '积分商城兑换', 'ORDER', 'GS2026000002', '兑换勋章「人气之星」，消耗 100 积分。', 'MALL_REDEEM:GS2026000002', DATE_SUB(NOW(), INTERVAL 16000 MINUTE)),
  (2, 100, 100, 'REGISTER_LOGIN', '首次登录奖励', 'USER', '2', '首次注册并登录成功，赠送 100 积分。', 'REGISTER_LOGIN:2', DATE_SUB(NOW(), INTERVAL 44000 MINUTE)),
  (2, 10, 110, 'DAILY_CHECKIN', '每日签到', 'CHECKIN', '10100', '每日签到奖励。', 'DAILY_CHECKIN:2:10100', DATE_SUB(NOW(), INTERVAL 10100 MINUTE)),
  (2, 10, 120, 'DAILY_CHECKIN', '每日签到', 'CHECKIN', '8660', '每日签到奖励。', 'DAILY_CHECKIN:2:8660', DATE_SUB(NOW(), INTERVAL 8660 MINUTE)),
  (2, 5, 125, 'PUBLISH_POST', '发布帖子', 'POST', '1', '发布帖子《《星海边境》开荒两周，我整理了这份不踩坑的新手路线》奖励。', 'PUBLISH_POST:1', DATE_SUB(NOW(), INTERVAL 8640 MINUTE)),
  (2, 2, 127, 'POST_LIKED', '帖子被点赞', 'POST', '1', '帖子《《星海边境》开荒两周，我整理了这份不踩坑的新手路线》被 陈默不沉默 点赞。', 'POST_LIKED:2:1:3', DATE_SUB(NOW(), INTERVAL 8000 MINUTE)),
  (2, 2, 129, 'POST_LIKED', '帖子被点赞', 'POST', '1', '帖子《《星海边境》开荒两周，我整理了这份不踩坑的新手路线》被 麻薯团子 点赞。', 'POST_LIKED:2:1:4', DATE_SUB(NOW(), INTERVAL 7600 MINUTE)),
  (2, 10, 139, 'DAILY_CHECKIN', '每日签到', 'CHECKIN', '7220', '每日签到奖励。', 'DAILY_CHECKIN:2:7220', DATE_SUB(NOW(), INTERVAL 7220 MINUTE)),
  (2, 2, 141, 'POST_LIKED', '帖子被点赞', 'POST', '1', '帖子《《星海边境》开荒两周，我整理了这份不踩坑的新手路线》被 北风过境 点赞。', 'POST_LIKED:2:1:5', DATE_SUB(NOW(), INTERVAL 6500 MINUTE)),
  (2, 10, 151, 'DAILY_CHECKIN', '每日签到', 'CHECKIN', '5780', '每日签到奖励。', 'DAILY_CHECKIN:2:5780', DATE_SUB(NOW(), INTERVAL 5780 MINUTE)),
  (2, 1, 152, 'LIKE_POST', '点赞他人', 'POST', '2', '点赞帖子《周末开黑车队招人｜主玩辅助，脾气好不压力》。', 'LIKE_POST:2:2', DATE_SUB(NOW(), INTERVAL 5400 MINUTE)),
  (2, 10, 162, 'DAILY_CHECKIN', '每日签到', 'CHECKIN', '4340', '每日签到奖励。', 'DAILY_CHECKIN:2:4340', DATE_SUB(NOW(), INTERVAL 4340 MINUTE)),
  (2, 1, 163, 'LIKE_POST', '点赞他人', 'POST', '3', '点赞帖子《今年最让我惊喜的独立游戏：一场写给旧时光的情书》。', 'LIKE_POST:2:3', DATE_SUB(NOW(), INTERVAL 4000 MINUTE)),
  (2, 1, 164, 'LIKE_POST', '点赞他人', 'POST', '4', '点赞帖子《手残党也能冲！深渊 12 层低配阵容与走位细节》。', 'LIKE_POST:2:4', DATE_SUB(NOW(), INTERVAL 2500 MINUTE)),
  (2, 5, 169, 'PUBLISH_POST', '发布帖子', 'POST', '5', '发布帖子《桌面改造计划：百元预算也能拥有的氛围感电竞角》奖励。', 'PUBLISH_POST:5', DATE_SUB(NOW(), INTERVAL 1620 MINUTE)),
  (2, 2, 171, 'POST_LIKED', '帖子被点赞', 'POST', '5', '帖子《桌面改造计划：百元预算也能拥有的氛围感电竞角》被 陈默不沉默 点赞。', 'POST_LIKED:2:5:3', DATE_SUB(NOW(), INTERVAL 1300 MINUTE)),
  (2, 2, 173, 'POST_LIKED', '帖子被点赞', 'POST', '1', '帖子《《星海边境》开荒两周，我整理了这份不踩坑的新手路线》被 夜猫子阿七 点赞。', 'POST_LIKED:2:1:6', DATE_SUB(NOW(), INTERVAL 1200 MINUTE)),
  (2, 2, 175, 'POST_LIKED', '帖子被点赞', 'POST', '5', '帖子《桌面改造计划：百元预算也能拥有的氛围感电竞角》被 麻薯团子 点赞。', 'POST_LIKED:2:5:4', DATE_SUB(NOW(), INTERVAL 1100 MINUTE)),
  (2, 2, 177, 'POST_LIKED', '帖子被点赞', 'POST', '5', '帖子《桌面改造计划：百元预算也能拥有的氛围感电竞角》被 北风过境 点赞。', 'POST_LIKED:2:5:5', DATE_SUB(NOW(), INTERVAL 800 MINUTE)),
  (2, -160, 17, 'MALL_REDEEM', '积分商城兑换', 'ORDER', 'GS2026000005', '兑换称号「攻略大师」，消耗 160 积分。', 'MALL_REDEEM:GS2026000005', DATE_SUB(NOW(), INTERVAL 600 MINUTE)),
  (2, 1, 18, 'LIKE_POST', '点赞他人', 'POST', '9', '点赞帖子《画了一张《风之旅人》同人：如果风也有形状》。', 'LIKE_POST:2:9', DATE_SUB(NOW(), INTERVAL 420 MINUTE)),
  (3, 100, 100, 'REGISTER_LOGIN', '首次登录奖励', 'USER', '3', '首次注册并登录成功，赠送 100 积分。', 'REGISTER_LOGIN:3', DATE_SUB(NOW(), INTERVAL 36000 MINUTE)),
  (3, 10, 110, 'DAILY_CHECKIN', '每日签到', 'CHECKIN', '9000', '每日签到奖励。', 'DAILY_CHECKIN:3:9000', DATE_SUB(NOW(), INTERVAL 9000 MINUTE)),
  (3, 1, 111, 'LIKE_POST', '点赞他人', 'POST', '1', '点赞帖子《《星海边境》开荒两周，我整理了这份不踩坑的新手路线》。', 'LIKE_POST:3:1', DATE_SUB(NOW(), INTERVAL 8000 MINUTE)),
  (3, 10, 121, 'DAILY_CHECKIN', '每日签到', 'CHECKIN', '7560', '每日签到奖励。', 'DAILY_CHECKIN:3:7560', DATE_SUB(NOW(), INTERVAL 7560 MINUTE)),
  (3, 5, 126, 'PUBLISH_POST', '发布帖子', 'POST', '2', '发布帖子《周末开黑车队招人｜主玩辅助，脾气好不压力》奖励。', 'PUBLISH_POST:2', DATE_SUB(NOW(), INTERVAL 5900 MINUTE)),
  (3, 2, 128, 'POST_LIKED', '帖子被点赞', 'POST', '2', '帖子《周末开黑车队招人｜主玩辅助，脾气好不压力》被 林间小鱼 点赞。', 'POST_LIKED:3:2:2', DATE_SUB(NOW(), INTERVAL 5400 MINUTE)),
  (3, 2, 130, 'POST_LIKED', '帖子被点赞', 'POST', '2', '帖子《周末开黑车队招人｜主玩辅助，脾气好不压力》被 麻薯团子 点赞。', 'POST_LIKED:3:2:4', DATE_SUB(NOW(), INTERVAL 5000 MINUTE)),
  (3, 10, 140, 'DAILY_CHECKIN', '每日签到', 'CHECKIN', '4500', '每日签到奖励。', 'DAILY_CHECKIN:3:4500', DATE_SUB(NOW(), INTERVAL 4500 MINUTE)),
  (3, 2, 142, 'POST_LIKED', '帖子被点赞', 'POST', '2', '帖子《周末开黑车队招人｜主玩辅助，脾气好不压力》被 北风过境 点赞。', 'POST_LIKED:3:2:5', DATE_SUB(NOW(), INTERVAL 3900 MINUTE)),
  (3, 1, 143, 'LIKE_POST', '点赞他人', 'POST', '3', '点赞帖子《今年最让我惊喜的独立游戏：一场写给旧时光的情书》。', 'LIKE_POST:3:3', DATE_SUB(NOW(), INTERVAL 3600 MINUTE)),
  (3, 1, 144, 'LIKE_POST', '点赞他人', 'POST', '4', '点赞帖子《手残党也能冲！深渊 12 层低配阵容与走位细节》。', 'LIKE_POST:3:4', DATE_SUB(NOW(), INTERVAL 2200 MINUTE)),
  (3, 1, 145, 'LIKE_POST', '点赞他人', 'POST', '5', '点赞帖子《桌面改造计划：百元预算也能拥有的氛围感电竞角》。', 'LIKE_POST:3:5', DATE_SUB(NOW(), INTERVAL 1300 MINUTE)),
  (3, -80, 65, 'MALL_REDEEM', '积分商城兑换', 'ORDER', 'GS2026000004', '兑换勋章「派对发起人」，消耗 80 积分。', 'MALL_REDEEM:GS2026000004', DATE_SUB(NOW(), INTERVAL 700 MINUTE)),
  (3, 5, 70, 'PUBLISH_POST', '发布帖子', 'POST', '6', '发布帖子《分享一套自用的键位设置，欢迎交流》奖励。', 'PUBLISH_POST:6', DATE_SUB(NOW(), INTERVAL 150 MINUTE)),
  (4, 100, 100, 'REGISTER_LOGIN', '首次登录奖励', 'USER', '4', '首次注册并登录成功，赠送 100 积分。', 'REGISTER_LOGIN:4', DATE_SUB(NOW(), INTERVAL 32000 MINUTE)),
  (4, 10, 110, 'DAILY_CHECKIN', '每日签到', 'CHECKIN', '9600', '每日签到奖励。', 'DAILY_CHECKIN:4:9600', DATE_SUB(NOW(), INTERVAL 9600 MINUTE)),
  (4, 10, 120, 'DAILY_CHECKIN', '每日签到', 'CHECKIN', '8160', '每日签到奖励。', 'DAILY_CHECKIN:4:8160', DATE_SUB(NOW(), INTERVAL 8160 MINUTE)),
  (4, 1, 121, 'LIKE_POST', '点赞他人', 'POST', '1', '点赞帖子《《星海边境》开荒两周，我整理了这份不踩坑的新手路线》。', 'LIKE_POST:4:1', DATE_SUB(NOW(), INTERVAL 7600 MINUTE)),
  (4, 10, 131, 'DAILY_CHECKIN', '每日签到', 'CHECKIN', '6720', '每日签到奖励。', 'DAILY_CHECKIN:4:6720', DATE_SUB(NOW(), INTERVAL 6720 MINUTE)),
  (4, 10, 141, 'DAILY_CHECKIN', '每日签到', 'CHECKIN', '5000', '每日签到奖励。', 'DAILY_CHECKIN:4:5000', DATE_SUB(NOW(), INTERVAL 5000 MINUTE)),
  (4, 1, 142, 'LIKE_POST', '点赞他人', 'POST', '2', '点赞帖子《周末开黑车队招人｜主玩辅助，脾气好不压力》。', 'LIKE_POST:4:2', DATE_SUB(NOW(), INTERVAL 5000 MINUTE)),
  (4, 5, 147, 'PUBLISH_POST', '发布帖子', 'POST', '3', '发布帖子《今年最让我惊喜的独立游戏：一场写给旧时光的情书》奖励。', 'PUBLISH_POST:3', DATE_SUB(NOW(), INTERVAL 4500 MINUTE)),
  (4, 2, 149, 'POST_LIKED', '帖子被点赞', 'POST', '3', '帖子《今年最让我惊喜的独立游戏：一场写给旧时光的情书》被 林间小鱼 点赞。', 'POST_LIKED:4:3:2', DATE_SUB(NOW(), INTERVAL 4000 MINUTE)),
  (4, 2, 151, 'POST_LIKED', '帖子被点赞', 'POST', '3', '帖子《今年最让我惊喜的独立游戏：一场写给旧时光的情书》被 陈默不沉默 点赞。', 'POST_LIKED:4:3:3', DATE_SUB(NOW(), INTERVAL 3600 MINUTE)),
  (4, 2, 153, 'POST_LIKED', '帖子被点赞', 'POST', '3', '帖子《今年最让我惊喜的独立游戏：一场写给旧时光的情书》被 北风过境 点赞。', 'POST_LIKED:4:3:5', DATE_SUB(NOW(), INTERVAL 3300 MINUTE)),
  (4, 1, 154, 'LIKE_POST', '点赞他人', 'POST', '4', '点赞帖子《手残党也能冲！深渊 12 层低配阵容与走位细节》。', 'LIKE_POST:4:4', DATE_SUB(NOW(), INTERVAL 1500 MINUTE)),
  (4, 2, 156, 'POST_LIKED', '帖子被点赞', 'POST', '3', '帖子《今年最让我惊喜的独立游戏：一场写给旧时光的情书》被 夜猫子阿七 点赞。', 'POST_LIKED:4:3:6', DATE_SUB(NOW(), INTERVAL 1400 MINUTE)),
  (4, 1, 157, 'LIKE_POST', '点赞他人', 'POST', '5', '点赞帖子《桌面改造计划：百元预算也能拥有的氛围感电竞角》。', 'LIKE_POST:4:5', DATE_SUB(NOW(), INTERVAL 1100 MINUTE)),
  (4, -60, 97, 'MALL_REDEEM', '积分商城兑换', 'ORDER', 'GS2026000003', '兑换勋章「初心冒险家」，消耗 60 积分。', 'MALL_REDEEM:GS2026000003', DATE_SUB(NOW(), INTERVAL 900 MINUTE)),
  (4, 5, 102, 'PUBLISH_POST', '发布帖子', 'POST', '9', '发布帖子《画了一张《风之旅人》同人：如果风也有形状》奖励。', 'PUBLISH_POST:9', DATE_SUB(NOW(), INTERVAL 620 MINUTE)),
  (4, 2, 104, 'POST_LIKED', '帖子被点赞', 'POST', '9', '帖子《画了一张《风之旅人》同人：如果风也有形状》被 林间小鱼 点赞。', 'POST_LIKED:4:9:2', DATE_SUB(NOW(), INTERVAL 420 MINUTE)),
  (4, 2, 106, 'POST_LIKED', '帖子被点赞', 'POST', '9', '帖子《画了一张《风之旅人》同人：如果风也有形状》被 北风过境 点赞。', 'POST_LIKED:4:9:5', DATE_SUB(NOW(), INTERVAL 300 MINUTE)),
  (4, 2, 108, 'POST_LIKED', '帖子被点赞', 'POST', '9', '帖子《画了一张《风之旅人》同人：如果风也有形状》被 夜猫子阿七 点赞。', 'POST_LIKED:4:9:6', DATE_SUB(NOW(), INTERVAL 200 MINUTE)),
  (5, 100, 100, 'REGISTER_LOGIN', '首次登录奖励', 'USER', '5', '首次注册并登录成功，赠送 100 积分。', 'REGISTER_LOGIN:5', DATE_SUB(NOW(), INTERVAL 26000 MINUTE)),
  (5, 10, 110, 'DAILY_CHECKIN', '每日签到', 'CHECKIN', '7000', '每日签到奖励。', 'DAILY_CHECKIN:5:7000', DATE_SUB(NOW(), INTERVAL 7000 MINUTE)),
  (5, 1, 111, 'LIKE_POST', '点赞他人', 'POST', '1', '点赞帖子《《星海边境》开荒两周，我整理了这份不踩坑的新手路线》。', 'LIKE_POST:5:1', DATE_SUB(NOW(), INTERVAL 6500 MINUTE)),
  (5, 10, 121, 'DAILY_CHECKIN', '每日签到', 'CHECKIN', '5560', '每日签到奖励。', 'DAILY_CHECKIN:5:5560', DATE_SUB(NOW(), INTERVAL 5560 MINUTE)),
  (5, 1, 122, 'LIKE_POST', '点赞他人', 'POST', '2', '点赞帖子《周末开黑车队招人｜主玩辅助，脾气好不压力》。', 'LIKE_POST:5:2', DATE_SUB(NOW(), INTERVAL 3900 MINUTE)),
  (5, 1, 123, 'LIKE_POST', '点赞他人', 'POST', '3', '点赞帖子《今年最让我惊喜的独立游戏：一场写给旧时光的情书》。', 'LIKE_POST:5:3', DATE_SUB(NOW(), INTERVAL 3300 MINUTE)),
  (5, 5, 128, 'PUBLISH_POST', '发布帖子', 'POST', '4', '发布帖子《手残党也能冲！深渊 12 层低配阵容与走位细节》奖励。', 'PUBLISH_POST:4', DATE_SUB(NOW(), INTERVAL 3000 MINUTE)),
  (5, 2, 130, 'POST_LIKED', '帖子被点赞', 'POST', '4', '帖子《手残党也能冲！深渊 12 层低配阵容与走位细节》被 林间小鱼 点赞。', 'POST_LIKED:5:4:2', DATE_SUB(NOW(), INTERVAL 2500 MINUTE)),
  (5, 2, 132, 'POST_LIKED', '帖子被点赞', 'POST', '4', '帖子《手残党也能冲！深渊 12 层低配阵容与走位细节》被 陈默不沉默 点赞。', 'POST_LIKED:5:4:3', DATE_SUB(NOW(), INTERVAL 2200 MINUTE)),
  (5, 2, 134, 'POST_LIKED', '帖子被点赞', 'POST', '4', '帖子《手残党也能冲！深渊 12 层低配阵容与走位细节》被 麻薯团子 点赞。', 'POST_LIKED:5:4:4', DATE_SUB(NOW(), INTERVAL 1500 MINUTE)),
  (5, 1, 135, 'LIKE_POST', '点赞他人', 'POST', '5', '点赞帖子《桌面改造计划：百元预算也能拥有的氛围感电竞角》。', 'LIKE_POST:5:5', DATE_SUB(NOW(), INTERVAL 800 MINUTE)),
  (5, 1, 136, 'LIKE_POST', '点赞他人', 'POST', '9', '点赞帖子《画了一张《风之旅人》同人：如果风也有形状》。', 'LIKE_POST:5:9', DATE_SUB(NOW(), INTERVAL 300 MINUTE)),
  (7, 100, 100, 'REGISTER_LOGIN', '首次登录奖励', 'USER', '7', '首次注册并登录成功，赠送 100 积分。', 'REGISTER_LOGIN:7', DATE_SUB(NOW(), INTERVAL 20000 MINUTE)),
  (7, 10, 110, 'DAILY_CHECKIN', '每日签到', 'CHECKIN', '15000', '每日签到奖励。', 'DAILY_CHECKIN:7:15000', DATE_SUB(NOW(), INTERVAL 15000 MINUTE)),
  (7, -20, 90, 'REPORT_PENALTY', '违规扣分', 'COMMENT', '12', '评论被判定违规，扣除 20 积分。', 'REPORT_PENALTY:COMMENT:12', DATE_SUB(NOW(), INTERVAL 1440 MINUTE)),
  (6, 100, 100, 'REGISTER_LOGIN', '首次登录奖励', 'USER', '6', '首次注册并登录成功，赠送 100 积分。', 'REGISTER_LOGIN:6', DATE_SUB(NOW(), INTERVAL 17300 MINUTE)),
  (6, 10, 110, 'DAILY_CHECKIN', '每日签到', 'CHECKIN', '3500', '每日签到奖励。', 'DAILY_CHECKIN:6:3500', DATE_SUB(NOW(), INTERVAL 3500 MINUTE)),
  (6, 1, 111, 'LIKE_POST', '点赞他人', 'POST', '3', '点赞帖子《今年最让我惊喜的独立游戏：一场写给旧时光的情书》。', 'LIKE_POST:6:3', DATE_SUB(NOW(), INTERVAL 1400 MINUTE)),
  (6, 5, 116, 'PUBLISH_POST', '发布帖子', 'POST', '8', '发布帖子《随便发点东西》奖励。', 'PUBLISH_POST:8', DATE_SUB(NOW(), INTERVAL 1380 MINUTE)),
  (6, 1, 117, 'LIKE_POST', '点赞他人', 'POST', '1', '点赞帖子《《星海边境》开荒两周，我整理了这份不踩坑的新手路线》。', 'LIKE_POST:6:1', DATE_SUB(NOW(), INTERVAL 1200 MINUTE)),
  (6, 1, 118, 'LIKE_POST', '点赞他人', 'POST', '9', '点赞帖子《画了一张《风之旅人》同人：如果风也有形状》。', 'LIKE_POST:6:9', DATE_SUB(NOW(), INTERVAL 200 MINUTE)),
  (6, 5, 123, 'PUBLISH_POST', '发布帖子', 'POST', '7', '发布帖子《星海边境新版本「潮汐回响」支线全收集路线（持续更新）》奖励。', 'PUBLISH_POST:7', DATE_SUB(NOW(), INTERVAL 55 MINUTE));

INSERT INTO `daily_checkins` (`user_id`, `checkin_date`, `points`, `created_at`) VALUES
  (1, DATE(DATE_SUB(NOW(), INTERVAL 20000 MINUTE)), 10, DATE_SUB(NOW(), INTERVAL 20000 MINUTE)),
  (1, DATE(DATE_SUB(NOW(), INTERVAL 18560 MINUTE)), 10, DATE_SUB(NOW(), INTERVAL 18560 MINUTE)),
  (2, DATE(DATE_SUB(NOW(), INTERVAL 10100 MINUTE)), 10, DATE_SUB(NOW(), INTERVAL 10100 MINUTE)),
  (2, DATE(DATE_SUB(NOW(), INTERVAL 8660 MINUTE)), 10, DATE_SUB(NOW(), INTERVAL 8660 MINUTE)),
  (2, DATE(DATE_SUB(NOW(), INTERVAL 7220 MINUTE)), 10, DATE_SUB(NOW(), INTERVAL 7220 MINUTE)),
  (2, DATE(DATE_SUB(NOW(), INTERVAL 5780 MINUTE)), 10, DATE_SUB(NOW(), INTERVAL 5780 MINUTE)),
  (2, DATE(DATE_SUB(NOW(), INTERVAL 4340 MINUTE)), 10, DATE_SUB(NOW(), INTERVAL 4340 MINUTE)),
  (3, DATE(DATE_SUB(NOW(), INTERVAL 9000 MINUTE)), 10, DATE_SUB(NOW(), INTERVAL 9000 MINUTE)),
  (3, DATE(DATE_SUB(NOW(), INTERVAL 7560 MINUTE)), 10, DATE_SUB(NOW(), INTERVAL 7560 MINUTE)),
  (3, DATE(DATE_SUB(NOW(), INTERVAL 4500 MINUTE)), 10, DATE_SUB(NOW(), INTERVAL 4500 MINUTE)),
  (4, DATE(DATE_SUB(NOW(), INTERVAL 9600 MINUTE)), 10, DATE_SUB(NOW(), INTERVAL 9600 MINUTE)),
  (4, DATE(DATE_SUB(NOW(), INTERVAL 8160 MINUTE)), 10, DATE_SUB(NOW(), INTERVAL 8160 MINUTE)),
  (4, DATE(DATE_SUB(NOW(), INTERVAL 6720 MINUTE)), 10, DATE_SUB(NOW(), INTERVAL 6720 MINUTE)),
  (4, DATE(DATE_SUB(NOW(), INTERVAL 5000 MINUTE)), 10, DATE_SUB(NOW(), INTERVAL 5000 MINUTE)),
  (5, DATE(DATE_SUB(NOW(), INTERVAL 7000 MINUTE)), 10, DATE_SUB(NOW(), INTERVAL 7000 MINUTE)),
  (5, DATE(DATE_SUB(NOW(), INTERVAL 5560 MINUTE)), 10, DATE_SUB(NOW(), INTERVAL 5560 MINUTE)),
  (6, DATE(DATE_SUB(NOW(), INTERVAL 3500 MINUTE)), 10, DATE_SUB(NOW(), INTERVAL 3500 MINUTE)),
  (7, DATE(DATE_SUB(NOW(), INTERVAL 15000 MINUTE)), 10, DATE_SUB(NOW(), INTERVAL 15000 MINUTE));

INSERT INTO `products` (`id`, `name`, `type`, `description`, `price`, `icon`, `style_key`, `stock`, `status`, `sort_order`, `created_at`, `updated_at`) VALUES
  (1, '星海旅人', 'TITLE', '把星海间的浪漫别在名字旁，低调又特别。', 120, '✦', 'violet', 499, 'ON_SALE', 10, DATE_SUB(NOW(), INTERVAL 46000 MINUTE), DATE_SUB(NOW(), INTERVAL 46000 MINUTE)),
  (2, '攻略大师', 'TITLE', '金色称号，献给每一位乐于分享经验的玩家。', 160, '◆', 'amber', 499, 'ON_SALE', 20, DATE_SUB(NOW(), INTERVAL 46000 MINUTE), DATE_SUB(NOW(), INTERVAL 46000 MINUTE)),
  (3, '霓虹夜行者', 'TITLE', '来自赛博夜色的独特标识，冷峻又醒目。', 180, '◈', 'cyan', 500, 'ON_SALE', 30, DATE_SUB(NOW(), INTERVAL 46000 MINUTE), DATE_SUB(NOW(), INTERVAL 46000 MINUTE)),
  (4, '初心冒险家', 'BADGE', '每一位冒险者的起点，记录你来到社区的第一天。', 60, '✧', 'mint', 499, 'ON_SALE', 40, DATE_SUB(NOW(), INTERVAL 46000 MINUTE), DATE_SUB(NOW(), INTERVAL 46000 MINUTE)),
  (5, '人气之星', 'BADGE', '闪耀在社区里的明星徽章，为有趣的灵魂点亮。', 100, '★', 'gold', 499, 'ON_SALE', 50, DATE_SUB(NOW(), INTERVAL 46000 MINUTE), DATE_SUB(NOW(), INTERVAL 46000 MINUTE)),
  (6, '派对发起人', 'BADGE', '为每一次开黑与相聚举杯，车队灵魂人物专属。', 80, '♪', 'rose', 499, 'ON_SALE', 60, DATE_SUB(NOW(), INTERVAL 46000 MINUTE), DATE_SUB(NOW(), INTERVAL 46000 MINUTE)),
  (7, '摸鱼艺术家', 'TITLE', '认真游戏，也认真休息。送给懂得松弛感的你。', 90, '☁', 'mint', 500, 'ON_SALE', 70, DATE_SUB(NOW(), INTERVAL 46000 MINUTE), DATE_SUB(NOW(), INTERVAL 46000 MINUTE)),
  (8, '攻略猎人', 'BADGE', '敏锐发现每一个隐藏机制，属于探索者的徽章。', 140, '⌖', 'cyan', 500, 'ON_SALE', 80, DATE_SUB(NOW(), INTERVAL 46000 MINUTE), DATE_SUB(NOW(), INTERVAL 46000 MINUTE));

INSERT INTO `mall_orders` (`id`, `order_no`, `user_id`, `product_id`, `product_name`, `product_type`, `unit_price`, `quantity`, `total_points`, `status`, `created_at`) VALUES
  (1, 'GS2026000001', 1, 1, '星海旅人', 'TITLE', 120, 1, 120, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 17000 MINUTE)),
  (2, 'GS2026000002', 1, 5, '人气之星', 'BADGE', 100, 1, 100, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 16000 MINUTE)),
  (3, 'GS2026000003', 4, 4, '初心冒险家', 'BADGE', 60, 1, 60, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 900 MINUTE)),
  (4, 'GS2026000004', 3, 6, '派对发起人', 'BADGE', 80, 1, 80, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 700 MINUTE)),
  (5, 'GS2026000005', 2, 2, '攻略大师', 'TITLE', 160, 1, 160, 'COMPLETED', DATE_SUB(NOW(), INTERVAL 600 MINUTE));

INSERT INTO `user_decorations` (`user_id`, `product_id`, `order_id`, `is_equipped`, `acquired_at`, `equipped_at`) VALUES
  (1, 1, 1, 1, DATE_SUB(NOW(), INTERVAL 17000 MINUTE), DATE_SUB(NOW(), INTERVAL 17000 MINUTE)),
  (1, 5, 2, 1, DATE_SUB(NOW(), INTERVAL 16000 MINUTE), DATE_SUB(NOW(), INTERVAL 16000 MINUTE)),
  (4, 4, 3, 1, DATE_SUB(NOW(), INTERVAL 900 MINUTE), DATE_SUB(NOW(), INTERVAL 900 MINUTE)),
  (3, 6, 4, 1, DATE_SUB(NOW(), INTERVAL 700 MINUTE), DATE_SUB(NOW(), INTERVAL 700 MINUTE)),
  (2, 2, 5, 1, DATE_SUB(NOW(), INTERVAL 600 MINUTE), DATE_SUB(NOW(), INTERVAL 600 MINUTE));

INSERT INTO `notifications` (`user_id`, `actor_id`, `category`, `type`, `title`, `content`, `link_url`, `biz_type`, `biz_id`, `is_read`, `read_at`, `created_at`) VALUES
  (2, NULL, 'SYSTEM', 'PLATFORM_NOTICE', '欢迎来到星游社，一起把热爱写成社区', '这里可以分享攻略、寻找队友、记录你的游戏日常。请友善交流，不发布广告与人身攻击内容。完成每日签到、发帖和互动都可以获得积分，去积分商城挑选喜欢的称号与勋章吧。', '/posts', 'NOTICE', 'WELCOME', 1, DATE_SUB(NOW(), INTERVAL 10075 MINUTE), DATE_SUB(NOW(), INTERVAL 10080 MINUTE)),
  (3, NULL, 'SYSTEM', 'PLATFORM_NOTICE', '欢迎来到星游社，一起把热爱写成社区', '这里可以分享攻略、寻找队友、记录你的游戏日常。请友善交流，不发布广告与人身攻击内容。完成每日签到、发帖和互动都可以获得积分，去积分商城挑选喜欢的称号与勋章吧。', '/posts', 'NOTICE', 'WELCOME', 1, DATE_SUB(NOW(), INTERVAL 10075 MINUTE), DATE_SUB(NOW(), INTERVAL 10080 MINUTE)),
  (4, NULL, 'SYSTEM', 'PLATFORM_NOTICE', '欢迎来到星游社，一起把热爱写成社区', '这里可以分享攻略、寻找队友、记录你的游戏日常。请友善交流，不发布广告与人身攻击内容。完成每日签到、发帖和互动都可以获得积分，去积分商城挑选喜欢的称号与勋章吧。', '/posts', 'NOTICE', 'WELCOME', 1, DATE_SUB(NOW(), INTERVAL 10075 MINUTE), DATE_SUB(NOW(), INTERVAL 10080 MINUTE)),
  (5, NULL, 'SYSTEM', 'PLATFORM_NOTICE', '欢迎来到星游社，一起把热爱写成社区', '这里可以分享攻略、寻找队友、记录你的游戏日常。请友善交流，不发布广告与人身攻击内容。完成每日签到、发帖和互动都可以获得积分，去积分商城挑选喜欢的称号与勋章吧。', '/posts', 'NOTICE', 'WELCOME', 1, DATE_SUB(NOW(), INTERVAL 10075 MINUTE), DATE_SUB(NOW(), INTERVAL 10080 MINUTE)),
  (6, NULL, 'SYSTEM', 'PLATFORM_NOTICE', '欢迎来到星游社，一起把热爱写成社区', '这里可以分享攻略、寻找队友、记录你的游戏日常。请友善交流，不发布广告与人身攻击内容。完成每日签到、发帖和互动都可以获得积分，去积分商城挑选喜欢的称号与勋章吧。', '/posts', 'NOTICE', 'WELCOME', 0, NULL, DATE_SUB(NOW(), INTERVAL 10080 MINUTE)),
  (7, NULL, 'SYSTEM', 'PLATFORM_NOTICE', '欢迎来到星游社，一起把热爱写成社区', '这里可以分享攻略、寻找队友、记录你的游戏日常。请友善交流，不发布广告与人身攻击内容。完成每日签到、发帖和互动都可以获得积分，去积分商城挑选喜欢的称号与勋章吧。', '/posts', 'NOTICE', 'WELCOME', 1, DATE_SUB(NOW(), INTERVAL 10075 MINUTE), DATE_SUB(NOW(), INTERVAL 10080 MINUTE)),
  (2, NULL, 'SYSTEM', 'POST_APPROVED', '帖子审核通过', '你的帖子《《星海边境》开荒两周，我整理了这份不踩坑的新手路线》已通过审核，现在可以在社区公开展示了。', '/post?id=1', 'POST', '1', 1, DATE_SUB(NOW(), INTERVAL 8415 MINUTE), DATE_SUB(NOW(), INTERVAL 8420 MINUTE)),
  (2, 3, 'INTERACTION', 'POST_LIKED', '你的帖子收到了新的点赞', '陈默不沉默 赞了你的帖子《《星海边境》开荒两周，我整理了这份不踩坑的新手路线》。', '/post?id=1', 'POST', '1', 1, DATE_SUB(NOW(), INTERVAL 7995 MINUTE), DATE_SUB(NOW(), INTERVAL 8000 MINUTE)),
  (2, 4, 'INTERACTION', 'POST_LIKED', '你的帖子收到了新的点赞', '麻薯团子 赞了你的帖子《《星海边境》开荒两周，我整理了这份不踩坑的新手路线》。', '/post?id=1', 'POST', '1', 1, DATE_SUB(NOW(), INTERVAL 7595 MINUTE), DATE_SUB(NOW(), INTERVAL 7600 MINUTE)),
  (2, 5, 'INTERACTION', 'POST_LIKED', '你的帖子收到了新的点赞', '北风过境 赞了你的帖子《《星海边境》开荒两周，我整理了这份不踩坑的新手路线》。', '/post?id=1', 'POST', '1', 1, DATE_SUB(NOW(), INTERVAL 6495 MINUTE), DATE_SUB(NOW(), INTERVAL 6500 MINUTE)),
  (2, 3, 'INTERACTION', 'NEW_FOLLOWER', '你有了一位新粉丝', '陈默不沉默 关注了你，去和 TA 打个招呼吧。', '/user?id=3', 'USER', '2', 1, DATE_SUB(NOW(), INTERVAL 5795 MINUTE), DATE_SUB(NOW(), INTERVAL 5800 MINUTE)),
  (2, 3, 'INTERACTION', 'POST_COMMENT', '你的帖子收到了新评论', '陈默不沉默 评论了《《星海边境》开荒两周，我整理了这份不踩坑的新手路线》：刚好准备入坑，这份路线太及时了！想问一下第三章的隐藏补给点需要什么前置吗？', '/post?id=1#comment-1', 'COMMENT', '1', 1, DATE_SUB(NOW(), INTERVAL 5755 MINUTE), DATE_SUB(NOW(), INTERVAL 5760 MINUTE)),
  (3, NULL, 'SYSTEM', 'POST_APPROVED', '帖子审核通过', '你的帖子《周末开黑车队招人｜主玩辅助，脾气好不压力》已通过审核，现在可以在社区公开展示了。', '/post?id=2', 'POST', '2', 1, DATE_SUB(NOW(), INTERVAL 5635 MINUTE), DATE_SUB(NOW(), INTERVAL 5640 MINUTE)),
  (3, 2, 'INTERACTION', 'COMMENT_REPLY', '有人回复了你的评论', '林间小鱼 回复了你：不需要前置，沿着灯塔右侧的断桥跳下去就能看到，记得带两个氧气罐～', '/post?id=1#comment-2', 'COMMENT', '2', 1, DATE_SUB(NOW(), INTERVAL 5595 MINUTE), DATE_SUB(NOW(), INTERVAL 5600 MINUTE)),
  (2, 3, 'INTERACTION', 'COMMENT_REPLY', '有人回复了你的评论', '陈默不沉默 回复了你：收到！今晚就去试试，谢谢鱼姐！', '/post?id=1#comment-3', 'COMMENT', '3', 1, DATE_SUB(NOW(), INTERVAL 5475 MINUTE), DATE_SUB(NOW(), INTERVAL 5480 MINUTE)),
  (3, 2, 'INTERACTION', 'POST_LIKED', '你的帖子收到了新的点赞', '林间小鱼 赞了你的帖子《周末开黑车队招人｜主玩辅助，脾气好不压力》。', '/post?id=2', 'POST', '2', 1, DATE_SUB(NOW(), INTERVAL 5395 MINUTE), DATE_SUB(NOW(), INTERVAL 5400 MINUTE)),
  (3, 4, 'INTERACTION', 'POST_LIKED', '你的帖子收到了新的点赞', '麻薯团子 赞了你的帖子《周末开黑车队招人｜主玩辅助，脾气好不压力》。', '/post?id=2', 'POST', '2', 1, DATE_SUB(NOW(), INTERVAL 4995 MINUTE), DATE_SUB(NOW(), INTERVAL 5000 MINUTE)),
  (2, 4, 'INTERACTION', 'NEW_FOLLOWER', '你有了一位新粉丝', '麻薯团子 关注了你，去和 TA 打个招呼吧。', '/user?id=4', 'USER', '2', 0, NULL, DATE_SUB(NOW(), INTERVAL 4896 MINUTE)),
  (3, 5, 'INTERACTION', 'POST_COMMENT', '你的帖子收到了新评论', '北风过境 评论了《周末开黑车队招人｜主玩辅助，脾气好不压力》：周末晚上八点有空，主玩输出，可以来吗？', '/post?id=2#comment-5', 'COMMENT', '5', 1, DATE_SUB(NOW(), INTERVAL 4435 MINUTE), DATE_SUB(NOW(), INTERVAL 4440 MINUTE)),
  (2, 4, 'INTERACTION', 'POST_COMMENT', '你的帖子收到了新评论', '麻薯团子 评论了《《星海边境》开荒两周，我整理了这份不踩坑的新手路线》：已收藏，周末开荒就照着这个走。', '/post?id=1#comment-4', 'COMMENT', '4', 1, DATE_SUB(NOW(), INTERVAL 4315 MINUTE), DATE_SUB(NOW(), INTERVAL 4320 MINUTE)),
  (4, NULL, 'SYSTEM', 'POST_APPROVED', '帖子审核通过', '你的帖子《今年最让我惊喜的独立游戏：一场写给旧时光的情书》已通过审核，现在可以在社区公开展示了。', '/post?id=3', 'POST', '3', 1, DATE_SUB(NOW(), INTERVAL 4195 MINUTE), DATE_SUB(NOW(), INTERVAL 4200 MINUTE)),
  (5, 3, 'INTERACTION', 'COMMENT_REPLY', '有人回复了你的评论', '陈默不沉默 回复了你：当然可以，缺的就是输出位，先加个关注～', '/post?id=2#comment-6', 'COMMENT', '6', 1, DATE_SUB(NOW(), INTERVAL 4195 MINUTE), DATE_SUB(NOW(), INTERVAL 4200 MINUTE)),
  (4, 2, 'INTERACTION', 'POST_LIKED', '你的帖子收到了新的点赞', '林间小鱼 赞了你的帖子《今年最让我惊喜的独立游戏：一场写给旧时光的情书》。', '/post?id=3', 'POST', '3', 1, DATE_SUB(NOW(), INTERVAL 3995 MINUTE), DATE_SUB(NOW(), INTERVAL 4000 MINUTE)),
  (3, 5, 'INTERACTION', 'POST_LIKED', '你的帖子收到了新的点赞', '北风过境 赞了你的帖子《周末开黑车队招人｜主玩辅助，脾气好不压力》。', '/post?id=2', 'POST', '2', 1, DATE_SUB(NOW(), INTERVAL 3895 MINUTE), DATE_SUB(NOW(), INTERVAL 3900 MINUTE)),
  (3, 5, 'INTERACTION', 'NEW_FOLLOWER', '你有了一位新粉丝', '北风过境 关注了你，去和 TA 打个招呼吧。', '/user?id=5', 'USER', '3', 0, NULL, DATE_SUB(NOW(), INTERVAL 3888 MINUTE)),
  (4, 3, 'INTERACTION', 'POST_LIKED', '你的帖子收到了新的点赞', '陈默不沉默 赞了你的帖子《今年最让我惊喜的独立游戏：一场写给旧时光的情书》。', '/post?id=3', 'POST', '3', 1, DATE_SUB(NOW(), INTERVAL 3595 MINUTE), DATE_SUB(NOW(), INTERVAL 3600 MINUTE)),
  (4, 2, 'INTERACTION', 'NEW_FOLLOWER', '你有了一位新粉丝', '林间小鱼 关注了你，去和 TA 打个招呼吧。', '/user?id=2', 'USER', '4', 0, NULL, DATE_SUB(NOW(), INTERVAL 3600 MINUTE)),
  (2, 5, 'INTERACTION', 'NEW_FOLLOWER', '你有了一位新粉丝', '北风过境 关注了你，去和 TA 打个招呼吧。', '/user?id=5', 'USER', '2', 0, NULL, DATE_SUB(NOW(), INTERVAL 3500 MINUTE)),
  (4, 5, 'INTERACTION', 'POST_LIKED', '你的帖子收到了新的点赞', '北风过境 赞了你的帖子《今年最让我惊喜的独立游戏：一场写给旧时光的情书》。', '/post?id=3', 'POST', '3', 1, DATE_SUB(NOW(), INTERVAL 3295 MINUTE), DATE_SUB(NOW(), INTERVAL 3300 MINUTE)),
  (4, 2, 'INTERACTION', 'POST_COMMENT', '你的帖子收到了新评论', '林间小鱼 评论了《今年最让我惊喜的独立游戏：一场写给旧时光的情书》：玩到结局那一段真的鼻子一酸，配乐太犯规了。', '/post?id=3#comment-7', 'COMMENT', '7', 1, DATE_SUB(NOW(), INTERVAL 3163 MINUTE), DATE_SUB(NOW(), INTERVAL 3168 MINUTE)),
  (2, 4, 'INTERACTION', 'COMMENT_REPLY', '有人回复了你的评论', '麻薯团子 回复了你：我也是！尤其是最后一幕钢琴响起来的时候。', '/post?id=3#comment-8', 'COMMENT', '8', 1, DATE_SUB(NOW(), INTERVAL 2995 MINUTE), DATE_SUB(NOW(), INTERVAL 3000 MINUTE)),
  (4, 7, 'INTERACTION', 'POST_COMMENT', '你的帖子收到了新评论', '幽灵玩家 评论了《今年最让我惊喜的独立游戏：一场写给旧时光的情书》：这游戏画面也就那样，吹的人是不是没玩过好游戏？', '/post?id=3#comment-12', 'COMMENT', '12', 1, DATE_SUB(NOW(), INTERVAL 2875 MINUTE), DATE_SUB(NOW(), INTERVAL 2880 MINUTE)),
  (5, NULL, 'SYSTEM', 'POST_APPROVED', '帖子审核通过', '你的帖子《手残党也能冲！深渊 12 层低配阵容与走位细节》已通过审核，现在可以在社区公开展示了。', '/post?id=4', 'POST', '4', 0, NULL, DATE_SUB(NOW(), INTERVAL 2700 MINUTE)),
  (5, 2, 'INTERACTION', 'POST_LIKED', '你的帖子收到了新的点赞', '林间小鱼 赞了你的帖子《手残党也能冲！深渊 12 层低配阵容与走位细节》。', '/post?id=4', 'POST', '4', 1, DATE_SUB(NOW(), INTERVAL 2495 MINUTE), DATE_SUB(NOW(), INTERVAL 2500 MINUTE)),
  (5, 3, 'INTERACTION', 'POST_LIKED', '你的帖子收到了新的点赞', '陈默不沉默 赞了你的帖子《手残党也能冲！深渊 12 层低配阵容与走位细节》。', '/post?id=4', 'POST', '4', 1, DATE_SUB(NOW(), INTERVAL 2195 MINUTE), DATE_SUB(NOW(), INTERVAL 2200 MINUTE)),
  (2, 6, 'INTERACTION', 'NEW_FOLLOWER', '你有了一位新粉丝', '夜猫子阿七 关注了你，去和 TA 打个招呼吧。', '/user?id=6', 'USER', '2', 0, NULL, DATE_SUB(NOW(), INTERVAL 2016 MINUTE)),
  (1, NULL, 'SYSTEM', 'PLATFORM_NOTICE', '装扮商城上新｜全新称号与勋章已上架', '「霓虹夜行者」称号、「摸鱼艺术家」称号与「攻略猎人」勋章现已上架积分商城。快去看看有没有适合你的个性装扮吧。', '/mall', 'NOTICE', 'NEW_ARRIVALS', 1, DATE_SUB(NOW(), INTERVAL 1495 MINUTE), DATE_SUB(NOW(), INTERVAL 1500 MINUTE)),
  (2, NULL, 'SYSTEM', 'PLATFORM_NOTICE', '装扮商城上新｜全新称号与勋章已上架', '「霓虹夜行者」称号、「摸鱼艺术家」称号与「攻略猎人」勋章现已上架积分商城。快去看看有没有适合你的个性装扮吧。', '/mall', 'NOTICE', 'NEW_ARRIVALS', 0, NULL, DATE_SUB(NOW(), INTERVAL 1500 MINUTE)),
  (3, NULL, 'SYSTEM', 'PLATFORM_NOTICE', '装扮商城上新｜全新称号与勋章已上架', '「霓虹夜行者」称号、「摸鱼艺术家」称号与「攻略猎人」勋章现已上架积分商城。快去看看有没有适合你的个性装扮吧。', '/mall', 'NOTICE', 'NEW_ARRIVALS', 1, DATE_SUB(NOW(), INTERVAL 1495 MINUTE), DATE_SUB(NOW(), INTERVAL 1500 MINUTE)),
  (4, NULL, 'SYSTEM', 'PLATFORM_NOTICE', '装扮商城上新｜全新称号与勋章已上架', '「霓虹夜行者」称号、「摸鱼艺术家」称号与「攻略猎人」勋章现已上架积分商城。快去看看有没有适合你的个性装扮吧。', '/mall', 'NOTICE', 'NEW_ARRIVALS', 0, NULL, DATE_SUB(NOW(), INTERVAL 1500 MINUTE)),
  (5, NULL, 'SYSTEM', 'PLATFORM_NOTICE', '装扮商城上新｜全新称号与勋章已上架', '「霓虹夜行者」称号、「摸鱼艺术家」称号与「攻略猎人」勋章现已上架积分商城。快去看看有没有适合你的个性装扮吧。', '/mall', 'NOTICE', 'NEW_ARRIVALS', 0, NULL, DATE_SUB(NOW(), INTERVAL 1500 MINUTE)),
  (6, NULL, 'SYSTEM', 'PLATFORM_NOTICE', '装扮商城上新｜全新称号与勋章已上架', '「霓虹夜行者」称号、「摸鱼艺术家」称号与「攻略猎人」勋章现已上架积分商城。快去看看有没有适合你的个性装扮吧。', '/mall', 'NOTICE', 'NEW_ARRIVALS', 0, NULL, DATE_SUB(NOW(), INTERVAL 1500 MINUTE)),
  (5, 4, 'INTERACTION', 'POST_LIKED', '你的帖子收到了新的点赞', '麻薯团子 赞了你的帖子《手残党也能冲！深渊 12 层低配阵容与走位细节》。', '/post?id=4', 'POST', '4', 1, DATE_SUB(NOW(), INTERVAL 1495 MINUTE), DATE_SUB(NOW(), INTERVAL 1500 MINUTE)),
  (2, NULL, 'SYSTEM', 'POST_APPROVED', '帖子审核通过', '你的帖子《桌面改造计划：百元预算也能拥有的氛围感电竞角》已通过审核，现在可以在社区公开展示了。', '/post?id=5', 'POST', '5', 0, NULL, DATE_SUB(NOW(), INTERVAL 1440 MINUTE)),
  (5, 4, 'INTERACTION', 'POST_COMMENT', '你的帖子收到了新评论', '麻薯团子 评论了《手残党也能冲！深渊 12 层低配阵容与走位细节》：低配阵容也能过！我的辅助终于不用坐冷板凳了。', '/post?id=4#comment-9', 'COMMENT', '9', 0, NULL, DATE_SUB(NOW(), INTERVAL 1440 MINUTE)),
  (7, NULL, 'SYSTEM', 'REPORT_RESULT', '评论违规处理通知', '你发布的评论经管理员复核被认定违反社区规范，评论已被移除，并扣除 20 积分、暂停评论权限 7 天。请共同维护友善的交流氛围。', '/notifications', 'COMMENT', '12', 0, NULL, DATE_SUB(NOW(), INTERVAL 1440 MINUTE)),
  (4, 6, 'INTERACTION', 'POST_LIKED', '你的帖子收到了新的点赞', '夜猫子阿七 赞了你的帖子《今年最让我惊喜的独立游戏：一场写给旧时光的情书》。', '/post?id=3', 'POST', '3', 1, DATE_SUB(NOW(), INTERVAL 1395 MINUTE), DATE_SUB(NOW(), INTERVAL 1400 MINUTE)),
  (2, 3, 'INTERACTION', 'POST_LIKED', '你的帖子收到了新的点赞', '陈默不沉默 赞了你的帖子《桌面改造计划：百元预算也能拥有的氛围感电竞角》。', '/post?id=5', 'POST', '5', 0, NULL, DATE_SUB(NOW(), INTERVAL 1300 MINUTE)),
  (6, NULL, 'SYSTEM', 'POST_REJECTED', '帖子未通过审核', '你的帖子《随便发点东西》未通过审核，原因：标题和正文信息过于简略，请补充具体内容后重新提交。 你可以修改后再次提交审核。', '/my/posts', 'POST', '8', 0, NULL, DATE_SUB(NOW(), INTERVAL 1240 MINUTE)),
  (2, 6, 'INTERACTION', 'POST_LIKED', '你的帖子收到了新的点赞', '夜猫子阿七 赞了你的帖子《《星海边境》开荒两周，我整理了这份不踩坑的新手路线》。', '/post?id=1', 'POST', '1', 0, NULL, DATE_SUB(NOW(), INTERVAL 1200 MINUTE)),
  (2, 4, 'INTERACTION', 'POST_LIKED', '你的帖子收到了新的点赞', '麻薯团子 赞了你的帖子《桌面改造计划：百元预算也能拥有的氛围感电竞角》。', '/post?id=5', 'POST', '5', 0, NULL, DATE_SUB(NOW(), INTERVAL 1100 MINUTE)),
  (2, 5, 'INTERACTION', 'POST_LIKED', '你的帖子收到了新的点赞', '北风过境 赞了你的帖子《桌面改造计划：百元预算也能拥有的氛围感电竞角》。', '/post?id=5', 'POST', '5', 0, NULL, DATE_SUB(NOW(), INTERVAL 800 MINUTE)),
  (4, NULL, 'SYSTEM', 'POST_APPROVED', '帖子审核通过', '你的帖子《画了一张《风之旅人》同人：如果风也有形状》已通过审核，现在可以在社区公开展示了。', '/post?id=9', 'POST', '9', 0, NULL, DATE_SUB(NOW(), INTERVAL 480 MINUTE)),
  (4, 2, 'INTERACTION', 'POST_LIKED', '你的帖子收到了新的点赞', '林间小鱼 赞了你的帖子《画了一张《风之旅人》同人：如果风也有形状》。', '/post?id=9', 'POST', '9', 0, NULL, DATE_SUB(NOW(), INTERVAL 420 MINUTE)),
  (4, 6, 'INTERACTION', 'POST_COMMENT', '你的帖子收到了新评论', '夜猫子阿七 评论了《画了一张《风之旅人》同人：如果风也有形状》：配色好温柔，已设为壁纸。', '/post?id=9#comment-10', 'COMMENT', '10', 0, NULL, DATE_SUB(NOW(), INTERVAL 360 MINUTE)),
  (4, 5, 'INTERACTION', 'POST_LIKED', '你的帖子收到了新的点赞', '北风过境 赞了你的帖子《画了一张《风之旅人》同人：如果风也有形状》。', '/post?id=9', 'POST', '9', 0, NULL, DATE_SUB(NOW(), INTERVAL 300 MINUTE)),
  (4, 6, 'INTERACTION', 'POST_LIKED', '你的帖子收到了新的点赞', '夜猫子阿七 赞了你的帖子《画了一张《风之旅人》同人：如果风也有形状》。', '/post?id=9', 'POST', '9', 0, NULL, DATE_SUB(NOW(), INTERVAL 200 MINUTE)),
  (3, 6, 'INTERACTION', 'POST_COMMENT', '你的帖子收到了新评论', '夜猫子阿七 评论了《周末开黑车队招人｜主玩辅助，脾气好不压力》：这车队看起来也不怎么样，别浪费时间了，想上分还是找代练吧。', '/post?id=2#comment-11', 'COMMENT', '11', 0, NULL, DATE_SUB(NOW(), INTERVAL 120 MINUTE));

INSERT INTO `moderation_logs` (`admin_id`, `target_type`, `target_id`, `action`, `detail`, `created_at`) VALUES
  (1, 'POST', 1, 'APPROVE_POST', '审核通过，公开展示。', DATE_SUB(NOW(), INTERVAL 8420 MINUTE)),
  (1, 'POST', 2, 'APPROVE_POST', '审核通过，公开展示。', DATE_SUB(NOW(), INTERVAL 5640 MINUTE)),
  (1, 'POST', 3, 'APPROVE_POST', '审核通过，公开展示。', DATE_SUB(NOW(), INTERVAL 4200 MINUTE)),
  (1, 'POST', 4, 'APPROVE_POST', '审核通过，公开展示。', DATE_SUB(NOW(), INTERVAL 2700 MINUTE)),
  (1, 'POST', 5, 'APPROVE_POST', '审核通过，公开展示。', DATE_SUB(NOW(), INTERVAL 1440 MINUTE)),
  (1, 'COMMENT', 12, 'REPORT_BAN', '举报成立：评论包含贬低其他玩家的言论，移除评论并封禁评论权限 7 天。', DATE_SUB(NOW(), INTERVAL 1440 MINUTE)),
  (1, 'POST', 8, 'REJECT_POST', '审核驳回：标题和正文信息过于简略，请补充具体内容后重新提交。', DATE_SUB(NOW(), INTERVAL 1240 MINUTE)),
  (1, 'USER', 7, 'DISABLE_USER', '多次发布不当言论，停用账号。', DATE_SUB(NOW(), INTERVAL 600 MINUTE)),
  (1, 'POST', 9, 'APPROVE_POST', '审核通过，公开展示。', DATE_SUB(NOW(), INTERVAL 480 MINUTE));


COMMIT;

-- 演示数据校验：各用户当前积分应与其最后一条积分流水的 balance_after 一致。
-- SELECT u.id, u.username, u.points, l.balance_after
-- FROM users u JOIN point_ledgers l ON l.id = (
--   SELECT MAX(id) FROM point_ledgers WHERE user_id = u.id
-- ) ORDER BY u.id;
