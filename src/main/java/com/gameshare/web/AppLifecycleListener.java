package com.gameshare.web;

import com.gameshare.service.StorageService;
import com.gameshare.util.Database;

import javax.servlet.ServletContextEvent;
import javax.servlet.ServletContextListener;
import javax.servlet.annotation.WebListener;
import java.util.logging.Level;
import java.util.logging.Logger;

/** 应用启动时检查数据库连通性并准备上传目录，便于第一时间在日志中发现环境问题。 */
@WebListener
public class AppLifecycleListener implements ServletContextListener {
    private static final Logger LOG = Logger.getLogger(AppLifecycleListener.class.getName());

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        try {
            Database.verifyConnection();
            StorageService.ensureRoot();
            LOG.info("GameShare 启动成功：数据库连接正常，上传目录 " + StorageService.getRoot());
        } catch (RuntimeException e) {
            LOG.log(Level.SEVERE, "GameShare 启动检查失败，请确认 MySQL 已启动并已执行 sql/schema.sql 与 sql/seed.sql", e);
        }
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
    }
}
