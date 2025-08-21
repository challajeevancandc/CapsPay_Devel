package com.capspay.service.redis.impl;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.security.RedisDAO;
import com.capspay.service.redis.RedisService;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Map;
import java.util.concurrent.TimeUnit;

@Transactional
@Service(value = "redisService")
public class RedisServiceImpl implements RedisService {

    @Autowired
    RedisDAO redisDAO;

    @Autowired
    CommonDao commonDao;

    @Override
    public <T> void addEntityInCache(String entityKey, Map<Integer, T> dataMap) {
        try {
            redisDAO.addEntityInCache(entityKey, dataMap);
        } catch (Exception e) {
            commonDao.saveAPILog("RedisServiceImpl -> addEntityInCache", "addEntityInCache", "Exception Occurred while adding Entity to cache for : - " + entityKey + ExceptionUtils.getStackTrace(e),"");
        }
    }

    @Override
    public <T> T getCachedKey(String entityKey, Integer mapKey, Class<T> clazz) {
        try {
            return redisDAO.getCachedKey(entityKey, mapKey, clazz);
        } catch (Exception e) {
            commonDao.saveAPILog("RedisServiceImpl -> getCachedKey", "getCachedKey", "Exception Occurred while while getting cache key  : - " + entityKey + ExceptionUtils.getStackTrace(e),"");
            return null;
        }
    }

    @Override
    public <T> void deleteCachedKey(String entityKey, Integer mapKey) {
        try {
            redisDAO.deleteCachedKey(entityKey, mapKey);
        } catch (Exception e) {
            commonDao.saveAPILog("RedisServiceImpl -> deleteCachedKey", "deleteCachedKey", "Exception Occurred while deleting cache key  : - " + entityKey + ExceptionUtils.getStackTrace(e),"");
        }
    }

    @Override
    public <T> Map<Integer, T> getCachedEntity(String entityKey, Class<T> clazz) {
        try {
            return redisDAO.getCachedEntity(entityKey, clazz);
        } catch (Exception e) {
            commonDao.saveAPILog("RedisServiceImpl -> getCachedEntity", "getCachedEntity", "Exception Occurred while getting cache entity  : - " + entityKey + ExceptionUtils.getStackTrace(e),"");
            return null;
        }
    }

    @Override
    public <T> void addKeyInCache(String entityKey, Integer mapKey, T newValue)  {
        try {
            redisDAO.addKeyInCache(entityKey, mapKey, newValue);
        } catch (Exception e) {
            commonDao.saveAPILog("RedisServiceImpl -> addKeyInCache", "addKeyInCache", "Exception Occurred while adding key to cache  : - " + entityKey + ExceptionUtils.getStackTrace(e),"");
        }
    }

    @Override
    public <T> void updateCachedKey(String entityKey, Integer mapKey, T updatedObject){
        try {
            redisDAO.updateCachedKey(entityKey, mapKey, updatedObject);
        } catch (Exception e) {
            commonDao.saveAPILog("RedisServiceImpl -> updateCachedKey", "updateCachedKey", "Exception Occurred while updating cache key  : - " + entityKey + ExceptionUtils.getStackTrace(e),"");
        }
    }

    @Override
    public void deleteEntity(String entityKey) {
        try {
            redisDAO.removeDatabyKey(entityKey);
        } catch (Exception e) {
            commonDao.saveAPILog("RedisServiceImpl -> deleteEntity", "deleteEntity", "Exception Occurred while deleting cache entity  : - " + entityKey + ExceptionUtils.getStackTrace(e),"");
        }
    }
    @Override
    public boolean isRedisConnected() {
        try {
          return redisDAO.isRedisConnected();
        } catch (Exception e) {
            commonDao.saveAPILog("RedisServiceImpl -> isRedisConnected", "isRedisConnected", "Exception Occurred while checking Redis Connection  : - " + ExceptionUtils.getStackTrace(e),"");
            return false;
        }
    }

    @Override
    public void setLockKey(String etlLockKey, int timeToLive, TimeUnit timeUnit) throws IllegalStateException {
        redisDAO
                .setLockKey(etlLockKey, timeToLive, TimeUnit.MINUTES);
    }
}
