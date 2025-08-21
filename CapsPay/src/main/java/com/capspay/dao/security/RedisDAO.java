package com.capspay.dao.security;

import com.capspay.dto.security.URLInfoDTO;

import java.io.IOException;
import java.util.List;
import java.util.Map;
import java.util.concurrent.TimeUnit;

/**
 * 
 * @author vyella
 *
 */
public interface RedisDAO {

	public void setValue(String key, String value);

	public List<String> getValue(String key) throws IOException;

	public void removeDatabyKey(String key);

	public boolean hasKey(String key);

	String getValueByKey(String key) throws IOException;

	void insertBulk(List<URLInfoDTO> values);

	void insertBulkForURL(List<URLInfoDTO> values, String userId) throws Exception;

	void deleteAllKeys() throws Exception;

	<T> void addEntityInCache(String mainKey,  Map<Integer, T> nestedMap) throws Exception;

	<T> T getCachedKey(String entityKey, Integer mapKey, Class<T> clazz) throws IOException;

	<T> void deleteCachedKey(String entityKey, Integer mapKey) throws IOException;

	<T> Map<Integer, T> getCachedEntity(String entityKey, Class<T> clazz) throws IOException;

	<T> void addKeyInCache(String entityKey, Integer mapKey, T newValue) throws Exception;

	<T> void updateCachedKey(String entityKey, Integer mapKey, T updatedObject) throws Exception;

	 boolean isRedisConnected();

     void setLockKey(String etlLockKey, int timeToLive, TimeUnit timeUnit) throws IllegalStateException;
}
