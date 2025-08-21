package com.capspay.service.redis;

import java.util.Map;
import java.util.concurrent.TimeUnit;

public interface RedisService {
    <T> void addEntityInCache(String mainKey,  Map<Integer, T> nestedMap);

    <T> T getCachedKey(String entityKey, Integer mapKey, Class<T> clazz);

    <T> void deleteCachedKey(String entityKey, Integer mapKey);

    <T> Map<Integer, T> getCachedEntity(String entityKey, Class<T> clazz);

    <T> void addKeyInCache(String entityKey, Integer mapKey, T newValue);

    <T> void updateCachedKey(String entityKey, Integer mapKey, T updatedObject);

    void deleteEntity(String entityKey);

     boolean isRedisConnected();

     void setLockKey(String etlLockKey, int timeToLive, TimeUnit timeUnit) throws IllegalStateException ;
}
