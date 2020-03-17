package com.capspay.dao.security.Impl;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.apache.commons.lang.StringUtils;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.security.SysSecurityRoleSecurableAPIURLDao;
import com.capspay.dto.security.URLInfoDTO;
import com.capspay.model.security.SecuritySecurableAPIURL;

/**
 * 
 * @author svangara
 * 
 */
@Repository
@Transactional
public class SysSecurityRoleSecurableAPIURLDaoImpl implements SysSecurityRoleSecurableAPIURLDao {
	
	private static final Logger logger = LoggerFactory.getLogger(SysSecurityRoleSecurableAPIURLDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	

	
	@Override
	public boolean authorizeUser(List<Integer> securables, String URL, Integer userId) throws Exception {
		Integer urlId = this.checkURLExist(URL);
		if(urlId == null || urlId.intValue() <= 0) {
			return true;
		}
		Map<String, Object> params = new HashMap<String, Object>();
		String securableStr = StringUtils.join(securables, ',');
		params.put("sec", "(" + securableStr + ")");
		params.put("URL", URL);

		Integer id = sessionTemplate.selectOne("userSqlMap.authorizeUser", params);
		if(id == null || id.intValue() <= 0) {
			Map<String, Object> parameters = new HashMap<String, Object>();
			parameters.put("url", URL);
			parameters.put("userId", userId);
			sessionTemplate.selectOne("userSqlMap.saveError", parameters);
			return false;
		} else {
			return true;
		}
	}
	
	@Override
	public Integer checkURLExist(String URL) throws Exception {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("URL", URL);
		Integer id = sessionTemplate.selectOne("userSqlMap.checkURLExist", params);
		return id;
	}
	@Override
	public List<URLInfoDTO> getUserURLInfo() throws Exception {
		Map<String, Object> params = new HashMap<String, Object>();
		List<URLInfoDTO> urlDtos = sessionTemplate.selectList("userSqlMap.getUserURLInfo", params);
		return urlDtos;
	}
	
	@Override
	public List<URLInfoDTO> getUserURLInfoBySecurable(List<Integer> securables) throws Exception {
		Map<String, Object> params = new HashMap<String, Object>();
		String securableStr = StringUtils.join(securables, ',');
		params.put("sec", "(" + securableStr + ")");
		List<URLInfoDTO> urlDtos = sessionTemplate.selectList("userSqlMap.getUserURLInfoBySecurable", params);
		return urlDtos;
	}
	
	@Override
	public List<String> getUserURLs(List<Integer> securables) throws Exception {
		Map<String, Object> params = new HashMap<String, Object>();
		String securableStr = StringUtils.join(securables, ',');
		params.put("sec", "(" + securableStr + ")");
		List<String> urls = sessionTemplate.selectList("userSqlMap.getUserURLs", params);
		return urls;
	}
	
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	@Override
	public boolean saveSecurableAPI(SecuritySecurableAPIURL securableAPIURL) {
		entityManager.merge(securableAPIURL);
		return true;
	}

	
	
}
