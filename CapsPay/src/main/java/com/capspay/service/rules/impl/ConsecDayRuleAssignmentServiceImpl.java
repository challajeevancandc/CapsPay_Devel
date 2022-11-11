package com.capspay.service.rules.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.rules.ConsecDayRuleAssignmentDao;
import com.capspay.dto.rules.ConsecDayRuleAssignmentDto;
import com.capspay.dto.rules.OTRuleAssignmentDto;
import com.capspay.model.rules.ConsecDayRuleAssignment;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.rules.ConsecDayRuleAssignmentService;
import com.capspay.utils.ApplicationConstants;

@Service(value = "consecDayRuleAssignmentService")
@Transactional
public class ConsecDayRuleAssignmentServiceImpl extends ConcurrencyControllServiceUtility implements ConsecDayRuleAssignmentService {
	
	private static final Logger logger = LoggerFactory.getLogger(ConsecDayRuleAssignmentServiceImpl.class);
	
	@Autowired
	ConsecDayRuleAssignmentDao consecDayRuleAssignmentDao;

	/**
	 * get all Consec Day Rule Assignment list of Rules section(admin)
	 * 
	 * @return
	 */
	@Override
	public List<ConsecDayRuleAssignmentDto> getConsecDayRuleAssignmentList(Integer contractId) throws Exception {
		logger.info("ConsecDayRuleAssignmentServiceImpl -> getConsecDayRuleAssignmentList");
		try {
			List<ConsecDayRuleAssignmentDto> consecDayRuleAssignmentDtoList = new ArrayList<ConsecDayRuleAssignmentDto>();
			consecDayRuleAssignmentDtoList = this.consecDayRuleAssignmentDao.getConsecDayRuleAssignmentList(contractId);
			return consecDayRuleAssignmentDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	/**
	 * For adding/Updating/Deleting Consec Day Rule Assignment
	 * 
	 */
	@Override
	public ConsecDayRuleAssignmentDto saveOrUpdateConsecDayRuleAssignment(ConsecDayRuleAssignmentDto consecDayRuleAssignmentDto) throws Exception {
		logger.info("ConsecDayRuleAssignmentServiceImpl -> saveOrUpdateConsecDayRuleAssignment");
		try {
			ConsecDayRuleAssignment consecDayRuleAssignment = new ConsecDayRuleAssignment();
			if (consecDayRuleAssignmentDto.getConsecutiveDayRuleAssignmentId() != null && consecDayRuleAssignmentDto.getConsecutiveDayRuleAssignmentId() > 0) {
				consecDayRuleAssignment = getEntityById(ConsecDayRuleAssignment.class, consecDayRuleAssignmentDto.getConsecutiveDayRuleAssignmentId());
				checkConcurrencyControl(consecDayRuleAssignment.getUpdateCount(), consecDayRuleAssignmentDto.getUpdateCount());
			}
			BeanUtils.copyProperties(consecDayRuleAssignmentDto, consecDayRuleAssignment);
			logger.info("ConsecDayRuleAssignmentServiceImpl -> saveOrUpdateConsecDayRuleAssignment");
			if (consecDayRuleAssignment.getConsecutiveDayRuleAssignmentId() == null || consecDayRuleAssignment.getConsecutiveDayRuleAssignmentId() <= 0) {
				consecDayRuleAssignment.setConsecutiveDayRuleAssignmentId(null);
				consecDayRuleAssignment.setUpdateCount(0);
			} else {
				consecDayRuleAssignment.setUpdateCount(consecDayRuleAssignmentDto.getUpdateCount() + 1);
			}
		
			consecDayRuleAssignment.setUpdateDatetime(new Date());
			if (consecDayRuleAssignment.getContractUnionId() == null || consecDayRuleAssignment.getContractUnionId() == 0) {
				consecDayRuleAssignment.setContractUnionId(null);
			}
			if (consecDayRuleAssignment.getContractUnionScheduleId() == null || consecDayRuleAssignment.getContractUnionScheduleId() == 0) {
				consecDayRuleAssignment.setContractUnionScheduleId(null);
			}
			if (consecDayRuleAssignment.getContractUnionScheduleOccupationId() == null || consecDayRuleAssignment.getContractUnionScheduleOccupationId() == 0) {
				consecDayRuleAssignment.setContractUnionScheduleOccupationId(null);
			}
			if (consecDayRuleAssignment.getBudgetTypeId() == null || consecDayRuleAssignment.getBudgetTypeId() == 0) {
				consecDayRuleAssignment.setBudgetTypeId(null);
			}
			if (consecDayRuleAssignment.getProjectCategoryId() == null || consecDayRuleAssignment.getProjectCategoryId() == 0) {
				consecDayRuleAssignment.setProjectCategoryId(null);
			}
			if (consecDayRuleAssignment.getProjectSpecialRuleId() == null || consecDayRuleAssignment.getProjectSpecialRuleId() == 0) {
				consecDayRuleAssignment.setProjectSpecialRuleId(null);
			}
			if (consecDayRuleAssignment.getContractTypeId() == null || consecDayRuleAssignment.getContractTypeId() == 0) {
				consecDayRuleAssignment.setContractTypeId(null);
			}
			consecDayRuleAssignment.setUpdateDatetime(new Date());
			
			consecDayRuleAssignment = consecDayRuleAssignmentDao.saveOrUpdateConsecDayRuleAssignment(consecDayRuleAssignment);
			BeanUtils.copyProperties(consecDayRuleAssignment, consecDayRuleAssignmentDto);
			return consecDayRuleAssignmentDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	public String deleteConsecRuleAssignment(List<ConsecDayRuleAssignmentDto> consecDayRuleAssignmentDto) {
		logger.info("ConsecDayRuleAssignmentServiceImpl -> deleteConsecRuleAssignment");
		try {
		this.consecDayRuleAssignmentDao.deleteConsecRuleAssignment(consecDayRuleAssignmentDto);
		return ApplicationConstants.RECORDS_DELETED;
		}
		catch(Exception e) {
			throw e;
		}
	}

}
