package com.gameshare.dao;

import com.gameshare.entity.Category;
import com.gameshare.util.Jdbc;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.List;

public class CategoryDao {
    private Category map(ResultSet rs) throws SQLException {
        Category c = new Category();
        c.setId(rs.getLong("id"));
        c.setName(rs.getString("name"));
        c.setSlug(rs.getString("slug"));
        c.setIcon(rs.getString("icon"));
        c.setDescription(rs.getString("description"));
        c.setColor(rs.getString("color"));
        c.setSortOrder(rs.getInt("sort_order"));
        c.setCreatedAt(rs.getObject("created_at", java.time.LocalDateTime.class));
        try {
            c.setPostCount(rs.getInt("post_count"));
        } catch (SQLException ignored) {
            c.setPostCount(0);
        }
        return c;
    }

    public List<Category> listAll(Connection c) throws SQLException {
        return Jdbc.list(c, "SELECT * FROM post_categories ORDER BY sort_order, id", this::map);
    }

    public List<Category> listWithPublicPostCounts(Connection c) throws SQLException {
        String sql = "SELECT c.*, "
                + "(SELECT COUNT(*) FROM posts p WHERE p.category_id = c.id "
                + "AND p.status = 'APPROVED' AND p.deleted_at IS NULL) AS post_count "
                + "FROM post_categories c ORDER BY c.sort_order, c.id";
        return Jdbc.list(c, sql, this::map);
    }

    public Category findById(Connection c, long id) throws SQLException {
        return Jdbc.one(c, "SELECT * FROM post_categories WHERE id = ?", this::map, id);
    }
}
