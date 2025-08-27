package com.capspay.dao.security.Impl;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.security.RedisDAO;
import com.capspay.dto.security.URLInfoDTO;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.dao.DataAccessException;
import org.springframework.data.redis.RedisConnectionFailureException;
import org.springframework.data.redis.connection.RedisConnection;
import org.springframework.data.redis.connection.RedisConnectionFactory;
import org.springframework.data.redis.connection.StringRedisConnection;
import org.springframework.data.redis.core.Cursor;
import org.springframework.data.redis.core.RedisCallback;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.data.redis.core.ScanOptions;
import org.springframework.data.redis.serializer.StringRedisSerializer;
import org.springframework.stereotype.Service;

import java.io.IOException;
import java.lang.reflect.Field;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.stream.Collectors;

@Service
public class RedisDAOImpl implements RedisDAO {


    @Autowired
    CommonDao commonDao;

    private static final Logger logger = LoggerFactory.getLogger(RedisDAOImpl.class);

    @Autowired
    public RedisTemplate<String, String> template;

    public final static ObjectMapper mapper = new ObjectMapper();

    @Override
    public List<String> getValue(String key) throws IOException {
        template.afterPropertiesSet();
        String json = (String) template.opsForValue().get(key);
        List<String> data = mapper.readValue(json, new TypeReference<List<String>>() {
        });
        return data;
    }


    @Override
    public String getValueByKey(String key) throws IOException {
        template.afterPropertiesSet();
        String data = null;
        try {
            data = (String) template.opsForValue().get(key);
        } catch (Exception e) {
            logger.info("Error while getting value by key -" + key);
            commonDao.saveAPILog("RedisDAO -> getValueByKey", "getValueByKey", "Error while getting value by key -" + key + "|" + ExceptionUtils.getStackTrace(e), "");
        } finally {
            this.closeConnection(template);
        }
        return data;
    }

    @Override
    public boolean hasKey(String key) {
        Boolean status = false;
        try {
            template.afterPropertiesSet();
            status = template.hasKey(key);
            if (status == null) {
                status = false;
            }
        } catch (Exception e) {
            logger.info("Failed at hasKey from RedisDao for key - " + key + "|" + e.getMessage());
            commonDao.saveAPILog("RedisDAO -> hasKey", "hasKey", "Failed at hasKey from RedisDao for key - " + key + "|" + ExceptionUtils.getStackTrace(e), "");
            throw e;
        }

        return status;
    }

    @Override
    public void removeDatabyKey(final String key) {
        template.opsForList().leftPop(key);
    }

    @Override
    public void setValue(String key, String value) {
        template.opsForValue().set(key, value, 96, TimeUnit.HOURS);
    }

    @Override
    public void insertBulk(List<URLInfoDTO> values) {
        template.afterPropertiesSet();
        try {
            //pop a specified number of items from a queue
            List<Object> results = template.executePipelined(
                    new RedisCallback<Object>() {
                        public Object doInRedis(RedisConnection connection) throws DataAccessException {
                            StringRedisConnection stringRedisConn = (StringRedisConnection) connection;
                            for (int i = 0; i < values.size(); i++) {
                                stringRedisConn.set(values.get(i).getUrl(), String.valueOf(values.get(i).getUrlId()));
                            }
                            stringRedisConn.close();
                            return null;
                        }
                    });
        } catch (Exception e) {
            logger.error("Error while insert bulk redis keys");
        } finally {
            this.closeConnection(template);
        }

    }

