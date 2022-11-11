package com.capspay.dao.rules.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.rules.ConsecDayRuleAssignmentDao;
import com.capspay.dto.rules.ConsecDayRuleAssignmentDto;
import com.capspay.dto.rules.OTRuleAssignmentDto;
import com.capspay.model.rules.ConsecDayRuleAssignment;

/**
 * @author apuppala
 *
 */
@Repository
public class ConsecDayRuleAssignmentDaoImpl implements ConsecDayRuleAssignmentDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ConsecDayRuleAssignmentDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	/**
	 * get all Consec Day Rule Assignment list of Rules section(admin)
	 * 
	 * @return
	 */
	@Override
	public List<ConsecDayRuleAssignmentDto> getConsecDayRuleAssignmentList(Integer contractId) {
		logger.info("ConsecDayRuleAssignmentDaoImpl -> getConsecDayRuleAssignmentList");
		return sessionTemplate.selectList("consecDayRuleAssignmentSqlMap.getConsecutiveDayRuleAssignmentList", contractId);
	}

	/**
	 * For adding/Updating/Deleting Consec Day Rule Assignment
	 */
	@Override
	public ConsecDayRuleAssignment saveOrUpdateConsecDayRuleAssignment(ConsecDayRuleAssignment consecDayRuleAssignment) {
		logger.info("ConsecDayRuleAssignmentDaoImpl -> saveOrUpdateConsecDayRuleAssignment");
		return entityManager.merge(consecDayRuleAssignment);
	}
	@Override
	public void deleteConsecRuleAssignment(List<ConsecDayRuleAssignmentDto> consecDayRuleAssignmentDto) {		
		logger.info("ConsecDayRuleAssignmentDaoImpl -> deleteConsecRuleAssignment");
		sessionTemplate.update("consecDayRuleAssignmentSqlMap.deleteConsecRuleAssignment", consecDayRuleAssignmentDto);
	}

}
