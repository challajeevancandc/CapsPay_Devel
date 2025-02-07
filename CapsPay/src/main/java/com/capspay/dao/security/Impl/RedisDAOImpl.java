package com.capspay.dao.security.Impl;

import java.io.IOException;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.stream.Collectors;

import com.fasterxml.jackson.core.JsonProcessingException;
import org.codehaus.jackson.map.ObjectMapper;
import org.codehaus.jackson.type.TypeReference;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.dao.DataAccessException;
import org.springframework.data.redis.RedisConnectionFailureException;
import org.springframework.data.redis.connection.RedisConnection;
import org.springframework.data.redis.connection.RedisConnectionFactory;
import org.springframework.data.redis.connection.StringRedisConnection;
import org.springframework.data.redis.core.HashOperations;
import org.springframework.data.redis.core.RedisCallback;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.stereotype.Repository;

import com.capspay.dao.security.RedisDAO;
import com.capspay.dto.security.URLInfoDTO;
import org.springframework.stereotype.Service;
import java.lang.reflect.Field;

import javax.annotation.PostConstruct;

@Service
public class RedisDAOImpl implements RedisDAO {
	
	private static final Logger logger = LoggerFactory.getLogger(RedisDAOImpl.class);

	@Autowired
	private RedisTemplate<String, String> template;


	private HashOperations<String, String, String> hashOperations;
	public final static ObjectMapper mapper = new ObjectMapper();

	@PostConstruct
	private void init() {
		this.hashOperations = template.opsForHash();
	}

	private AtomicInteger rowNumCounter = new AtomicInteger(1);

	@Override
	public List<String> getValue(String key) throws IOException {
		template.afterPropertiesSet();
		String json = (String) template.opsForValue().get(key);
		List<String> data = mapper.readValue(json, new TypeReference<List<String>>() {});
		return data;
	}


	@Override
	public String getValueByKey(String key) throws IOException {
		template.afterPropertiesSet();
		String data = null;
		try {
			data = (String)template.opsForValue().get(key);
		} catch (Exception e) {
			logger.info("Error while getting value by key -"+key);
		} finally {
			this.closeConnection(template);
		}
		return data;
	}

