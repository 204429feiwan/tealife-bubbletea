package com.bubbletea.service;

import com.bubbletea.entity.*;
import com.bubbletea.dao.*;
import com.bubbletea.dao.impl.*;
import java.util.List;

public class AdminService {

    private final BrandDao   brandDao   = new BrandDaoImpl();
    private final DrinkDao   drinkDao   = new DrinkDaoImpl();
    private final OrderDao   orderDao   = new OrderDaoImpl();
    private final UserDao    userDao    = new UserDaoImpl();

    /* ---- 统计 ---- */
    public int getUserCount()    { return 0; /* 暂用简单方式 */ }
    public int getDrinkCount()   { return drinkDao.findAll().size(); }
    public int getOrderCount()   { return orderDao.findAll().size(); }

    /* ---- 品牌 ---- */
    public List<Brand> getAllBrands()           { return brandDao.findAll(); }
    public Brand getBrand(int id)               { return brandDao.findById(id); }
    public int saveBrand(Brand b)               { return b.getId() != null ? brandDao.update(b) : brandDao.insert(b); }
    public int deleteBrand(int id)              { return brandDao.delete(id); }

    /* ---- 饮品 ---- */
    public List<Drink> getAllDrinks()           { return drinkDao.findAll(); }
    public Drink getDrink(int id)               { return drinkDao.findById(id); }
    public int saveDrink(Drink d)               { return d.getId() != null ? drinkDao.update(d) : drinkDao.insert(d); }
    public int deleteDrink(int id)              { return drinkDao.delete(id); }

    /* ---- 订单 ---- */
    public List<Orders> getAllOrders()          { return orderDao.findAll(); }
    public Orders getOrderDetail(int id)        {
        Orders o = orderDao.findById(id);
        if (o != null) o.setItems(new OrderItemDaoImpl().findByOrderId(id));
        return o;
    }
    public int updateOrderStatus(int id, String status) { return orderDao.updateStatus(id, status); }

    /* ---- 用户 ---- */
    public List<User> getAllUsers()            { return userDao.findAll(); }
    public User getUser(int id)                { return userDao.findById(id); }
    public int updateUser(User user)           { return userDao.update(user); }

    /** 统计仪表盘数据 */
    public int[] getDashboardStats() {
        int drinkCount = drinkDao.findAll().size();
        int orderCount = orderDao.findAll().size();
        int userCount  = countUsers();
        return new int[]{userCount, drinkCount, orderCount};
    }

    private int countUsers() {
        String sql = "SELECT COUNT(*) FROM tb_user";
        try (java.sql.Connection conn = com.bubbletea.util.DBUtil.getConnection();
             java.sql.Statement stmt = conn.createStatement();
             java.sql.ResultSet rs = stmt.executeQuery(sql)) {
            if (rs.next()) return rs.getInt(1);
        } catch (Exception e) { e.printStackTrace(); }
        return 0;
    }
}
