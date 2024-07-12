package com.capspay.dao.rules.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.rules.MPRuleAssignmentDao;
import com.capspay.dto.rules.MPRuleAssignmentDto;
import com.capspay.model.rules.MPRuleAssignment;

/**
 * @author apuppala
 *
 */
@Repository
public class MPRuleAssignmentDaoImpl implements MPRuleAssignmentDao {
	
private static final Logger logger = LoggerFactory.getLogger(MPRuleAssignmentDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<MPRuleAssignmentDto> getMPRuleAssignmentList(Integer contractId) {
		logger.info("MPRuleAssignmentDaoImpl -> getMPRuleAssignmentList");
		List<MPRuleAssignmentDto> mpRuleAssignmentDtoList = new ArrayList<MPRuleAssignmentDto>();
		mpRuleAssignmentDtoList = sessionTemplate.selectList("mpRuleAssignmentSqlMap.getMpRuleAssignmentList", contractId);
		return mpRuleAssignmentDtoList;
	}

	@Override
	public MPRuleAssignment saveOrUpdateMPRuleAssignment(MPRuleAssignment mpRuleAssignment) {
		logger.info("MPRuleAssignmentDaoImpl -> saveOrUpdateMPRuleAssignment");
		mpRuleAssignment.getMealPenaltyAssignmentId();
		mpRuleAssignment = entityManager.merge(mpRuleAssignment);
		return mpRuleAssignment;
	}
	@Override
	public void deleteMpRuleAssignment(List<MPRuleAssignmentDto> mpRuleAssignmentDto) {
		logger.info("MPRuleAssignmentDaoImpl -> deleteMpRuleAssignment");
		for (MPRuleAssignmentDto mpRuleAssignmentDto1 : mpRuleAssignmentDto) {
			MPRuleAssignment mpRuleAssignment = new MPRuleAssignment();
			BeanUtils.copyProperties(mpRuleAssignmentDto1, mpRuleAssignment);
			entityManager.merge(mpRuleAssignment);
		}
	}

	@Override
	public String getUserName(Integer securityUserId) {
		logger.info("MPRuleAssignmentDaoImpl -> getUserName");
		return sessionTemplate.selectOne("mpRuleAssignmentSqlMap.getUserName", securityUserId);
	}

}
