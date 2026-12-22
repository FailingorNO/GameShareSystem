package com.gameshare.util;

import java.sql.Connection;
import java.sql.SQLException;

/**
 * 在数据库连接上执行的一段工作，供 {@link Database#read} / {@link Database#tx} 使用。
 */
@FunctionalInterface
public interface SqlFunction<T> {
    T apply(Connection connection) throws SQLException;
}
