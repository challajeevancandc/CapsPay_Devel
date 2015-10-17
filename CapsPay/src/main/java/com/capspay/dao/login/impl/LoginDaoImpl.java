package com.capspay.dao.login.impl;

import java.util.HashMap;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.login.LoginDao;
import com.capspay.dto.security.UserDto;

@SuppressWarnings("unchecked")
@Repository
public class LoginDaoImpl implements LoginDao {
	private static final Logger logger = LoggerFactory.getLogger(LoginDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	

	@Autowired
	SqlSessionTemplate sessionTemplate;
	
	@Override
	public UserDto getUserByUserName(final String userName) {
		logger.info("LoginDaoImpl -> getUserByUserName");
		return sessionTemplate.selectOne("userSqlMap.getUserLoginDetails", userName);
	}
	
	@Override
	public void updateFailedAttempt(final String userName, final Integer numberOfFailedAttempt, final Integer isLocked) {
		@SuppressWarnings("rawtypes")
		Map params = new HashMap();
		params.put("userName", userName);
		params.put("numberOfFailedAttempt", numberOfFailedAttempt);
		params.put("isLocked", isLocked);
		
		sessionTemplate.selectOne("userSqlMap.updateFailedAttempt", params);
	}
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
