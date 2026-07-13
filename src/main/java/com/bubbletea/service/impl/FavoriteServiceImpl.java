package com.bubbletea.service.impl;

import com.bubbletea.dao.FavoriteDao;
import com.bubbletea.dao.impl.FavoriteDaoImpl;
import com.bubbletea.entity.Favorite;
import com.bubbletea.service.FavoriteService;

import java.util.List;

public class FavoriteServiceImpl implements FavoriteService {

    private final FavoriteDao favoriteDao = new FavoriteDaoImpl();

    @Override
    public boolean toggleFavorite(int userId, int drinkId) {
        if (favoriteDao.isFavorited(userId, drinkId)) {
            favoriteDao.delete(userId, drinkId);
            return false;
        } else {
            Favorite fav = new Favorite();
            fav.setUserId(userId);
            fav.setDrinkId(drinkId);
            favoriteDao.insert(fav);
            return true;
        }
    }

    @Override
    public List<Favorite> getFavorites(int userId) {
        return favoriteDao.findByUserId(userId);
    }

    @Override
    public boolean isFavorited(int userId, int drinkId) {
        return favoriteDao.isFavorited(userId, drinkId);
    }
}
