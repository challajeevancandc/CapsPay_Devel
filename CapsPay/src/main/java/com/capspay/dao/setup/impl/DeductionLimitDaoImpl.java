package com.capspay.dao.setup.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.DeductionLimitDao;
import com.capspay.dto.setup.DeductionLimitDto;
import com.capspay.model.setup.DeductionLimit;

@Repository
public class DeductionLimitDaoImpl implements DeductionLimitDao {
	
	private static final Logger logger = LoggerFactory.getLogger(DeductionLimitDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	/**
	 * get all DeductionLimit values from database and assign it to list of
	 * DeductionLimit dtos.
	 */

	@Override
	public List<DeductionLimitDto> getDeductionLimitList() {
		return sessionTemplate.selectList("deductionLimitSqlMap.getDeductionLimitList");
	}
	
	/**
	 * adding/updating/deleting  DeductionLimit values to database.
	 */

	@Override
	public DeductionLimit saveOrUpateDeductionLimit(DeductionLimit deductionLimit) {
		logger.info("DeductionLimitDaoImpl -> saveOrUpateDeductionLimit");
		deductionLimit = entityManager.merge(deductionLimit);
		return deductionLimit;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
