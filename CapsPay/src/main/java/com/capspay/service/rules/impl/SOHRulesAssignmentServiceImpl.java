package com.capspay.service.rules.impl;

import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.rules.SOHRulesAssignmentDao;
import com.capspay.dto.rules.SOHRulesAssignmentDto;
import com.capspay.model.rules.SOHRuleAssignment;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.rules.SOHRulesAssignmentService;

/**
 * This service class performs CRUD operation for the
 * hg_Spread_Of_Hours_rule_Assignment(SOHRulesAssignment) table
 * 
 * @author svangara
 * 
 */

@Service(value = "sohRulesServiceAssignment")
@Transactional
public class SOHRulesAssignmentServiceImpl extends ConcurrencyControllServiceUtility implements SOHRulesAssignmentService {

	private static final Logger logger = LoggerFactory.getLogger(SOHRulesAssignmentServiceImpl.class);

	@Autowired
	SOHRulesAssignmentDao sohRulesAssignmentDao;
	
	SimpleDateFormat simpleDateFormat = new SimpleDateFormat("yyyy-M-dd");

	@Override
	public List<SOHRulesAssignmentDto> getSOHRuleAssignmentList(Integer contractId) throws Exception {
		logger.info("SOHRuleAssignmentServiceImpl -> getSOHRuleAssignmentList");
		try {
			return sohRulesAssignmentDao.getSOHRuleAssignmentList(contractId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public SOHRulesAssignmentDto saveOrUpdateSOHRulesAssignment(SOHRulesAssignmentDto sohRulesAssignmentDto) throws Exception {
		logger.info("SOHRuleAssignmentServiceImpl -> saveOrUpdateSOHRulesAssignment");
		Date effectiveDate = simpleDateFormat.parse("2008-01-01");
		try {
			SOHRuleAssignment sohRuleAssignment = new SOHRuleAssignment();
			if (sohRuleAssignment.getSohRuleAssignmentId() != null && sohRuleAssignment.getSohRuleAssignmentId() > 0) {
				sohRuleAssignment = getEntityById(SOHRuleAssignment.class, sohRulesAssignmentDto.getSohRuleAssignmentId());
				checkConcurrencyControl(sohRuleAssignment.getUpdateCount(),sohRulesAssignmentDto.getUpdateCount());
			}
			BeanUtils.copyProperties(sohRulesAssignmentDto, sohRuleAssignment);
			if (sohRuleAssignment.getSohRuleAssignmentId() == null || sohRuleAssignment.getSohRuleAssignmentId() <= 0) {
				sohRuleAssignment.setSohRuleAssignmentId(null);
				sohRuleAssignment.setUpdateCount(0);
			} else {
				sohRuleAssignment.setUpdateCount(sohRulesAssignmentDto.getUpdateCount() + 1);
			}
			if (sohRuleAssignment.getContractUnionId() == null || sohRuleAssignment.getContractUnionId() == 0) {
				sohRuleAssignment.setContractUnionId(null);
			}
			if (sohRuleAssignment.getContractUnionScheduleOccupationId() == null || sohRuleAssignment.getContractUnionScheduleOccupationId() <= 0 ) {
				sohRuleAssignment.setContractUnionScheduleOccupationId(null);
			}
			if (sohRuleAssignment.getContractUnionScheduleId() == null || sohRuleAssignment.getContractUnionScheduleId() <= 0 ) {
				sohRuleAssignment.setContractUnionScheduleId(null);
			}
			if (sohRuleAssignment.getSohRuleId() == null || sohRuleAssignment.getSohRuleId() == 0) {
				sohRuleAssignment.setSohRuleId(null);
				sohRuleAssignment.setCreateUser(sohRulesAssignmentDto.getUpdateUser());
				sohRuleAssignment.setCreateDatetime(new Date());
			}
			
			sohRuleAssignment.setUpdateDatetime(new Date());
			sohRuleAssignment.setEffectiveDate(effectiveDate);
			
			sohRuleAssignment = this.sohRulesAssignmentDao.saveOrUpdateSOHRulesAssignment(sohRuleAssignment);
			BeanUtils.copyProperties(sohRuleAssignment, sohRulesAssignmentDto);
			return sohRulesAssignmentDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	public void setSohRulesAssignmentDao(SOHRulesAssignmentDao sohRulesAssignmentDao) {
		this.sohRulesAssignmentDao = sohRulesAssignmentDao;
	}
	
}