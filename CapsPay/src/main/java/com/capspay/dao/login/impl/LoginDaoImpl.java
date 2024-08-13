package com.capspay.dao.login.impl;

import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import com.capspay.dao.common.CommonDao;
import org.joda.time.DateTime;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.login.LoginDao;
import com.capspay.dto.login.SystemMessageDto;
import com.capspay.dto.login.SystemSecurityQuestionDto;
import com.capspay.dto.security.UserDto;
import com.capspay.dto.security.UserSecurablesDto;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

@SuppressWarnings("unchecked")
@Repository
public class LoginDaoImpl implements LoginDao {
	private static final Logger logger = LoggerFactory.getLogger(LoginDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	CommonDao commonDao;

	@Autowired
	SqlSessionTemplate sessionTemplate;
	
	@Override
	public UserDto getUserByUserName(final String userName, final String email) {
		logger.info("LoginDaoImpl -> getUserByUserName");
		Map params = new HashMap();
		params.put("userName", userName);
		params.put("email", email);
		return sessionTemplate.selectOne("userSqlMap.getUserLoginDetails", params);
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void updateFailedAttempt(final String userName, final Integer numberOfFailedAttempt, final Integer isLocked) {
		@SuppressWarnings("rawtypes")
		Map params = new HashMap();
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		params.put("userName", userName);
		params.put("numberOfFailedAttempt", numberOfFailedAttempt);
		params.put("isLocked", isLocked);
		DateTime date = new DateTime();
		commonDao.saveAPILog(methodName, "updateFailedAttempt", "LoginDaoImpl -> updateFailedAttempt for the Date is "+date+"User is "+userName,userName+"");

		sessionTemplate.selectOne("userSqlMap.updateFailedAttempt", params);
	}
	
	@Override
	public SystemMessageDto getSystemMessage() {
		return sessionTemplate.selectOne("userSqlMap.getSystemMessage");
	}
	
	@Override
	public List<String> getRolesByUserName(final String userName) {
		return sessionTemplate.selectList("userSqlMap.getRolesByUserName", userName);
	}
	
	@Override
	public List<UserSecurablesDto> getSecurablesByUserName(final String userName) {
		return sessionTemplate.selectList("userSqlMap.getSecurablesByUserName", userName);
	}
	
	@Override
	public List<SystemSecurityQuestionDto> getSystemSecurityQuestionList() {
		logger.info("LoginDaoImpl -> getSystemSecurityQuestionList");
		return sessionTemplate.selectList("userSqlMap.getSystemSecurityQuestionList");
	}
	
	@Override
	public List<SystemSecurityQuestionDto> getSecurityQuestionsForUser(final String userName) {
		logger.info("LoginDaoImpl -> getSecurityQuestionsForUser");
		return sessionTemplate.selectList("userSqlMap.getSecurityQuestionsForUser", userName);
	}

	@Override
	public UserDto forgotPassword(final String userName) {
		logger.info("LoginDaoImpl -> forgotPassword");
		return sessionTemplate.selectOne("userSqlMap.getLoginData", userName);
		
	}

	@Override
	public Integer forgetPassword(UserDto userdto) {
		Integer result = 0;
		result = sessionTemplate.update("userSqlMap.resetPassword", userdto);
		return result;
	}
	
	@Override
	public List<String> getCapsPayUserId(String oktaLoginId) {
		logger.info("LoginDaoImpl -> getCapsPayUserId");
		return sessionTemplate.selectList("userSqlMap.getCapsPayUserId", oktaLoginId);
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
