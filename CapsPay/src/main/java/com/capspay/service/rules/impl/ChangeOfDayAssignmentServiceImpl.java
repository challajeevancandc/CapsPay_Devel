package com.capspay.service.rules.impl;

import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.rules.ChangeOfDayAssignmentDao;
import com.capspay.dto.rules.ChangeOfDayAssignmentDto;
import com.capspay.model.rules.ChangeOfDayAssignment;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.rules.ChangeOfDayAssignmentService;
import com.capspay.utils.ApplicationConstants;

@Service(value = "changeOfDayAssignmentService")
@Transactional
public class ChangeOfDayAssignmentServiceImpl extends ConcurrencyControllServiceUtility implements ChangeOfDayAssignmentService {

	private static final Logger logger = LoggerFactory.getLogger(FringeRuleAssignmentServiceImpl.class);

	SimpleDateFormat simpleDateFormat = new SimpleDateFormat("yyyy-M-dd");
	@Autowired
	ChangeOfDayAssignmentDao changeOfDayAssignmentDao;

	/**
	 * get all FringeRule Assignment values from database and assign it to list of
	 * FringeRule Assignment Dto.
	 */
	@Override
	public List<ChangeOfDayAssignmentDto> getChangeOfDayAssignmentList(Integer contractId) throws Exception {
		logger.info("ChangeOfDayAssignmentServiceImpl -> getFringeRuleAssignmentList");
		try {
			List<ChangeOfDayAssignmentDto> changeOfDayAssignmentList = changeOfDayAssignmentDao.getChangeOfDayAssignmentList(contractId);
			return changeOfDayAssignmentList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	/**
	 * adding/updating setup FringeRule Assignment values to database.
	 */

	@Override
	public ChangeOfDayAssignmentDto saveOrUpdateChangeOfDayAssignment(ChangeOfDayAssignmentDto changeOfDayAssignmentDto) throws Exception {
		logger.info("FringeRuleAssignmentServiceImpl -> saveOrUpdateFringeRuleAssignment");
		try {
			ChangeOfDayAssignment changeOfDayAssignment = new ChangeOfDayAssignment();
			if (changeOfDayAssignmentDto.getChangeOfDayRuleAssignmentId() != null && changeOfDayAssignmentDto.getChangeOfDayRuleAssignmentId() > 0) {
				changeOfDayAssignment = getEntityById(ChangeOfDayAssignment.class,changeOfDayAssignmentDto.getChangeOfDayRuleAssignmentId());
				checkConcurrencyControl(changeOfDayAssignment.getUpdateCount(),changeOfDayAssignmentDto.getUpdateCount());
			}
			BeanUtils.copyProperties(changeOfDayAssignmentDto,changeOfDayAssignment);

			if (changeOfDayAssignment.getChangeOfDayRuleAssignmentId() == null || changeOfDayAssignment.getChangeOfDayRuleAssignmentId() <= 0) {
				changeOfDayAssignment.setChangeOfDayRuleAssignmentId(null);
				changeOfDayAssignment.setUpdateCount(0);

			} else {
				changeOfDayAssignment.setUpdateCount(changeOfDayAssignmentDto.getUpdateCount() + 1);
			}
			changeOfDayAssignment.setUpdateDatetime(new Date());
			
			if (changeOfDayAssignment.getContractUnionId() == null || changeOfDayAssignment.getContractUnionId() == 0) {
				changeOfDayAssignment.setContractUnionId(null);
			}
			if (changeOfDayAssignment.getContractUnionScheduleId() == null || changeOfDayAssignment.getContractUnionScheduleId() == 0) {
				changeOfDayAssignment.setContractUnionScheduleId(null);
			}
			if (changeOfDayAssignment.getContractUnionScheduleOccupationId() == null || changeOfDayAssignment.getContractUnionScheduleOccupationId() == 0) {
				changeOfDayAssignment.setContractUnionScheduleOccupationId(null);
			}
			if (changeOfDayAssignment.getBudgetTypeId() == null || changeOfDayAssignment.getBudgetTypeId() == 0) {
				changeOfDayAssignment.setBudgetTypeId(null);
			}
			if (changeOfDayAssignment.getProjectCategoryId() == null || changeOfDayAssignment.getProjectCategoryId() == 0) {
				changeOfDayAssignment.setProjectCategoryId(null);
			}
			if (changeOfDayAssignment.getProjectSpecialRuleId() == null || changeOfDayAssignment.getProjectSpecialRuleId() == 0) {
				changeOfDayAssignment.setProjectSpecialRuleId(null);
			}
			
			changeOfDayAssignment = this.changeOfDayAssignmentDao.saveOrUpdateChangeOfDayAssignment(changeOfDayAssignment);
			BeanUtils.copyProperties(changeOfDayAssignment,changeOfDayAssignmentDto);
			return changeOfDayAssignmentDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setChangeOfDayAssignmentDao(ChangeOfDayAssignmentDao changeOfDayAssignmentDao) {
		this.changeOfDayAssignmentDao = changeOfDayAssignmentDao;
	}

	
}
