package com.gameshare.dao;

import com.gameshare.entity.PointsLedger;
import com.gameshare.entity.PointsRule;
import com.gameshare.util.Jdbc;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.YearMonth;
import java.util.List;

public class PointsDao {

    private PointsRule mapRule(ResultSet rs) throws SQLException {
        PointsRule r = new PointsRule();
        r.setCode(rs.getString("code"));
        r.setName(rs.getString("name"));
        r.setPoints(rs.getInt("points"));
        int limit = rs.getInt("daily_limit");
        r.setDailyLimit(rs.wasNull() ? null : limit);
        r.setEnabled(rs.getBoolean("enabled"));
        r.setDescription(rs.getString("description"));
        r.setSortOrder(rs.getInt("sort_order"));
        return r;
    }

    private PointsLedger mapLedger(ResultSet rs) throws SQLException {
        PointsLedger l = new PointsLedger();
        l.setId(rs.getLong("id"));
        l.setUserId(rs.getLong("user_id"));
        l.setChangeAmount(rs.getInt("change_amount"));
        l.setBalanceAfter(rs.getInt("balance_after"));
        l.setSource(rs.getString("source"));
        l.setSourceLabel(rs.getString("source_label"));
        l.setBizType(rs.getString("biz_type"));
        l.setBizId(rs.getString("biz_id"));
        l.setDescription(rs.getString("description"));
        l.setIdempotencyKey(rs.getString("idempotency_key"));
        l.setCreatedAt(rs.getObject("created_at", LocalDateTime.class));
        return l;
    }

    public List<PointsRule> listRules(Connection c, boolean enabledOnly) throws SQLException {
        String sql = "SELECT * FROM points_rules " + (enabledOnly ? "WHERE enabled = 1 " : "")
                + "ORDER BY sort_order, code";
        return Jdbc.list(c, sql, this::mapRule);
    }

    public PointsRule findRule(Connection c, String code) throws SQLException {
        return Jdbc.one(c, "SELECT * FROM points_rules WHERE code = ?", this::mapRule, code);
    }

    public boolean existsIdempotency(Connection c, String key) throws SQLException {
        return Jdbc.one(c, "SELECT 1 FROM point_ledgers WHERE idempotency_key = ?", rs -> 1, key) != null;
    }

    public int countAwardsToday(Connection c, long userId, String source) throws SQLException {
        Integer n = Jdbc.one(c,
                "SELECT COUNT(*) AS n FROM point_ledgers WHERE user_id = ? AND source = ? "
                        + "AND change_amount > 0 AND created_at >= CURDATE() "
                        + "AND created_at < DATE_ADD(CURDATE(), INTERVAL 1 DAY)",
                rs -> rs.getInt("n"), userId, source);
        return n == null ? 0 : n;
    }

    public long insertLedger(Connection c, PointsLedger l) throws SQLException {
        long id = Jdbc.insert(c,
                "INSERT INTO point_ledgers (user_id, change_amount, balance_after, source, source_label, "
                        + "biz_type, biz_id, description, idempotency_key) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)",
                l.getUserId(), l.getChangeAmount(), l.getBalanceAfter(), l.getSource(), l.getSourceLabel(),
                l.getBizType(), l.getBizId(), l.getDescription(), l.getIdempotencyKey());
        l.setId(id);
        return id;
    }

    public long countLedgers(Connection c, long userId) throws SQLException {
        Long n = Jdbc.one(c, "SELECT COUNT(*) AS n FROM point_ledgers WHERE user_id = ?",
                rs -> rs.getLong("n"), userId);
        return n == null ? 0 : n;
    }

    public List<PointsLedger> listLedgers(Connection c, long userId, int limit, int offset) throws SQLException {
        return Jdbc.list(c,
                "SELECT * FROM point_ledgers WHERE user_id = ? ORDER BY created_at DESC, id DESC LIMIT ? OFFSET ?",
                this::mapLedger, userId, limit, offset);
    }

    public boolean hasCheckedIn(Connection c, long userId, LocalDate date) throws SQLException {
        return Jdbc.one(c,
                "SELECT 1 FROM daily_checkins WHERE user_id = ? AND checkin_date = ?",
                rs -> 1, userId, date) != null;
    }

    public long insertCheckin(Connection c, long userId, LocalDate date, int points) throws SQLException {
        return Jdbc.insert(c,
                "INSERT INTO daily_checkins (user_id, checkin_date, points) VALUES (?, ?, ?)",
                userId, date, points);
    }

    public int countCheckinsInMonth(Connection c, long userId, YearMonth month) throws SQLException {
        LocalDate start = month.atDay(1);
        LocalDate end = month.plusMonths(1).atDay(1);
        Integer n = Jdbc.one(c,
                "SELECT COUNT(*) AS n FROM daily_checkins WHERE user_id = ? "
                        + "AND checkin_date >= ? AND checkin_date < ?",
                rs -> rs.getInt("n"), userId, start, end);
        return n == null ? 0 : n;
    }
}
