package com.capspay.service.redis.impl;

import com.capspay.dao.security.RedisDAO;
import com.capspay.service.redis.RedisService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.io.IOException;
import java.util.List;
import java.util.Map;

@Transactional
@Service(value = "redisService")
public class RedisServiceImpl implements RedisService {

    @Autowired
    RedisDAO redisDAO;

    @Override
    public <T> void addEntityInCache(String entityKey, Map<Integer, T> dataMap) throws Exception {
        redisDAO.addEntityInCache(entityKey, dataMap);
    }

    @Override
    public <T> T getCachedKey(String entityKey, Integer mapKey, Class<T> clazz) throws IOException {
        return redisDAO.getCachedKey(entityKey, mapKey, clazz);
    }

    @Override
    public <T> void deleteCachedKey(String entityKey, Integer mapKey) throws IOException {
        redisDAO.deleteCachedKey(entityKey, mapKey);
    }

    @Override
    public <T> Map<Integer, T> getCachedEntity(String entityKey, Class<T> clazz) throws IOException {
        return redisDAO.getCachedEntity(entityKey, clazz);
    }

    @Override
    public <T> void addKeyInCache(String entityKey, Integer mapKey, T newValue) throws Exception {
        redisDAO.addKeyInCache(entityKey, mapKey, newValue);
    }

    @Override
    public <T> void updateCachedKey(String entityKey, Integer mapKey, T updatedObject) throws Exception {
        redisDAO.updateCachedKey(entityKey, mapKey, updatedObject);
    }

    @Override
    public void deleteEntity(String entityKey) {
        redisDAO.removeDatabyKey(entityKey);
    }
    @Override
    public boolean isRedisConnected() {
        return redisDAO.isRedisConnected();
    }
}
