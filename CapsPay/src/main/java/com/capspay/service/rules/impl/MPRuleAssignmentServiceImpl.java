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

import com.capspay.dao.rules.MPRuleAssignmentDao;
import com.capspay.dto.rules.MPRuleAssignmentDto;
import com.capspay.model.rules.MPRuleAssignment;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.rules.MPRuleAssignmentService;
import com.capspay.utils.ApplicationConstants;


/**
 * @author apuppala
 *
 */
@Service(value = "mpRuleAssignmentService")
@Transactional
public class MPRuleAssignmentServiceImpl extends ConcurrencyControllServiceUtility implements MPRuleAssignmentService {
	
	private static final Logger logger = LoggerFactory.getLogger(MPRuleAssignmentServiceImpl.class);
	
	@Autowired
	MPRuleAssignmentDao mpRuleAssignmentDao;
	
	SimpleDateFormat simpleDateFormat = new SimpleDateFormat("yyyy-M-dd");

	@Override
	public List<MPRuleAssignmentDto> getMPRuleAssignmentList(Integer contractId) throws Exception {
		logger.info("OTRuleAssignmentServiceImpl -> getMPRuleAssignmentList");
		try {
			return this.mpRuleAssignmentDao.getMPRuleAssignmentList(contractId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public MPRuleAssignmentDto saveOrUpdateMPRuleAssignment(MPRuleAssignmentDto mpRuleAssignmentDto) throws Exception {
		logger.info("MPRuleAssignmentServiceImpl -> saveOrUpdateMPRuleAssignment");
		try {
			Date effectiveDate = simpleDateFormat.parse("2008-01-01");
			MPRuleAssignment mpRuleAssignment = new MPRuleAssignment();
			if (mpRuleAssignmentDto.getMealPenaltyAssignmentId() != null && mpRuleAssignmentDto.getMealPenaltyAssignmentId() > 0) {
				mpRuleAssignment = getEntityById(MPRuleAssignment.class, mpRuleAssignmentDto.getMealPenaltyAssignmentId());
				checkConcurrencyControl(mpRuleAssignment.getUpdateCount(), mpRuleAssignmentDto.getUpdateCount());
			}
			BeanUtils.copyProperties(mpRuleAssignmentDto, mpRuleAssignment);
			if (mpRuleAssignment.getMealPenaltyAssignmentId() == null || mpRuleAssignment.getMealPenaltyAssignmentId() < 1) {
				mpRuleAssignment.setMealPenaltyAssignmentId(null);
				mpRuleAssignment.setUpdateCount(0);
			} else {
				mpRuleAssignment.setUpdateCount(mpRuleAssignmentDto.getUpdateCount() + 1);
			}
			if (mpRuleAssignment.getContractUnionId() == null || mpRuleAssignment.getContractUnionId() == 0) {
				mpRuleAssignment.setContractUnionId(null); 
			}
			if (mpRuleAssignment.getContractUnionScheduleId() == null || mpRuleAssignment.getContractUnionScheduleId() == 0) {
				mpRuleAssignment.setContractUnionScheduleId(null);
			}
			if (mpRuleAssignment.getContractUnionScheduleOccupationId() == null || mpRuleAssignment.getContractUnionScheduleOccupationId() == 0) {
				mpRuleAssignment.setContractUnionScheduleOccupationId(null);
			}
			if (mpRuleAssignment.getBudgetTypeId() == null || mpRuleAssignment.getBudgetTypeId() == 0) {
				mpRuleAssignment.setBudgetTypeId(null);
			}
			if (mpRuleAssignment.getContractTypeId() == null || mpRuleAssignment.getContractTypeId() == 0) {
				mpRuleAssignment.setContractTypeId(null);
			}
			if (mpRuleAssignment.getProjectCategoryId() == null || mpRuleAssignment.getProjectCategoryId() == 0) {
				mpRuleAssignment.setProjectCategoryId(null);
			}
			if (mpRuleAssignment.getProjectSpecialRuleId() == null || mpRuleAssignment.getProjectSpecialRuleId() == 0) {
				mpRuleAssignment.setProjectSpecialRuleId(null);
			}
			
			mpRuleAssignment.setUpdateDatetime(new Date());
			mpRuleAssignment.setEffectiveDate(effectiveDate);
			mpRuleAssignment = mpRuleAssignmentDao.saveOrUpdateMPRuleAssignment(mpRuleAssignment);
			BeanUtils.copyProperties(mpRuleAssignment, mpRuleAssignmentDto);
			mpRuleAssignmentDto.setUserId(mpRuleAssignmentDao.getUserName(mpRuleAssignment.getUpdateUser()));
			return mpRuleAssignmentDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	public String deleteMpRuleAssignment(List<MPRuleAssignmentDto> mpRuleAssignmentDto) {
		logger.info("MPRuleAssignmentServiceImpl -> deleteMpRuleAssignment");
		try {
		this.mpRuleAssignmentDao.deleteMpRuleAssignment(mpRuleAssignmentDto);
		return ApplicationConstants.RECORDS_DELETED;
		}
		catch(Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

}
