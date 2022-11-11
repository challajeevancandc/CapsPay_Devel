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

import com.capspay.dao.rules.OTRuleAssignmentDao;
import com.capspay.dto.rules.OTRuleAssignmentDto;
import com.capspay.model.rules.OtRuleAssignment;

/**
 * @author apuppala
 *
 */
@Repository
public class OTRuleAssignmentDaoImpl implements OTRuleAssignmentDao {
	
	private static final Logger logger = LoggerFactory.getLogger(OTRuleAssignmentDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<OTRuleAssignmentDto> getOTRuleAssignmentList(Integer contractId) {
		logger.info("OTRuleAssignmentDaoImpl -> getOTRuleAssignmentList");
		List<OTRuleAssignmentDto> otRuleAssignmentDtoList = new ArrayList<OTRuleAssignmentDto>(); 
		otRuleAssignmentDtoList = sessionTemplate.selectList("otRuleAssignmentSqlMap.getOTRuleAssignmentList", contractId);
		return otRuleAssignmentDtoList;
	}

	@Override
	public OtRuleAssignment saveOrUpdateOTRuleAssignment(OtRuleAssignment otRuleAssignment) {
		logger.info("OTRuleAssignmentDaoImpl -> saveOrUpdateOTRuleAssignment");
		otRuleAssignment = entityManager.merge(otRuleAssignment);
		return otRuleAssignment;
	}
	@Override
	public void deleteOTRuleAssignment(List<OTRuleAssignmentDto> otRuleAssignmentDto) {		
		logger.info("OTRuleAssignmentDaoImpl -> deleteOTRuleAssignment");
		sessionTemplate.update("otRuleAssignmentSqlMap.deleteOTRuleAssignmentList", otRuleAssignmentDto);
	}
}
