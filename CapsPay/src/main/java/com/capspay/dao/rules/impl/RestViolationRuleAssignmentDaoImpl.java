package com.capspay.dao.rules.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.rules.RestViolationRuleAssignmentDao;
import com.capspay.dto.rules.RestViolationRuleAssignmentDto;
import com.capspay.model.rules.RestViolationRuleAssignment;

/**
 * @author apuppala
 *
 */
@Repository
public class RestViolationRuleAssignmentDaoImpl implements RestViolationRuleAssignmentDao {
	
	private static final Logger logger = LoggerFactory.getLogger(RestViolationRuleAssignmentDaoImpl.class);
	
	@PersistenceContext
	EntityManager entityManager;
	
	@Autowired
	SqlSessionTemplate sessionTemplate;

	/**
	 * get all Rest Violation Rule Assignment list of Rules section(admin)
	 * 
	 * @return
	 */
	@Override
	public List<RestViolationRuleAssignmentDto> getRestViolationRuleAssignmentList(Integer contractId) {
		logger.info("RestViolationRuleAssignmentDaoImpl -> getRestViolationRuleAssignmentList");
		return sessionTemplate.selectList("restViolationRuleAssignmentSqlMap.getRestViolationRuleAssignmentList", contractId);
	}

	/**
	 * For adding/Updating/Deleting Rest Violation Rule Assignment
	 * 
	 */
	@Override
	public RestViolationRuleAssignment saveOrUpdateRestViolationRuleAssignment(RestViolationRuleAssignment restViolationRuleAssignment) {
		logger.info("RestViolationRuleAssignmentDaoImpl -> saveOrUpdateRestViolationRuleAssignment");
		return entityManager.merge(restViolationRuleAssignment);
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	@Override
	public void deleteRestviolRuleAssignment(List<RestViolationRuleAssignmentDto> restViolationRuleAssignmentDto) {		
		logger.info("RestViolationRuleAssignmentDaoImpl -> deleteRestviolRuleAssignment");
		sessionTemplate.update("restViolationRuleAssignmentSqlMap.deleteRestviolRuleAssignment", restViolationRuleAssignmentDto);
	}

}
