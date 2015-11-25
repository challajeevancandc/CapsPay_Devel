package com.capspay.dao.changepassword.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.changepassword.ChangePasswordDao;
import com.capspay.dto.common.SystemSecurityQuestionDto;

@Repository
public class ChangePasswordDaoImpl implements ChangePasswordDao {

	private static final Logger logger = LoggerFactory.getLogger(ChangePasswordDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	SqlSessionTemplate sessionTemplate;
	
	@Override
	public List<SystemSecurityQuestionDto> getSystemSecurityQuestionList() {
		logger.info("ChangePasswordDaoImpl -> getSystemSecurityQuestionList");
		return sessionTemplate.selectList("changePasswordSqlMap.getSystemSecurityQuestionList");
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
