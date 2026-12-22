package com.gameshare.service;

import com.gameshare.dao.PointsDao;
import com.gameshare.dao.UserDao;
import com.gameshare.entity.Page;
import com.gameshare.entity.PointsLedger;
import com.gameshare.entity.PointsRule;
import com.gameshare.entity.User;
import com.gameshare.util.BizException;
import com.gameshare.util.Database;
import com.gameshare.util.ValidationUtil;

import java.sql.Connection;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.YearMonth;
import java.time.ZoneId;
import java.util.List;

/**
 * 积分规则引擎：发分、签到、商城扣分、违规扣分都经过这里。
 * 统一使用用户行锁 + 幂等键 + 不可变流水，保证余额与流水一致。
 */
public class PointsService {
    public static final ZoneId ZONE = ZoneId.of("Asia/Shanghai");
    public static final String SOURCE_REGISTER = "REGISTER_LOGIN";
    public static final String SOURCE_CHECKIN = "DAILY_CHECKIN";
    public static final String SOURCE_POST = "PUBLISH_POST";
    public static final String SOURCE_LIKE = "LIKE_POST";
    public static final String SOURCE_POST_LIKED = "POST_LIKED";
    public static final String SOURCE_REDEEM = "MALL_REDEEM";
    public static final String SOURCE_PENALTY = "REPORT_PENALTY";

    private final PointsDao pointsDao = new PointsDao();
    private final UserDao userDao = new UserDao();

    public static LocalDate today() {
        return LocalDate.now(ZONE);
    }

    /**
     * 在调用方事务内按规则发分。返回本次实际发放的积分；规则关闭、达到每日上限、
     * 或幂等键已存在时返回 0。
     */
    public int grant(Connection c, long userId, String ruleCode, String idempotencyKey,
                     String bizType, String bizId, String description) throws SQLException {
        User user = userDao.lockById(c, userId);
        if (user == null) {
            return 0;
        }
        if (pointsDao.existsIdempotency(c, idempotencyKey)) {
            return 0;
        }
        PointsRule rule = pointsDao.findRule(c, ruleCode);
        if (rule == null || !rule.isEnabled() || rule.getPoints() <= 0) {
            return 0;
        }
        if (rule.getDailyLimit() != null
                && pointsDao.countAwardsToday(c, userId, ruleCode) >= rule.getDailyLimit()) {
            return 0;
        }
        int after = user.getPoints() + rule.getPoints();
        userDao.updatePoints(c, userId, after);
        PointsLedger ledger = new PointsLedger();
        ledger.setUserId(userId);
        ledger.setChangeAmount(rule.getPoints());
        ledger.setBalanceAfter(after);
        ledger.setSource(rule.getCode());
        ledger.setSourceLabel(rule.getName());
        ledger.setBizType(bizType);
        ledger.setBizId(bizId);
        ledger.setDescription(ValidationUtil.truncate(description, 240));
        ledger.setIdempotencyKey(idempotencyKey);
        pointsDao.insertLedger(c, ledger);
        return rule.getPoints();
    }

    /** 每日签到：同一用户同一自然日仅一次。 */
    public int checkIn(long userId) {
        return Database.tx(c -> {
            User user = userDao.lockById(c, userId);
            if (user == null) {
                throw new BizException("用户不存在，请重新登录");
            }
            PointsRule rule = pointsDao.findRule(c, SOURCE_CHECKIN);
            if (rule == null || !rule.isEnabled() || rule.getPoints() <= 0) {
                throw new BizException("签到活动暂未开放");
            }
            LocalDate date = today();
            if (pointsDao.hasCheckedIn(c, userId, date)) {
                throw new BizException("今天已经签到过啦，明天再来吧～");
            }
            pointsDao.insertCheckin(c, userId, date, rule.getPoints());
            int after = user.getPoints() + rule.getPoints();
            userDao.updatePoints(c, userId, after);
            PointsLedger ledger = new PointsLedger();
            ledger.setUserId(userId);
            ledger.setChangeAmount(rule.getPoints());
            ledger.setBalanceAfter(after);
            ledger.setSource(SOURCE_CHECKIN);
            ledger.setSourceLabel(rule.getName());
            ledger.setBizType("CHECKIN");
            ledger.setBizId(date.toString());
            ledger.setDescription("每日签到奖励（" + date + "）");
            ledger.setIdempotencyKey(SOURCE_CHECKIN + ":" + userId + ":" + date);
            pointsDao.insertLedger(c, ledger);
            return rule.getPoints();
        });
    }

