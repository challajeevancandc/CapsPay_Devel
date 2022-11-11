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

import com.capspay.dao.rules.FringeRuleAssignmentDao;
import com.capspay.dto.rules.FringeRuleAssignmentDto;
import com.capspay.model.rules.FringeRuleAssignment;

@Repository
public class FringeRuleAssignmentDaoImpl implements FringeRuleAssignmentDao {

	private static final Logger logger = LoggerFactory.getLogger(FringeRuleAssignmentDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	/**
	 * Get Fringe Rule Assignment List
	 */
	@Override
	public List<FringeRuleAssignmentDto> getFringeRuleAssignmentList(Integer contractId) {
		logger.info("FringeRuleAssignmentDaoImpl -> getFringeRuleAssignmentList");
		List<FringeRuleAssignmentDto> fringeRuleAssignmentList = new ArrayList<FringeRuleAssignmentDto>();
		fringeRuleAssignmentList = sessionTemplate.selectList("fringeRuleAssignmentSqlMap.getFringeRuleAssignmentList",contractId);
		return fringeRuleAssignmentList;
	}

	/**
	 * saving or update Fringe Rule Assignment data to database .
	 */
	@Override
	public FringeRuleAssignment saveOrUpdateFringeRuleAssignment(FringeRuleAssignment fringeRuleAssignment) {
		logger.info("FringeRuleAssignmentDaoImpl -> saveOrUpdateFringeRuleAssignment");
		fringeRuleAssignment = entityManager.merge(fringeRuleAssignment);
		return fringeRuleAssignment;
	}
	@Override
	public void deleteFringeRuleAssignment(List<FringeRuleAssignmentDto> fringeRuleAssignmentDto) {		
		logger.info("FringeRuleAssignmentDaoImpl -> deleteFringeRuleAssignment");
		sessionTemplate.update("fringeRuleAssignmentSqlMap.deleteFringeRuleAssignment", fringeRuleAssignmentDto);
	}
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
