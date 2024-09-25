package com.capspay.dao.security.Impl;

import java.io.IOException;
import java.util.List;
import java.util.Set;
import java.util.concurrent.TimeUnit;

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
import org.springframework.data.redis.core.RedisCallback;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.stereotype.Repository;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.security.RedisDAO;
import com.capspay.dto.security.URLInfoDTO;

@Repository
public class RedisDAOImpl implements RedisDAO {
	
	private static final Logger logger = LoggerFactory.getLogger(RedisDAOImpl.class);

	@Autowired
	private RedisTemplate< String, String > template;

	@Autowired
	CommonDao commonDao;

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
			if(redisTemplate!=null && redisTemplate.getConnectionFactory() != null){
				RedisConnectionFactory connectionFactory =  redisTemplate.getConnectionFactory();
				if(connectionFactory!=null && connectionFactory.getConnection()!=null){
					connectionFactory.getConnection().close();
				}
			}
        }catch (RedisConnectionFailureException e){
            logger.debug("Connection closed already");
        }
    }


	@Override
	public void setValueByKey(String key, String value) {
		try {
			template.afterPropertiesSet();
			//pop a specified number of items from a queue
			List<Object> results = template.executePipelined(
					new RedisCallback<Object>() {
						public Object doInRedis(RedisConnection connection) throws DataAccessException {
							StringRedisConnection stringRedisConn = (StringRedisConnection)connection;
								stringRedisConn.del(key);
								stringRedisConn.set(key, value);
								stringRedisConn.expire(key, 86400);
								stringRedisConn.close();
							return null;
						}
					});
		} catch (Exception e) {
			commonDao.saveAPILog(key,key ,"redis Token Exception: "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage()+"|"+e.getLocalizedMessage(), null);
			logger.info("From Redis - Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage()+"|"+e.getLocalizedMessage());
		} finally {
			this.closeConnection(template);
		}
	}


}
