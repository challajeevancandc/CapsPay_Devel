package com.capspay.dao.security;

import java.util.List;

import com.capspay.dto.security.URLInfoDTO;
import com.capspay.model.security.SecuritySecurableAPIURL;

/**
 * 
 * @author vyella
 *
 */
public interface SysSecurityRoleSecurableAPIURLDao {

	public boolean authorizeUser(List<Integer> securables, String URL, Integer userId) throws Exception ;

	public boolean saveSecurableAPI(SecuritySecurableAPIURL securableAPIURL);

	public List<String> getUserURLs(List<Integer> securables) throws Exception;

	List<URLInfoDTO> getUserURLInfo() throws Exception;

	List<URLInfoDTO> getUserURLInfoBySecurable(List<Integer> securables) throws Exception;

	Integer checkURLExist(String URL) throws Exception;
}