    @Override
    public void insertBulkForURL(List<URLInfoDTO> values, String userId) throws Exception {
        try {
            template.afterPropertiesSet();
            //pop a specified number of items from a queue
            List<Object> results = template.executePipelined(
                    new RedisCallback<Object>() {
                        public Object doInRedis(RedisConnection connection) throws DataAccessException {
                            StringRedisConnection stringRedisConn = (StringRedisConnection) connection;
                            for (int i = 0; i < values.size(); i++) {
                                String key = userId + "_" + String.valueOf(values.get(i).getUrlId());
                                stringRedisConn.del(key);
                                stringRedisConn.set(key, values.get(i).getUrl());
                                stringRedisConn.expire(key, 345600);
                            }
                            stringRedisConn.close();
                            return null;
                        }
                    });
        } catch (Exception e) {
            logger.info("From Redis - Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage() + "|" + e.getLocalizedMessage());
            commonDao.saveAPILog("RedisDAO -> insertBulkForURL", "insertBulkForURL", "Exception in insertBulkForURL : - " + ExceptionUtils.getStackTrace(e), "");
        } finally {
            this.closeConnection(template);
        }

    }


    @Override
    public void deleteAllKeys() throws Exception {
        try {
            template.afterPropertiesSet();
            Set<String> keys = template.keys("*");
            //pop a specified number of items from a queue
            List<Object> results = template.executePipelined(
                    new RedisCallback<Object>() {
                        public Object doInRedis(RedisConnection connection) throws DataAccessException {
                            StringRedisConnection stringRedisConn = (StringRedisConnection) connection;
                            for (String object : keys) {
                                stringRedisConn.del(object);
                            }
                            stringRedisConn.close();
                            return null;
                        }
                    });
        } catch (Exception e) {
            logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
        } finally {
            this.closeConnection(template);
        }

    }

    private void closeConnection(RedisTemplate<String, String> redisTemplate) {
        try {
            RedisConnectionFactory connectionFactory = (RedisConnectionFactory) redisTemplate.getConnectionFactory();
            connectionFactory.getConnection().close();
        } catch (RedisConnectionFailureException e) {
            logger.info("Connection closed already");

        }
    }

    @Override
    public <T> void addEntityInCache(String redisKey, Map<Integer, T> dataMap) throws IOException {
        template.delete(redisKey);
        AtomicInteger rowNumCounter = new AtomicInteger(1);

        for (T obj : dataMap.values()) {
            assignRowNum(obj, rowNumCounter.getAndIncrement());
        }
        String jsonValue = mapper.writeValueAsString(dataMap);

        template.opsForValue().set(redisKey, jsonValue);
    }

    private <T> void assignRowNum(T obj, int andIncrement) {
        try {
            Field rowNumField = obj.getClass().getDeclaredField("rowNum");
            rowNumField.setAccessible(true);
            rowNumField.set(obj, andIncrement);
        } catch (Exception e) {
            commonDao.saveAPILog("RedisDAO -> addEntityInCache", "assignRowNum", "Issue occurred while generating row Number : - " + ExceptionUtils.getStackTrace(e), "");
        }
    }

    @Override
    public <T> T getCachedKey(String entityKey, Integer mapKey, Class<T> clazz) throws IOException {
        String json = template.opsForValue().get(entityKey);
        if (json == null) {
            commonDao.saveAPILog("RedisDAO -> getCachedKey", "getCachedKey", "The provided Key is not Found : - " + entityKey, "");
            return null;
        }
        Map<Integer, Object> tempMap = mapper.readValue(json, new TypeReference<Map<Integer, Object>>() {
        });
        Object value = tempMap.get(mapKey);
        return value != null ? mapper.convertValue(value, clazz) : null;
    }

    @Override
    public <T> void deleteCachedKey(String entityKey, Integer mapKey) throws IOException {
        String json = template.opsForValue().get(entityKey);

        if (json == null) {
            commonDao.saveAPILog("RedisDAO -> deleteCachedKey", "deleteCachedKey", "The provided Key is not Found : - " + entityKey, "");
            return;
        }
        Map<Integer, Object> tempMap = mapper.readValue(json, new TypeReference<Map<Integer, Object>>() {
        });
        if (tempMap.containsKey(mapKey)) {
            tempMap.remove(mapKey);
            String updatedJson = mapper.writeValueAsString(tempMap);
            template.opsForValue().set(entityKey, updatedJson);
        }
    }

    @Override
    public <T> Map<Integer, T> getCachedEntity(String entityKey, Class<T> clazz) throws IOException {
        String json = template.opsForValue().get(entityKey);
        if (json == null) {
            commonDao.saveAPILog("RedisDAO -> getCachedEntity", "getCachedEntity", "The provided Key is not Found : - " + entityKey, "");
            return new HashMap<>();
        }
        Map<Integer, T> result = new HashMap<>();
        String correctedJson = json;

        JsonNode node1 = mapper.readTree(json);

        if (node1.isTextual()) {
            correctedJson = mapper.readValue(json, String.class);
        }
        Map<String, Object> tempMap = mapper.readValue(correctedJson, new TypeReference<Map<String, Object>>() {
        });

        Map<Integer, Object> finalMap = tempMap.entrySet().stream()
                .collect(Collectors.toMap(e -> Integer.parseInt(e.getKey()), Map.Entry::getValue));


        for (Map.Entry<Integer, Object> entry : finalMap.entrySet()) {
            T value = mapper.convertValue(entry.getValue(), clazz);
            result.put(entry.getKey(), value);
        }
        return result;
    }

    @Override
    public <T> void addKeyInCache(String entityKey, Integer mapKey, T newValue) throws Exception {
        String json = template.opsForValue().get(entityKey);
        Map<Integer, Object> tempMap;

        if (json == null) {
            commonDao.saveAPILog("RedisDAO -> addKeyInCache", "addKeyInCache", "The provided Key is not Found : - " + entityKey, "");
            tempMap = new java.util.HashMap<>();
        } else {
            tempMap = mapper.readValue(json, new TypeReference<Map<Integer, Object>>() {
            });
        }
        tempMap.put(mapKey, newValue);

        String updatedJson = mapper.writeValueAsString(tempMap);
        template.opsForValue().set(entityKey, updatedJson);
    }

    @Override
    public <T> void updateCachedKey(String entityKey, Integer mapKey, T updatedObject) throws Exception {
        try {
            // Fetch existing JSON data
            String jsonData = template.opsForValue().get(entityKey);
            if (jsonData != null) {
                Map<Integer, T> map = mapper.readValue(jsonData, new TypeReference<Map<Integer, T>>() {
                });
                map.put(mapKey, updatedObject);
                template.opsForValue().set(entityKey, mapper.writeValueAsString(map));
            } else {
                commonDao.saveAPILog("RedisDAO -> updateCachedKey", "updateCachedKey", "The provided Key Object is not Found : - " + entityKey, "");
            }
        } catch (Exception e) {
            commonDao.saveAPILog("RedisDAO -> updateCachedKey", "updateCachedKey", "Exception occured in updateCachedKey" + ExceptionUtils.getStackTrace(e) + entityKey, "");
        }
    }

    @Override
    public boolean isRedisConnected() {
        try {
            RedisConnection connection = template.getConnectionFactory().getConnection();
            return connection.ping() != null;
            //  If ping succeeds, Redis is up
        } catch (Exception e) {
            commonDao.saveAPILog("RedisDAO -> isRedisConnected", "checkRedisConnection", "Redis connection failed " + e.getMessage(), "");
            return false;
        }
    }

    private boolean keyExistsWithCursor(String keyToFind) {
        StringRedisSerializer keySerializer = new StringRedisSerializer();

        try (Cursor<byte[]> cursor = template.getConnectionFactory()
                .getConnection()
                .scan(ScanOptions.scanOptions()
                        .match(keyToFind)
                        .count(1000)
                        .build())) {

            while (cursor.hasNext()) {
                String currentKey = keySerializer.deserialize(cursor.next());
                if (keyToFind.equals(currentKey)) {
                    return true;
                }
            }
        } catch (Exception e) {
            throw new RuntimeException("Error scanning Redis keys", e);
        }

        return false;
    }

    @Override
    public boolean acquireEtlLock(String etlLockKey, long timeToLive, TimeUnit timeUnit) {
        boolean isKeyFound = keyExistsWithCursor(etlLockKey);
        if (isKeyFound) {
            return false;
        }

        try {
            Map<String, Object> lockInfo = new HashMap<>();
            lockInfo.put("status", "running");
            lockInfo.put("timestamp", System.currentTimeMillis());
            lockInfo.put("thread", Thread.currentThread().getName());

            String updatedJson = mapper.writeValueAsString(lockInfo);

            template.opsForValue()
                    .set(etlLockKey, updatedJson, timeToLive, timeUnit);
        } catch (Exception ignored) {
        }


        return true;

    }
}