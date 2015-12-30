package com.capspay.dao.system.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.system.TimeCardTypeDao;
import com.capspay.dto.system.TimeCardTypeDto;

@Repository
public class TimeCardTypeDaoImpl implements TimeCardTypeDao {
	
	private static final Logger logger = LoggerFactory.getLogger(TimeCardTypeDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<TimeCardTypeDto> getTimeCardTypeList() {
		logger.info("TimeCardTypeDaoImpl -> getTimeCardTypeList");
		return sessionTemplate.selectList("timeCardTypeSqlMap.getTimeCardTypeList");
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	
	

}
