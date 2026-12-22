package com.gameshare.dao;

import com.gameshare.entity.MallOrder;
import com.gameshare.entity.Product;
import com.gameshare.entity.UserDecoration;
import com.gameshare.util.Jdbc;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDateTime;
import java.util.List;

public class ProductDao {

    public Product mapProduct(ResultSet rs) throws SQLException {
        Product p = new Product();
        p.setId(rs.getLong("id"));
        p.setName(rs.getString("name"));
        p.setType(rs.getString("type"));
        p.setDescription(rs.getString("description"));
        p.setPrice(rs.getInt("price"));
        p.setIcon(rs.getString("icon"));
        p.setStyleKey(rs.getString("style_key"));
        p.setStock(rs.getInt("stock"));
        p.setStatus(rs.getString("status"));
        p.setSortOrder(rs.getInt("sort_order"));
        p.setCreatedAt(rs.getObject("created_at", LocalDateTime.class));
        p.setUpdatedAt(rs.getObject("updated_at", LocalDateTime.class));
        return p;
    }

    public List<Product> listOnSale(Connection c, String type) throws SQLException {
        if ("TITLE".equals(type) || "BADGE".equals(type)) {
            return Jdbc.list(c,
                    "SELECT * FROM products WHERE status = 'ON_SALE' AND type = ? ORDER BY sort_order, id",
                    this::mapProduct, type);
        }
        return Jdbc.list(c,
                "SELECT * FROM products WHERE status = 'ON_SALE' ORDER BY sort_order, id",
                this::mapProduct);
    }

    public Product findById(Connection c, long id) throws SQLException {
        return Jdbc.one(c, "SELECT * FROM products WHERE id = ?", this::mapProduct, id);
    }

    public Product lockById(Connection c, long id) throws SQLException {
        return Jdbc.one(c, "SELECT * FROM products WHERE id = ? FOR UPDATE", this::mapProduct, id);
    }

    public int decrementStock(Connection c, long productId, int quantity) throws SQLException {
        return Jdbc.update(c,
                "UPDATE products SET stock = stock - ? WHERE id = ? AND status = 'ON_SALE' AND stock >= ?",
                quantity, productId, quantity);
    }

    public long insertOrder(Connection c, MallOrder o) throws SQLException {
        return Jdbc.insert(c,
                "INSERT INTO mall_orders (order_no, user_id, product_id, product_name, product_type, "
                        + "unit_price, quantity, total_points, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)",
                o.getOrderNo(), o.getUserId(), o.getProductId(), o.getProductName(), o.getProductType(),
                o.getUnitPrice(), o.getQuantity(), o.getTotalPoints(), o.getStatus());
    }

    private MallOrder mapOrder(ResultSet rs) throws SQLException {
        MallOrder o = new MallOrder();
        o.setId(rs.getLong("id"));
        o.setOrderNo(rs.getString("order_no"));
        o.setUserId(rs.getLong("user_id"));
        o.setProductId(rs.getLong("product_id"));
        o.setProductName(rs.getString("product_name"));
        o.setProductType(rs.getString("product_type"));
        o.setUnitPrice(rs.getInt("unit_price"));
        o.setQuantity(rs.getInt("quantity"));
        o.setTotalPoints(rs.getInt("total_points"));
        o.setStatus(rs.getString("status"));
        o.setCreatedAt(rs.getObject("created_at", LocalDateTime.class));
        o.setIcon(rs.getString("icon"));
        o.setStyleKey(rs.getString("style_key"));
        return o;
    }

    public List<MallOrder> listOrders(Connection c, long userId, int limit, int offset) throws SQLException {
        String sql = "SELECT o.*, p.icon, p.style_key FROM mall_orders o "
                + "JOIN products p ON p.id = o.product_id WHERE o.user_id = ? "
                + "ORDER BY o.created_at DESC, o.id DESC LIMIT ? OFFSET ?";
        return Jdbc.list(c, sql, this::mapOrder, userId, limit, offset);
    }

    public long countOrders(Connection c, long userId) throws SQLException {
        Long n = Jdbc.one(c, "SELECT COUNT(*) AS n FROM mall_orders WHERE user_id = ?",
                rs -> rs.getLong("n"), userId);
        return n == null ? 0 : n;
    }

