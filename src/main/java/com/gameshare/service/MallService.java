package com.gameshare.service;

import com.gameshare.dao.ProductDao;
import com.gameshare.dao.UserDao;
import com.gameshare.entity.MallOrder;
import com.gameshare.entity.Page;
import com.gameshare.entity.Product;
import com.gameshare.entity.User;
import com.gameshare.entity.UserDecoration;
import com.gameshare.util.BizException;
import com.gameshare.util.Database;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ThreadLocalRandom;

/** 积分商城：浏览虚拟装扮、积分兑换、订单与佩戴/卸下。 */
public class MallService {
    private static final DateTimeFormatter ORDER_TIME = DateTimeFormatter.ofPattern("yyyyMMddHHmmss");

    private final ProductDao productDao = new ProductDao();
    private final UserDao userDao = new UserDao();
    private final PointsService pointsService = new PointsService();

    private String nextOrderNo() {
        return "GS" + LocalDateTime.now(PointsService.ZONE).format(ORDER_TIME)
                + ThreadLocalRandom.current().nextInt(1000, 10000);
    }

    /** 商城列表，并根据当前登录用户标记已拥有/已启用状态。 */
    public List<Product> listProducts(long viewerId, String type) {
        String filter = ("TITLE".equals(type) || "BADGE".equals(type)) ? type : null;
        return Database.read(c -> {
            List<Product> products = productDao.listOnSale(c, filter);
            if (viewerId > 0) {
                Map<Long, UserDecoration> owned = new HashMap<>();
                for (UserDecoration d : productDao.listOwned(c, viewerId)) {
                    owned.put(d.getProductId(), d);
                }
                for (Product p : products) {
                    UserDecoration d = owned.get(p.getId());
                    if (d != null) {
                        p.setOwned(true);
                        p.setEquipped(d.isEquipped());
                        p.setOwnedDecorationId(d.getId());
                    }
                }
            }
            return products;
        });
    }

    public List<UserDecoration> listOwned(long userId) {
        return Database.read(c -> productDao.listOwned(c, userId));
    }

    public Page<MallOrder> listOrders(long userId, int page, int pageSize) {
        return Database.read(c -> {
            long total = productDao.countOrders(c, userId);
            int totalPages = (int) Math.ceil((double) total / pageSize);
            int safePage = Math.max(1, Math.min(page, Math.max(1, totalPages)));
            List<MallOrder> list = productDao.listOrders(c, userId, pageSize, (safePage - 1) * pageSize);
            return new Page<>(list, safePage, pageSize, total);
        });
    }

    /** 使用积分兑换虚拟装扮，创建不可变订单并立即发放到“我的装扮”。 */
    public MallOrder redeem(long userId, long productId) {
        return Database.tx(c -> {
            Product product = productDao.lockById(c, productId);
            if (product == null || !"ON_SALE".equals(product.getStatus())) {
                throw new BizException("商品不存在或已下架");
            }
            if (product.getStock() <= 0) {
                throw new BizException("这件装扮已经被兑完了");
            }
            User user = userDao.lockById(c, userId);
            if (user == null || !"ACTIVE".equals(user.getStatus())) {
                throw new BizException("登录状态已失效，请重新登录");
            }
            if (productDao.findOwnedByProduct(c, userId, productId) != null) {
                throw new BizException("你已经拥有这款装扮，无需重复兑换");
            }
            if (user.getPoints() < product.getPrice()) {
                throw new BizException("积分不足，还差 " + (product.getPrice() - user.getPoints()) + " 积分");
            }
            int rows = productDao.decrementStock(c, productId, 1);
            if (rows == 0) {
                throw new BizException("这件装扮已经被兑完了");
            }
            MallOrder order = new MallOrder();
            order.setOrderNo(nextOrderNo());
            order.setUserId(userId);
            order.setProductId(productId);
            order.setProductName(product.getName());
            order.setProductType(product.getType());
            order.setUnitPrice(product.getPrice());
            order.setQuantity(1);
            order.setTotalPoints(product.getPrice());
            order.setStatus("COMPLETED");
            long orderId = productDao.insertOrder(c, order);
            order.setId(orderId);
            order.setIcon(product.getIcon());
            order.setStyleKey(product.getStyleKey());

            pointsService.debitForRedemption(c, userId, product.getPrice(), order.getOrderNo(), product.getName());
            productDao.insertDecoration(c, userId, productId, orderId);
            return order;
        });
    }

    /** 佩戴/启用指定装扮：先卸下同类型的其他装扮，再启用当前这一件。 */
    public void equip(long userId, long decorationId) {
        Database.tx(c -> {
            UserDecoration target = productDao.findOwnedById(c, userId, decorationId);
            if (target == null) {
                throw new BizException("未找到该装扮，或你尚未拥有它");
            }
            if (target.isEquipped()) {
                return null;
            }
            productDao.unequipAllOfType(c, userId, target.getProduct().getType());
            productDao.equipDecoration(c, userId, decorationId);
            return null;
        });
    }

    public void unequip(long userId, long decorationId) {
        Database.tx(c -> {
            UserDecoration target = productDao.findOwnedById(c, userId, decorationId);
            if (target == null) {
                throw new BizException("未找到该装扮，或你尚未拥有它");
            }
            productDao.unequipDecoration(c, userId, decorationId);
            return null;
        });
    }
}
