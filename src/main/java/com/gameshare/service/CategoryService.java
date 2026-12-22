package com.gameshare.service;

import com.gameshare.dao.CategoryDao;
import com.gameshare.entity.Category;
import com.gameshare.util.Database;

import java.util.List;

public class CategoryService {
    private final CategoryDao categoryDao = new CategoryDao();

    public List<Category> listAll() {
        return Database.read(categoryDao::listAll);
    }

    public List<Category> listWithPublicPostCounts() {
        return Database.read(categoryDao::listWithPublicPostCounts);
    }

    public Category findById(long id) {
        return Database.read(c -> categoryDao.findById(c, id));
    }
}
