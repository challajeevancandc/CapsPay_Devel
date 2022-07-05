package com.capspay.dao.rules.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.rules.PoolEmployeeSickTimeAccrualDao;
import com.capspay.dto.rules.PoolEmployeeSickTimeAccrualDto;
import com.capspay.dto.rules.SickTimeAccrualRulesDto;
import com.capspay.model.rules.PoolEmployeeSickTimeAccrual;

/**
 * DB layer for pool_sick_time_accrual_rule(PoolSickTimeAccrualRules) table
 * 
 * @author svangara
 * 
 */
@Repository
public class PoolEmployeeSickTimeAccrualDaoImpl implements PoolEmployeeSickTimeAccrualDao {
	private static final Logger logger = LoggerFactory.getLogger(PoolEmployeeSickTimeAccrualDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	/**
	 * Get Pool Sick Time Accrual Rules list
	 */
	@Override
	public List<PoolEmployeeSickTimeAccrualDto> getPoolEmployeeSickTimeAccrualList(Integer sickTimeAccrualRuleId) {
		logger.info("PoolEmployeeSickTimeAccrualDaoImpl -> getPoolEmployeeSickTimeAccrualList");
		List<PoolEmployeeSickTimeAccrualDto> PoolEmployeeSickTimeAccrualList = new ArrayList<PoolEmployeeSickTimeAccrualDto>();
		try {
			PoolEmployeeSickTimeAccrualList = sessionTemplate.selectList("poolEmployeeSickTimeAccrualSqlMap.getPoolEmployeeSickTimeAccrualList", sickTimeAccrualRuleId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return PoolEmployeeSickTimeAccrualList;
	}
	
	@Override
	public List<SickTimeAccrualRulesDto> getRuleNameByPoolId(Integer clientSickTimePoolId) throws Exception {
		logger.info("PoolEmployeeSickTimeAccrualDaoImpl -> getRuleNameByPoolId");
		List<SickTimeAccrualRulesDto> RuleNameByPoolId = new ArrayList<SickTimeAccrualRulesDto>();
		try {
			RuleNameByPoolId = sessionTemplate.selectList("poolEmployeeSickTimeAccrualSqlMap.getRuleNameByPoolId", clientSickTimePoolId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return RuleNameByPoolId;
	}
}	