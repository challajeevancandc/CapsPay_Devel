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
import com.capspay.dao.rules.FringeRuleAssignmentDao;
import com.capspay.dto.rules.FringeRuleAssignmentDto;
import com.capspay.model.rules.FringeRuleAssignment;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.rules.FringeRuleAssignmentService;
import com.capspay.utils.ApplicationConstants;

@Service(value = "fringeRuleAssignmentService")
@Transactional
public class FringeRuleAssignmentServiceImpl extends ConcurrencyControllServiceUtility implements FringeRuleAssignmentService {

	private static final Logger logger = LoggerFactory.getLogger(FringeRuleAssignmentServiceImpl.class);

	SimpleDateFormat simpleDateFormat = new SimpleDateFormat("yyyy-M-dd");
	@Autowired
	FringeRuleAssignmentDao fringeRuleAssignmentDao;

	/**
	 * get all FringeRule Assignment values from database and assign it to list of
	 * FringeRule Assignment Dto.
	 */
	@Override
	public List<FringeRuleAssignmentDto> getFringeRuleAssignmentList(Integer contractId) throws Exception {
		logger.info("FringeRuleAssignmentServiceImpl -> getFringeRuleAssignmentList");
		try {
			List<FringeRuleAssignmentDto> fringeRuleAssignmentList = fringeRuleAssignmentDao.getFringeRuleAssignmentList(contractId);
			return fringeRuleAssignmentList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	/**
	 * adding/updating setup FringeRule Assignment values to database.
	 */

	@Override
	public FringeRuleAssignmentDto saveOrUpdateFringeRuleAssignment(FringeRuleAssignmentDto fringeRuleAssignmentDto) throws Exception {
		logger.info("FringeRuleAssignmentServiceImpl -> saveOrUpdateFringeRuleAssignment");
		try {
			FringeRuleAssignment fringeRuleAssignment = new FringeRuleAssignment();
			if (fringeRuleAssignmentDto.getFringeRuleAssignmentId() != null && fringeRuleAssignmentDto.getFringeRuleAssignmentId() > 0) {
				fringeRuleAssignment = getEntityById(FringeRuleAssignment.class,fringeRuleAssignmentDto.getFringeRuleAssignmentId());
				checkConcurrencyControl(fringeRuleAssignment.getUpdateCount(),fringeRuleAssignmentDto.getUpdateCount());
			}
			BeanUtils.copyProperties(fringeRuleAssignmentDto,fringeRuleAssignment);

			if (fringeRuleAssignment.getFringeRuleAssignmentId() == null || fringeRuleAssignment.getFringeRuleAssignmentId() <= 0) {
				fringeRuleAssignment.setFringeRuleAssignmentId(null);
				fringeRuleAssignment.setUpdateCount(0);
			} else {
				fringeRuleAssignment.setUpdateCount(fringeRuleAssignmentDto.getUpdateCount() + 1);
			}
			fringeRuleAssignment.setUpdateDatetime(new Date());
			if (fringeRuleAssignment.getContractUnionScheduleOccupationId() == null || fringeRuleAssignment.getContractUnionScheduleOccupationId() == 0) {
				fringeRuleAssignment.setContractUnionScheduleOccupationId(null);
			}
			if (fringeRuleAssignment.getContractUnionId() == null || fringeRuleAssignment.getContractUnionId() == 0) {
				fringeRuleAssignment.setContractUnionId(null);
			}
			if (fringeRuleAssignment.getContractUnionScheduleId() == null || fringeRuleAssignment.getContractUnionScheduleId() == 0) {
				fringeRuleAssignment.setContractUnionScheduleId(null);
			}
			if (fringeRuleAssignment.getBudgetTypeId() == null || fringeRuleAssignment.getBudgetTypeId() == 0) {
				fringeRuleAssignment.setBudgetTypeId(null);
			}
			if (fringeRuleAssignment.getProjectCategoryId() == null || fringeRuleAssignment.getProjectCategoryId() == 0) {
				fringeRuleAssignment.setProjectCategoryId(null);
			}
			if (fringeRuleAssignment.getProjectSpecialRuleId() == null || fringeRuleAssignment.getProjectSpecialRuleId() == 0) {
				fringeRuleAssignment.setProjectSpecialRuleId(null);
			}
			if (fringeRuleAssignment.getHireLocationId() == null || fringeRuleAssignment.getHireLocationId() == 0) {
				fringeRuleAssignment.setHireLocationId(null);
			}
			fringeRuleAssignment = this.fringeRuleAssignmentDao.saveOrUpdateFringeRuleAssignment(fringeRuleAssignment);
			BeanUtils.copyProperties(fringeRuleAssignment,fringeRuleAssignmentDto);
			return fringeRuleAssignmentDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public FringeRuleAssignmentDao getFringeRuleAssignmentDao() {
		return fringeRuleAssignmentDao;
	}

	public void setFringeRuleAssignmentDao(FringeRuleAssignmentDao fringeRuleAssignmentDao) {
		this.fringeRuleAssignmentDao = fringeRuleAssignmentDao;
	}
	public String deleteFringeRuleAssignment(List<FringeRuleAssignmentDto> fringeRuleAssignmentDto) {
		logger.info("FringeRuleAssignmentServiceImpl -> deleteFringeRuleAssignment");
		try {
		this.fringeRuleAssignmentDao.deleteFringeRuleAssignment(fringeRuleAssignmentDto);
		return ApplicationConstants.RECORDS_DELETED;
		}
		catch(Exception e) {
			throw e;
		}
	}


}
