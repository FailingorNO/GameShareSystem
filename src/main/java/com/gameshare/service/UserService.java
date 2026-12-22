package com.gameshare.service;

import com.gameshare.dao.ProductDao;
import com.gameshare.dao.UserDao;
import com.gameshare.entity.Page;
import com.gameshare.entity.Product;
import com.gameshare.entity.User;
import com.gameshare.util.BizException;
import com.gameshare.util.Database;
import com.gameshare.util.PasswordUtil;
import com.gameshare.util.ValidationUtil;

import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;
import java.util.Locale;

/** 用户中心：注册、登录、资料、密码、关注与公开资料。 */
public class UserService {
    private final UserDao userDao = new UserDao();
    private final ProductDao productDao = new ProductDao();
    private final PointsService pointsService = new PointsService();
    private final NotificationService notificationService = new NotificationService();

    public static class LoginOutcome {
        private final long userId;
        private final int tokenVersion;
        private final int firstLoginBonus;
        private final String nickname;
        private final String role;

        public LoginOutcome(long userId, int tokenVersion, int firstLoginBonus, String nickname, String role) {
            this.userId = userId;
            this.tokenVersion = tokenVersion;
            this.firstLoginBonus = firstLoginBonus;
            this.nickname = nickname;
            this.role = role;
        }

        public long getUserId() {
            return userId;
        }

        public int getTokenVersion() {
            return tokenVersion;
        }

        public int getFirstLoginBonus() {
            return firstLoginBonus;
        }

        public String getNickname() {
            return nickname;
        }

        public String getRole() {
            return role;
        }
    }

    public static class FollowOutcome {
        private final boolean following;

        public FollowOutcome(boolean following) {
            this.following = following;
        }

        public boolean isFollowing() {
            return following;
        }
    }

    /** 查询用户当前佩戴的称号与勋章并写入展示字段。 */
    public void applyDecorations(Connection c, User user) throws SQLException {
        if (user == null) {
            return;
        }
        List<Product> equipped = productDao.listEquipped(c, user.getId());
        for (Product p : equipped) {
            if ("TITLE".equals(p.getType())) {
                user.setEquippedTitle(p.getName());
                user.setEquippedTitleIcon(p.getIcon());
                user.setEquippedTitleStyle(p.getStyleKey());
            } else if ("BADGE".equals(p.getType())) {
                user.setEquippedBadge(p.getName());
                user.setEquippedBadgeIcon(p.getIcon());
                user.setEquippedBadgeStyle(p.getStyleKey());
            }
        }
    }

    public User loadCurrentUser(long userId) {
        if (userId <= 0) {
            return null;
        }
        return Database.read(c -> {
            User user = userDao.findById(c, userId);
            applyDecorations(c, user);
            return user;
        });
    }

    public User getProfile(long userId) {
        return loadCurrentUser(userId);
    }

    public long register(String username, String nickname, String email, String password, String confirmPassword) {
        String un = ValidationUtil.trim(username);
        if (!ValidationUtil.isValidUsername(un)) {
            throw new BizException("用户名需为 3 - 20 位字母、数字或下划线");
        }
        String nick = ValidationUtil.requireText(nickname, "昵称", 2, 24);
        String em = ValidationUtil.trim(email).toLowerCase(Locale.ROOT);
        if (!ValidationUtil.isValidEmail(em)) {
            throw new BizException("请输入正确的邮箱地址");
        }
        ValidationUtil.requirePassword(password);
        if (!password.equals(confirmPassword)) {
            throw new BizException("两次输入的密码不一致");
        }
        return Database.tx(c -> {
            if (userDao.existsUsername(c, un)) {
                throw new BizException("该用户名已被使用，换一个试试吧");
            }
            if (userDao.existsEmail(c, em)) {
                throw new BizException("该邮箱已被注册");
            }
            User user = new User();
            user.setUsername(un);
            user.setNickname(nick);
            user.setEmail(em);
            user.setPasswordHash(PasswordUtil.hash(password));
            user.setRole("USER");
            user.setBio("");
            user.setPoints(0);
            user.setStatus("ACTIVE");
            user.setFirstLoginRewarded(false);
            return userDao.insert(c, user);
        });
    }

    /**
     * 登录成功时记录登录时间；新用户首次登录成功发放 100 积分并写入积分流水。
     */
    public LoginOutcome login(String login, String password) {
        String key = ValidationUtil.trim(login);
        if (key.isEmpty() || password == null || password.isEmpty()) {
            throw new BizException("请输入用户名和密码");
        }
        return Database.tx(c -> {
            User user = userDao.findByLoginForUpdate(c, key);
            if (user == null || !PasswordUtil.verify(password, user.getPasswordHash())) {
                throw new BizException("用户名或密码不正确");
            }
            if (!"ACTIVE".equals(user.getStatus())) {
                throw new BizException("账号已被停用，请联系管理员");
            }
            userDao.touchLogin(c, user.getId());
            int bonus = 0;
            if (!user.isFirstLoginRewarded()) {
                bonus = pointsService.grant(c, user.getId(), PointsService.SOURCE_REGISTER,
                        "REGISTER_LOGIN:" + user.getId(), "USER", String.valueOf(user.getId()),
                        "首次注册并登录成功，赠送 100 积分。");
                userDao.markFirstLoginRewarded(c, user.getId());
            }
            return new LoginOutcome(user.getId(), user.getTokenVersion(), bonus, user.getNickname(), user.getRole());
        });
    }

