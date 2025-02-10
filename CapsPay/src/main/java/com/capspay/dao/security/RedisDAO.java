package com.capspay.dao.security;

import java.io.IOException;
import java.util.List;
import java.util.Map;

import com.capspay.dto.security.URLInfoDTO;
import org.apache.poi.ss.formula.functions.T;
import org.codehaus.jackson.type.TypeReference;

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

	<T> Map<String, T> getObjectFromInnerMap(String mainKey, String subKey, Class<T> valueType) throws Exception;

	<T> List<T> getList(String key, Class<T> clazz) throws IOException;

	<T> void saveList(String key, List<T> list) throws IOException;

	<T> T getCachedKey(String entityKey, Integer mapKey, Class<T> clazz) throws IOException;

	<T> void deleteCachedKey(String entityKey, Integer mapKey) throws IOException;

	<T> Map<Integer, T> getCachedEntity(String entityKey, Class<T> clazz) throws IOException;

	<T> void addKeyInCache(String entityKey, Integer mapKey, T newValue) throws Exception;

	<T> void updateCachedKey(String entityKey, Integer mapKey, T updatedObject) throws Exception;
}
