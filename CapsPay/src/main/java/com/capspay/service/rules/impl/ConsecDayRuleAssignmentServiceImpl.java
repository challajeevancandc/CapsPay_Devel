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
import com.capspay.model.rules.ConsecDayRuleAssignment;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.rules.ConsecDayRuleAssignmentService;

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
			e.printStackTrace();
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
			consecDayRuleAssignment.setUpdateDatetime(new Date());
			
			consecDayRuleAssignment.setBudgetTypeId(consecDayRuleAssignment.getBudgetTypeId() == null || consecDayRuleAssignment.getBudgetTypeId() == 0 ? null : consecDayRuleAssignment.getBudgetTypeId());
			consecDayRuleAssignment.setContractTypeId(consecDayRuleAssignment.getContractTypeId() == null || consecDayRuleAssignment.getContractTypeId() == 0 ? null : consecDayRuleAssignment.getContractTypeId());
			consecDayRuleAssignment.setProjectCategoryId(consecDayRuleAssignment.getProjectCategoryId() == null || consecDayRuleAssignment.getProjectCategoryId() == 0 ? null : consecDayRuleAssignment.getProjectCategoryId());
			consecDayRuleAssignment.setProjectSpecialRuleId(consecDayRuleAssignment.getProjectSpecialRuleId() == null || consecDayRuleAssignment.getProjectSpecialRuleId() == 0 ? null : consecDayRuleAssignment.getProjectSpecialRuleId());
			
			consecDayRuleAssignment = consecDayRuleAssignmentDao.saveOrUpdateConsecDayRuleAssignment(consecDayRuleAssignment);
			BeanUtils.copyProperties(consecDayRuleAssignment, consecDayRuleAssignmentDto);
			return consecDayRuleAssignmentDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

}
