package com.capspay.service.rules.impl;

import java.util.Date;
import java.util.List;

import javax.transaction.Transactional;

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
	public List<RestViolationRuleAssignmentDto> getRestViolationRuleAssignmentList(Long contractId) throws Exception {
		logger.info("RestViolationRuleAssignmentServiceImpl -> getRestViolationRuleAssignmentList");
		try {
			return this.restViolationRuleAssignmentDao.getRestViolationRuleAssignmentList(contractId);
		} catch (Exception e) {
			e.printStackTrace();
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

			if (restViolationRuleAssignment.getContractUnionScheduleOccupationId() == null || restViolationRuleAssignment.getContractUnionScheduleOccupationId() <= 0) {
				restViolationRuleAssignment.setContractUnionScheduleOccupationId(null);
			}
			if (restViolationRuleAssignment.getContractUnionScheduleId() == null || restViolationRuleAssignment.getContractUnionScheduleId() <= 0) {
				restViolationRuleAssignment.setContractUnionScheduleId(null);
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
			restViolationRuleAssignment = restViolationRuleAssignmentDao.saveOrUpdateRestViolationRuleAssignment(restViolationRuleAssignment);
			BeanUtils.copyProperties(restViolationRuleAssignment, restViolationRuleAssignmentDto);
			return restViolationRuleAssignmentDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

}