	@Override
	public boolean hasKey(String key) {
		Boolean  status = false;
		try {
			template.afterPropertiesSet();
			status = template.hasKey(key);
			if(status==null){
				status = false;
			}
		}catch (Exception e) {
			logger.info("Failed at hasKey from RedisDao for key - "+key+"|"+e.getMessage());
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
							StringRedisConnection stringRedisConn = (StringRedisConnection)connection;
							for(int i=0; i< values.size(); i++) {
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
	public void insertBulkForURL(List<URLInfoDTO> values, String userId)throws Exception {
		try {
			template.afterPropertiesSet();
			//pop a specified number of items from a queue
			List<Object> results = template.executePipelined(
					new RedisCallback<Object>() {
						public Object doInRedis(RedisConnection connection) throws DataAccessException {
							StringRedisConnection stringRedisConn = (StringRedisConnection)connection;
							for(int i=0; i< values.size(); i++) {
								String key = userId + "_" +String.valueOf(values.get(i).getUrlId());
								stringRedisConn.del(key);
								stringRedisConn.set(key, values.get(i).getUrl());
								stringRedisConn.expire(key, 345600);
							}
							stringRedisConn.close();
							return null;
						}
					});
		} catch (Exception e) {
			logger.info("From Redis - Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage()+"|"+e.getLocalizedMessage());
		} finally {
			this.closeConnection(template);
		}

	}
	

	@Override
	public void deleteAllKeys()throws Exception {
		try {
			template.afterPropertiesSet();
			Set<String> keys = template.keys("*");
			//pop a specified number of items from a queue
			List<Object> results = template.executePipelined(
					new RedisCallback<Object>() {
						public Object doInRedis(RedisConnection connection) throws DataAccessException {
							StringRedisConnection stringRedisConn = (StringRedisConnection)connection;
							for (String object : keys) {
								stringRedisConn.del(object);
							}
							stringRedisConn.close();
							return null;
						}
					});
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		} finally {
			this.closeConnection(template);
		}

	}

	private void closeConnection(RedisTemplate<String, String> redisTemplate){
        try {
			RedisConnectionFactory connectionFactory = (RedisConnectionFactory) redisTemplate.getConnectionFactory();
			connectionFactory.getConnection().close();
        }catch (RedisConnectionFailureException e){
            logger.info("Connection closed already");
        }
    }

	@Override
	public <T> void saveGenericMap(String redisKey, Map<Integer, T> dataMap) throws IOException {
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
		} catch (NoSuchFieldException | IllegalAccessException ignored) {
			// If 'rowNum' field does not exist, do nothing
		}
	}

	@Override
	public <T> Map<String, T> getObjectFromInnerMap(String mainKey, String subKey, Class<T> valueType) throws IOException {
		HashOperations<String, String, String> hashOps = template.opsForHash();
		String json = hashOps.get(mainKey, subKey);
		if (json == null) {
			return null;
		}
		return mapper.readValue(json, new TypeReference<Map<String, T>>() {});
	}


	@Override
	public <T> List<T> getList(String key, Class<T> clazz) throws IOException {
		List<String> jsonList = template.opsForList().range(key, 0, -1);

		if (jsonList == null || jsonList.isEmpty()) {
			System.out.println("No data found for key: " + key);
			return Collections.emptyList();
		}
		return jsonList.stream().map(json -> {
			try {
				return mapper.readValue(json, clazz);
			} catch (IOException e) {
				throw new RuntimeException(e);
			}
		}).collect(Collectors.toList());
	}

	@Override
	public <T> void saveList(String key, List<T> list) throws IOException {
		template.delete(key); // Clear existing list before adding
		for (T object : list) {
			String jsonData = mapper.writeValueAsString(object);
			template.opsForList().rightPush(key, jsonData);
		}
	}
	@Override
	public <T> T getObjectFromMap(String redisKey, Integer mapKey, Class<T> clazz) throws IOException {
		String json = template.opsForValue().get(redisKey);

		if (json == null) {
			return null; // Key not found in Redis
		}

		Map<Integer, Object> tempMap = mapper.readValue(json, new TypeReference<Map<Integer, Object>>() {});

		// Convert the specific entry to the desired class type
		Object value = tempMap.get(mapKey);
		return value != null ? mapper.convertValue(value, clazz) : null;
	}

	@Override
	public <T> void deleteEntryFromMap(String redisKey, Integer mapKey) throws IOException {
		String json = template.opsForValue().get(redisKey);

		if (json == null) {
			System.out.println("No data found in Redis for key: " + redisKey);
			return; // No data to delete
		}

		// Deserialize JSON to a Map<Integer, T>
		Map<Integer, Object> tempMap = mapper.readValue(json, new TypeReference<Map<Integer, Object>>() {});

		// Remove the specified key from the Map
		if (tempMap.containsKey(mapKey)) {
			tempMap.remove(mapKey);

			// Save the updated map back to Redis
			String updatedJson = mapper.writeValueAsString(tempMap);
			template.opsForValue().set(redisKey, updatedJson);

			System.out.println("Deleted entry with key: " + mapKey);
		} else {
			System.out.println("Key not found in Redis map: " + mapKey);
		}
	}

	public <T> Map<Integer, T> getFullMap(String redisKey, Class<T> clazz) throws IOException {
		String json = template.opsForValue().get(redisKey);

		if (json == null) {
			return new HashMap<>(); // Return an empty map if Redis key is missing
		}

		// Convert JSON string back to Map<Integer, T>
		Map<Integer, T> result = new HashMap<>();
		Map<Integer, Object> tempMap = mapper.readValue(json, new TypeReference<Map<Integer, Object>>() {});

		for (Map.Entry<Integer, Object> entry : tempMap.entrySet()) {
			T value = mapper.convertValue(entry.getValue(), clazz);
			result.put(entry.getKey(), value);
		}

		return result;
	}

	public <T> void addEntryToMap(String redisKey, Integer mapKey, T newValue) throws Exception {
		String json = template.opsForValue().get(redisKey);
		Map<Integer, Object> tempMap;

		if (json == null) {
			// If no data exists, create a new map
			tempMap = new java.util.HashMap<>();
		} else {
			// Deserialize JSON to a Map<Integer, T>
			tempMap = mapper.readValue(json, new TypeReference<Map<Integer, Object>>() {});
		}

		/*int nextRowNum = tempMap.values().stream()
				.map(T::getRowNum)  // Extract rowNum from objects
				.max(Integer::compareTo)  // Find the maximum rowNum
				.orElse(0) + 1;  // Increment by 1

		// Set the rowNum in the new entity
		newValue.setRowNum(nextRowNum);*/

		// Add or update the entry
		tempMap.put(mapKey, newValue);

		// Save the updated map back to Redis
		String updatedJson = mapper.writeValueAsString(tempMap);
		template.opsForValue().set(redisKey, updatedJson);

		System.out.println("Added/Updated entry with key: " + mapKey);
	}

}
