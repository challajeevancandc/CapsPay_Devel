<<<<<<< HEAD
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

import com.capspay.dao.rules.PoolSickTimeAccrualRulesDao;
import com.capspay.dto.rules.PoolSickTimeAccrualRulesDto;
import com.capspay.model.rules.PoolSickTimeAccrualRules;

/**
 * DB layer for pool_sick_time_accrual_rule(PoolSickTimeAccrualRules) table
 * 
 * @author svangara
 * 
 */
@Repository
public class PoolSickTimeAccrualRulesDaoImpl implements PoolSickTimeAccrualRulesDao {
	private static final Logger logger = LoggerFactory.getLogger(PoolSickTimeAccrualRulesDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	/**
	 * Get Pool Sick Time Accrual Rules list
	 */
	@Override
	public List<PoolSickTimeAccrualRulesDto> getPoolSickTimeAccrualRulesList(Integer eorId) {
		logger.info("PoolSickTimeAccrualRulesDaoImpl -> getPoolSickTimeAccrualRulesList");
		List<PoolSickTimeAccrualRulesDto> poolSickTimeAccrualRulesList = new ArrayList<PoolSickTimeAccrualRulesDto>();
		try {
			poolSickTimeAccrualRulesList = sessionTemplate.selectList("poolSickTimeAccrualRuleSqlMap.getPoolSickTimeAccrualRulesList", eorId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return poolSickTimeAccrualRulesList;
	}

	/**
	 * saving or update Pool Sick Time Accrual Rules data to database .
	 */
	@Override
	public PoolSickTimeAccrualRules saveOrUpdatePoolSickTimeAccrualRules(PoolSickTimeAccrualRules poolSickTimeAccrualRules) {
		logger.info("PoolSickTimeAccrualRulesDaoImpl -> saveOrUpdatePoolSickTimeAccrualRules");
		try {
			poolSickTimeAccrualRules = entityManager.merge(poolSickTimeAccrualRules);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return poolSickTimeAccrualRules;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
||||||| merged common ancestors
=======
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

import com.capspay.dao.rules.PoolSickTimeAccrualRulesDao;
import com.capspay.dto.rules.PoolSickTimeAccrualRulesDto;
import com.capspay.model.rules.PoolSickTimeAccrualRules;

/**
 * DB layer for pool_sick_time_accrual_rule(PoolSickTimeAccrualRules) table
 * 
 * @author svangara
 * 
 */
@Repository
public class PoolSickTimeAccrualRulesDaoImpl implements PoolSickTimeAccrualRulesDao {
	private static final Logger logger = LoggerFactory.getLogger(PoolSickTimeAccrualRulesDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	/**
	 * Get Pool Sick Time Accrual Rules list
	 */
	@Override
	public List<PoolSickTimeAccrualRulesDto> getPoolSickTimeAccrualRulesList() {
		logger.info("PoolSickTimeAccrualRulesDaoImpl -> getPoolSickTimeAccrualRulesList");
		List<PoolSickTimeAccrualRulesDto> poolSickTimeAccrualRulesList = new ArrayList<PoolSickTimeAccrualRulesDto>();
		try {
			poolSickTimeAccrualRulesList = sessionTemplate.selectList("poolSickTimeAccrualRuleSqlMap.getPoolSickTimeAccrualRulesList");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return poolSickTimeAccrualRulesList;
	}

	/**
	 * saving or update Pool Sick Time Accrual Rules data to database .
	 */
	@Override
	public PoolSickTimeAccrualRules saveOrUpdatePoolSickTimeAccrualRules(PoolSickTimeAccrualRules poolSickTimeAccrualRules) {
		logger.info("PoolSickTimeAccrualRulesDaoImpl -> saveOrUpdatePoolSickTimeAccrualRules");
		try {
			poolSickTimeAccrualRules = entityManager.merge(poolSickTimeAccrualRules);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return poolSickTimeAccrualRules;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
>>>>>>> dbcc228aa0f9476b480b6d40958dfd3f5541773e
