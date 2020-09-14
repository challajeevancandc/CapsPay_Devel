package com.capspay.dao.rules.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.rules.SOHRulesAssignmentDao;
import com.capspay.dto.rules.SOHRulesAssignmentDto;
import com.capspay.model.rules.SOHRuleAssignment;

/**
 * DB layer for Hg_Spread_Of_Hours_Rule_Assignment(SOHRuleAssignment) table
 * 
 * @author svangara
 * 
 */
@Repository
public class SOHRulesAssignmentDaoImpl implements SOHRulesAssignmentDao {
	
	private static final Logger logger = LoggerFactory.getLogger(SOHRulesAssignmentDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	
	/**
	 * Get Spread Of Hours Rules Assignment list for grid 
	 */
	@Override
	public List<SOHRulesAssignmentDto> getSOHRuleAssignmentList(Integer contractId) {
		logger.info("SOHRulesAssignmentDaoImpl -> getSOHRuleAssignmentList");
		return sessionTemplate.selectList("sohRuleAssignmentSqlMap.getSOHRuleAssignmentList", contractId);
	}
	
	/**
	 * To Save SOH rule Assignment
	 */
	@Override
	public SOHRuleAssignment saveOrUpdateSOHRulesAssignment(SOHRuleAssignment sohRuleAssignment) {
		logger.info("SOHRulesAssignmentDaoImpl -> saveOrUpdateSOHRulesAssignment");
		return entityManager.merge(sohRuleAssignment);
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	
}