    /** 积分商城兑换在调用方事务内扣分。 */
    public int debitForRedemption(Connection c, long userId, int amount, String orderNo, String productName)
            throws SQLException {
        User user = userDao.lockById(c, userId);
        if (user == null) {
            throw new BizException("用户不存在，请重新登录");
        }
        if (amount <= 0) {
            throw new BizException("兑换所需积分无效");
        }
        if (user.getPoints() < amount) {
            throw new BizException("积分不足，还差 " + (amount - user.getPoints()) + " 积分");
        }
        int after = user.getPoints() - amount;
        userDao.updatePoints(c, userId, after);
        PointsLedger ledger = new PointsLedger();
        ledger.setUserId(userId);
        ledger.setChangeAmount(-amount);
        ledger.setBalanceAfter(after);
        ledger.setSource(SOURCE_REDEEM);
        ledger.setSourceLabel("积分商城兑换");
        ledger.setBizType("ORDER");
        ledger.setBizId(orderNo);
        ledger.setDescription("兑换「" + productName + "」，消耗 " + amount + " 积分。");
        ledger.setIdempotencyKey(SOURCE_REDEEM + ":" + orderNo);
        pointsDao.insertLedger(c, ledger);
        return after;
    }

    /**
     * 管理员判定评论违规时扣分。余额不足时扣至 0 为止，返回实际扣除的积分。
     * 幂等键确保同一条评论不会因重复提交被扣两次。
     */
    public int penalizeForReport(Connection c, long userId, int requested, long commentId, String note)
            throws SQLException {
        User user = userDao.lockById(c, userId);
        if (user == null) {
            return 0;
        }
        String idempotencyKey = SOURCE_PENALTY + ":COMMENT:" + commentId;
        if (pointsDao.existsIdempotency(c, idempotencyKey)) {
            return 0;
        }
        int actual = Math.min(Math.max(requested, 0), Math.max(user.getPoints(), 0));
        if (actual <= 0) {
            return 0;
        }
        int after = user.getPoints() - actual;
        userDao.updatePoints(c, userId, after);
        PointsLedger ledger = new PointsLedger();
        ledger.setUserId(userId);
        ledger.setChangeAmount(-actual);
        ledger.setBalanceAfter(after);
        ledger.setSource(SOURCE_PENALTY);
        ledger.setSourceLabel("违规扣分");
        ledger.setBizType("COMMENT");
        ledger.setBizId(String.valueOf(commentId));
        String desc = "评论被判定违规，扣除 " + actual + " 积分";
        if (note != null && !note.trim().isEmpty()) {
            desc += "：" + note.trim();
        }
        ledger.setDescription(ValidationUtil.truncate(desc, 240));
        ledger.setIdempotencyKey(idempotencyKey);
        pointsDao.insertLedger(c, ledger);
        return actual;
    }

    public List<PointsRule> listRules(boolean enabledOnly) {
        return Database.read(c -> pointsDao.listRules(c, enabledOnly));
    }

    public Page<PointsLedger> listLedgers(long userId, int page, int pageSize) {
        return Database.read(c -> {
            long total = pointsDao.countLedgers(c, userId);
            int totalPages = (int) Math.ceil((double) total / pageSize);
            int safePage = Math.max(1, Math.min(page, Math.max(1, totalPages)));
            List<PointsLedger> list = pointsDao.listLedgers(c, userId, pageSize, (safePage - 1) * pageSize);
            return new Page<>(list, safePage, pageSize, total);
        });
    }

    public boolean hasCheckedInToday(long userId) {
        if (userId <= 0) {
            return false;
        }
        return Database.read(c -> pointsDao.hasCheckedIn(c, userId, today()));
    }

    public int countCheckinsThisMonth(long userId) {
        return Database.read(c -> pointsDao.countCheckinsInMonth(c, userId, YearMonth.now(ZONE)));
    }
}
