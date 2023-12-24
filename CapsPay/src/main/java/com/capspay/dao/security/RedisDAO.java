package com.capspay.dao.security;

import java.io.IOException;
import java.util.List;

import com.capspay.dto.security.URLInfoDTO;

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
	
	void setValueByKey(String key,String value);
}