    public long insertDecoration(Connection c, long userId, long productId, long orderId) throws SQLException {
        return Jdbc.insert(c,
                "INSERT INTO user_decorations (user_id, product_id, order_id, is_equipped) VALUES (?, ?, ?, 0)",
                userId, productId, orderId);
    }

    private static final String OWNED_SELECT =
            "SELECT ud.id AS ud_id, ud.user_id AS ud_user_id, ud.product_id AS ud_product_id, "
                    + "ud.order_id AS ud_order_id, ud.is_equipped AS ud_is_equipped, "
                    + "ud.acquired_at AS ud_acquired_at, ud.equipped_at AS ud_equipped_at, "
                    + "o.order_no AS ud_order_no, p.* "
                    + "FROM user_decorations ud "
                    + "JOIN products p ON p.id = ud.product_id "
                    + "JOIN mall_orders o ON o.id = ud.order_id ";

    private UserDecoration mapDecoration(ResultSet rs) throws SQLException {
        UserDecoration d = new UserDecoration();
        d.setId(rs.getLong("ud_id"));
        d.setUserId(rs.getLong("ud_user_id"));
        d.setProductId(rs.getLong("ud_product_id"));
        d.setOrderId(rs.getLong("ud_order_id"));
        d.setEquipped(rs.getBoolean("ud_is_equipped"));
        d.setAcquiredAt(rs.getObject("ud_acquired_at", LocalDateTime.class));
        d.setEquippedAt(rs.getObject("ud_equipped_at", LocalDateTime.class));
        d.setOrderNo(rs.getString("ud_order_no"));
        d.setProduct(mapProduct(rs));
        return d;
    }

    public List<UserDecoration> listOwned(Connection c, long userId) throws SQLException {
        String sql = OWNED_SELECT + "WHERE ud.user_id = ? "
                + "ORDER BY FIELD(p.type, 'TITLE', 'BADGE'), ud.is_equipped DESC, ud.acquired_at DESC, ud.id DESC";
        return Jdbc.list(c, sql, this::mapDecoration, userId);
    }

    public UserDecoration findOwnedById(Connection c, long userId, long decorationId) throws SQLException {
        return Jdbc.one(c, OWNED_SELECT + "WHERE ud.user_id = ? AND ud.id = ?",
                this::mapDecoration, userId, decorationId);
    }

    public UserDecoration findOwnedByProduct(Connection c, long userId, long productId) throws SQLException {
        return Jdbc.one(c, OWNED_SELECT + "WHERE ud.user_id = ? AND ud.product_id = ?",
                this::mapDecoration, userId, productId);
    }

    public List<Product> listEquipped(Connection c, long userId) throws SQLException {
        return Jdbc.list(c,
                "SELECT p.* FROM user_decorations ud JOIN products p ON p.id = ud.product_id "
                        + "WHERE ud.user_id = ? AND ud.is_equipped = 1 ORDER BY FIELD(p.type, 'TITLE', 'BADGE')",
                this::mapProduct, userId);
    }

    public int unequipAllOfType(Connection c, long userId, String type) throws SQLException {
        return Jdbc.update(c,
                "UPDATE user_decorations ud JOIN products p ON p.id = ud.product_id "
                        + "SET ud.is_equipped = 0, ud.equipped_at = NULL "
                        + "WHERE ud.user_id = ? AND p.type = ? AND ud.is_equipped = 1",
                userId, type);
    }

    public int equipDecoration(Connection c, long userId, long decorationId) throws SQLException {
        return Jdbc.update(c,
                "UPDATE user_decorations SET is_equipped = 1, equipped_at = NOW() "
                        + "WHERE id = ? AND user_id = ?",
                decorationId, userId);
    }

    public int unequipDecoration(Connection c, long userId, long decorationId) throws SQLException {
        return Jdbc.update(c,
                "UPDATE user_decorations SET is_equipped = 0, equipped_at = NULL "
                        + "WHERE id = ? AND user_id = ?",
                decorationId, userId);
    }
}
