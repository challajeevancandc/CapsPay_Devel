package com.capspay.service.rules.impl;

import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.rules.RestViolationRuleAssignmentDao;
import com.capspay.dto.rules.RestViolationRuleAssignmentDto;
import com.capspay.model.rules.RestViolationRuleAssignment;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.rules.RestViolationRuleAssignmentService;
import com.capspay.utils.ApplicationConstants;

@Service(value = "restViolationRuleAssignmentService")
@Transactional
public class RestViolationRuleAssignmentServiceImpl extends ConcurrencyControllServiceUtility implements RestViolationRuleAssignmentService {
	
	private static final Logger logger = LoggerFactory.getLogger(RestViolationRuleAssignmentServiceImpl.class);

	@Autowired
	RestViolationRuleAssignmentDao restViolationRuleAssignmentDao;

	/**
	 * get all Rest Violation Rule Assignment list of Rules section(admin)
	 * 
	 * @return
	 */
	@Override
	public List<RestViolationRuleAssignmentDto> getRestViolationRuleAssignmentList(Integer contractId) throws Exception {
		logger.info("RestViolationRuleAssignmentServiceImpl -> getRestViolationRuleAssignmentList");
		try {
			return this.restViolationRuleAssignmentDao.getRestViolationRuleAssignmentList(contractId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	/**
	 * For adding/Updating/Deleting Rest Violation Rule Assignment
	 * 
	 */
	@Override
	public RestViolationRuleAssignmentDto saveOrUpdateRestViolationRuleAssignment(RestViolationRuleAssignmentDto restViolationRuleAssignmentDto) throws Exception {
		logger.info("RestViolationRuleAssignmentServiceImpl -> saveOrUpdateRestViolationRuleAssignment");
		try {
			RestViolationRuleAssignment restViolationRuleAssignment = new RestViolationRuleAssignment();
			if (restViolationRuleAssignmentDto.getRestViolationRuleAssignmentId() != null && restViolationRuleAssignmentDto.getRestViolationRuleAssignmentId() > 0) {
				restViolationRuleAssignment = getEntityById(RestViolationRuleAssignment.class, restViolationRuleAssignmentDto.getRestViolationRuleAssignmentId());
				checkConcurrencyControl(restViolationRuleAssignment.getUpdateCount(), restViolationRuleAssignmentDto.getUpdateCount());
			}
			BeanUtils.copyProperties(restViolationRuleAssignmentDto, restViolationRuleAssignment);
			if (restViolationRuleAssignment.getRestViolationRuleAssignmentId() == null || restViolationRuleAssignment.getRestViolationRuleAssignmentId() <= 0) {
				restViolationRuleAssignment.setRestViolationRuleAssignmentId(null);
				restViolationRuleAssignment.setUpdateCount(0);
			} else {
				restViolationRuleAssignment.setUpdateCount(restViolationRuleAssignmentDto.getUpdateCount() + 1);
			}
			restViolationRuleAssignment.setUpdateDatetime(new Date());
			if (restViolationRuleAssignment.getContractUnionId() == null || restViolationRuleAssignment.getContractUnionId() == 0) {
				restViolationRuleAssignment.setContractUnionId(null);
			}
			if (restViolationRuleAssignment.getContractUnionScheduleId() == null || restViolationRuleAssignment.getContractUnionScheduleId() == 0) {
				restViolationRuleAssignment.setContractUnionScheduleId(null);
			}
			if (restViolationRuleAssignment.getContractUnionScheduleOccupationId() == null || restViolationRuleAssignment.getContractUnionScheduleOccupationId() == 0) {
				restViolationRuleAssignment.setContractUnionScheduleOccupationId(null);
			}
			if (restViolationRuleAssignment.getBudgetTypeId() == null || restViolationRuleAssignment.getBudgetTypeId() == 0) {
				restViolationRuleAssignment.setBudgetTypeId(null);
			}
			if (restViolationRuleAssignment.getContractTypeId() == null || restViolationRuleAssignment.getContractTypeId() == 0) {
				restViolationRuleAssignment.setContractTypeId(null);
			}
			if (restViolationRuleAssignment.getProjectCategoryId() == null || restViolationRuleAssignment.getProjectCategoryId() == 0) {
				restViolationRuleAssignment.setProjectCategoryId(null);
			}
			
			restViolationRuleAssignment = restViolationRuleAssignmentDao.saveOrUpdateRestViolationRuleAssignment(restViolationRuleAssignment);
			BeanUtils.copyProperties(restViolationRuleAssignment, restViolationRuleAssignmentDto);
			return restViolationRuleAssignmentDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	public String deleteRestviolRuleAssignment(List<RestViolationRuleAssignmentDto> restViolationRuleAssignmentDto) {
		logger.info("RestViolationRuleAssignmentServiceImpl -> deleteRestviolRuleAssignment");
		try {
		this.restViolationRuleAssignmentDao.deleteRestviolRuleAssignment(restViolationRuleAssignmentDto);
		return ApplicationConstants.RECORDS_DELETED;
		}
		catch(Exception e) {
			throw e;
		}
	}

}