    /** 重置密码（需验证当前密码）；token_version 自增使其他设备的旧会话失效。 */
    public int changePassword(long userId, String currentPassword, String newPassword, String confirmPassword) {
        return Database.tx(c -> {
            User user = userDao.lockById(c, userId);
            if (user == null) {
                throw new BizException("用户不存在，请重新登录");
            }
            if (!PasswordUtil.verify(currentPassword, user.getPasswordHash())) {
                throw new BizException("当前密码不正确");
            }
            ValidationUtil.requirePassword(newPassword);
            if (!newPassword.equals(confirmPassword)) {
                throw new BizException("两次输入的新密码不一致");
            }
            if (PasswordUtil.verify(newPassword, user.getPasswordHash())) {
                throw new BizException("新密码不能与当前密码相同");
            }
            userDao.updatePassword(c, userId, PasswordUtil.hash(newPassword));
            User updated = userDao.findById(c, userId);
            return updated.getTokenVersion();
        });
    }

    public User updateProfile(long userId, String nickname, String email, String bio, String newAvatarUrl) {
        String nick = ValidationUtil.requireText(nickname, "昵称", 2, 24);
        String em = ValidationUtil.trim(email).toLowerCase(Locale.ROOT);
        if (!ValidationUtil.isValidEmail(em)) {
            throw new BizException("请输入正确的邮箱地址");
        }
        String safeBio = ValidationUtil.trim(bio);
        if (safeBio.length() > 300) {
            throw new BizException("个人简介最多 300 个字符");
        }
        return Database.tx(c -> {
            User user = userDao.lockById(c, userId);
            if (user == null) {
                throw new BizException("用户不存在，请重新登录");
            }
            User sameEmail = userDao.findByEmail(c, em);
            if (sameEmail != null && sameEmail.getId() != userId) {
                throw new BizException("该邮箱已被其他账号使用");
            }
            String avatar = (newAvatarUrl != null && !newAvatarUrl.isEmpty()) ? newAvatarUrl : user.getAvatarUrl();
            userDao.updateProfile(c, userId, nick, em, safeBio, avatar);
            User updated = userDao.findById(c, userId);
            applyDecorations(c, updated);
            return updated;
        });
    }

    public FollowOutcome toggleFollow(long followerId, long followeeId) {
        return Database.tx(c -> {
            if (followerId == followeeId) {
                throw new BizException("不能关注自己哦");
            }
            User follower = userDao.findById(c, followerId);
            if (follower == null || !"ACTIVE".equals(follower.getStatus())) {
                throw new BizException("登录状态已失效，请重新登录");
            }
            User target = userDao.lockById(c, followeeId);
            if (target == null || !"ACTIVE".equals(target.getStatus())) {
                throw new BizException("该用户不存在或暂不可关注");
            }
            if (userDao.isFollowing(c, followerId, followeeId)) {
                userDao.unfollow(c, followerId, followeeId);
                return new FollowOutcome(false);
            }
            int rows = userDao.follow(c, followerId, followeeId);
            if (rows > 0) {
                notificationService.newFollower(c, followeeId, followerId);
            }
            return new FollowOutcome(true);
        });
    }

    public boolean isFollowing(long followerId, long followeeId) {
        if (followerId <= 0) {
            return false;
        }
        return Database.read(c -> userDao.isFollowing(c, followerId, followeeId));
    }

    public int countFollowers(long userId) {
        return Database.read(c -> userDao.countFollowers(c, userId));
    }

    public int countFollowing(long userId) {
        return Database.read(c -> userDao.countFollowing(c, userId));
    }

    public List<User> topPlayers(int limit) {
        return Database.read(c -> {
            List<User> users = userDao.listTopUsers(c, limit);
            for (User u : users) {
                applyDecorations(c, u);
            }
            return users;
        });
    }

    public Page<User> listNormalUsers(String keyword, String status, int page, int pageSize) {
        return Database.read(c -> {
            long total = userDao.countNormalUsers(c, keyword, status);
            int totalPages = (int) Math.ceil((double) total / pageSize);
            int safePage = Math.max(1, Math.min(page, Math.max(1, totalPages)));
            List<User> list = userDao.listNormalUsers(c, keyword, status, pageSize, (safePage - 1) * pageSize);
            return new Page<>(list, safePage, pageSize, total);
        });
    }

    public List<User> listActiveNormalUsers() {
        return Database.read(userDao::listActiveNormalUsers);
    }
}
