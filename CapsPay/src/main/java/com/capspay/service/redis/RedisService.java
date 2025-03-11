package com.capspay.service.redis;

import java.io.IOException;
import java.util.List;
import java.util.Map;

public interface RedisService {
    <T> void addEntityInCache(String mainKey,  Map<Integer, T> nestedMap) throws Exception;

    <T> T getCachedKey(String entityKey, Integer mapKey, Class<T> clazz) throws IOException;

    <T> void deleteCachedKey(String entityKey, Integer mapKey) throws IOException;

    <T> Map<Integer, T> getCachedEntity(String entityKey, Class<T> clazz) throws IOException;

    <T> void addKeyInCache(String entityKey, Integer mapKey, T newValue) throws Exception;

    <T> void updateCachedKey(String entityKey, Integer mapKey, T updatedObject) throws Exception;

    void deleteEntity(String entityKey);

    public boolean isRedisConnected();
}
