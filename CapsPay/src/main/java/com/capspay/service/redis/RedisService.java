package com.capspay.service.redis;

import java.io.IOException;
import java.util.List;
import java.util.Map;

public interface RedisService {
    <T> void addEntityInCache(String mainKey,  Map<Integer, T> nestedMap);

    <T> T getCachedKey(String entityKey, Integer mapKey, Class<T> clazz);

    <T> void deleteCachedKey(String entityKey, Integer mapKey);

    <T> Map<Integer, T> getCachedEntity(String entityKey, Class<T> clazz);

    <T> void addKeyInCache(String entityKey, Integer mapKey, T newValue);

    <T> void updateCachedKey(String entityKey, Integer mapKey, T updatedObject);

    void deleteEntity(String entityKey);

    public boolean isRedisConnected();
}
