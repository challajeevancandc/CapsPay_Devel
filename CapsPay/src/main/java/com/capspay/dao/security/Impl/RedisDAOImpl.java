package com.capspay.dao.security.Impl;

import java.io.IOException;
import java.util.List;
import java.util.Set;
import java.util.concurrent.TimeUnit;

import org.codehaus.jackson.map.ObjectMapper;
import org.codehaus.jackson.type.TypeReference;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.dao.DataAccessException;
import org.springframework.data.redis.connection.RedisConnection;
import org.springframework.data.redis.connection.StringRedisConnection;
import org.springframework.data.redis.core.RedisCallback;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.security.RedisDAO;
import com.capspay.dto.security.URLInfoDTO;

@Repository
@Transactional
public class RedisDAOImpl implements RedisDAO {

	@Autowired
	private RedisTemplate< String, String > template;



	public final static ObjectMapper mapper = new ObjectMapper();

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
		String data = (String)template.opsForValue().get(key);
		return data;
	}

	@Override
	public boolean hasKey(String key) {
		template.afterPropertiesSet();
		boolean  status = template.hasKey(key);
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
		//pop a specified number of items from a queue
		List<Object> results = template.executePipelined(
				new RedisCallback<Object>() {
					public Object doInRedis(RedisConnection connection) throws DataAccessException {
						StringRedisConnection stringRedisConn = (StringRedisConnection)connection;
						for(int i=0; i< values.size(); i++) {
							stringRedisConn.set(values.get(i).getUrl(), String.valueOf(values.get(i).getUrlId()));
						}
						return null;
					}
				});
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
							return null;
						}
					});
		} catch (Exception e) {
			e.printStackTrace();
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
							return null;
						}
					});
		} catch (Exception e) {
			e.printStackTrace();
		}

	}


}
