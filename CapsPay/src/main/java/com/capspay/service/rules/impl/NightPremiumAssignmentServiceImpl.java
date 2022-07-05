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

import com.capspay.dao.rules.NightPremiumAssignmentDao;
import com.capspay.dto.rules.NightPremiumAssignmentDto;
import com.capspay.model.rules.NightPremiumAssignment;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.rules.NightPremiumAssignmentService;
import com.capspay.utils.ApplicationConstants;

@Service(value = "nightPremiumAssignmentService")
@Transactional
public class NightPremiumAssignmentServiceImpl extends ConcurrencyControllServiceUtility implements NightPremiumAssignmentService {
	
	private static final Logger logger = LoggerFactory.getLogger(NightPremiumAssignmentServiceImpl.class);

	SimpleDateFormat simpleDateFormat = new SimpleDateFormat("yyyy-M-dd");
	@Autowired
	NightPremiumAssignmentDao nightPremiumAssignmentDao;

	/**
	 * get all NightPremium Assignment values from database and assign it to list of
	 * NightPremium Assignment Dto.
	 */
	@Override
	public List<NightPremiumAssignmentDto> getNightPremiumAssignmentList(Integer contractId) throws Exception {
		logger.info("NightPremiumAssignmentServiceImpl -> getNightPremiumAssignmentList");
		try {
			List<NightPremiumAssignmentDto> nightPremiumAssignmentList = nightPremiumAssignmentDao.getNightPremiumAssignmentList(contractId);
			return nightPremiumAssignmentList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	/**
	 * adding/updating setup NightPremium Assignment values to database.
	 */

	@Override
	public NightPremiumAssignmentDto saveOrUpdateNightPremiumAssignment(NightPremiumAssignmentDto nightPremiumAssignmentDto) throws Exception {
		logger.info("NightPremiumAssignmentServiceImpl -> saveOrUpdateNightPremiumAssignment");
		try {
			Date effectiveDate = simpleDateFormat.parse("2008-01-01");
			NightPremiumAssignment nightPremiumAssignment = new NightPremiumAssignment();
			if (nightPremiumAssignmentDto.getNightPremiumAssignmentId() != null && nightPremiumAssignmentDto.getNightPremiumAssignmentId() > 0) {
				nightPremiumAssignment = getEntityById(NightPremiumAssignment.class,nightPremiumAssignmentDto.getNightPremiumAssignmentId());
				checkConcurrencyControl(nightPremiumAssignment.getUpdateCount(),nightPremiumAssignmentDto.getUpdateCount());
			}
			BeanUtils.copyProperties(nightPremiumAssignmentDto,nightPremiumAssignment);

			if (nightPremiumAssignment.getNightPremiumAssignmentId() == null || nightPremiumAssignment.getNightPremiumAssignmentId() <= 0) {
				nightPremiumAssignment.setNightPremiumAssignmentId(null);
				nightPremiumAssignment.setUpdateCount(0);
			} else {
				nightPremiumAssignment.setUpdateCount(nightPremiumAssignmentDto.getUpdateCount() + 1);
			}
			nightPremiumAssignment.setUpdateDatetime(new Date());
			if (nightPremiumAssignment.getContractUnionScheduleOccupationId() == null || nightPremiumAssignment.getContractUnionScheduleOccupationId() == 0) {
				nightPremiumAssignment.setContractUnionScheduleOccupationId(null);
			}
			if (nightPremiumAssignment.getContractUnionId() == null || nightPremiumAssignment.getContractUnionId() == 0) {
				nightPremiumAssignment.setContractUnionId(null);
			}
			if (nightPremiumAssignment.getContractUnionScheduleId() == null || nightPremiumAssignment.getContractUnionScheduleId() == 0) {
				nightPremiumAssignment.setContractUnionScheduleId(null);
			}
			if (nightPremiumAssignment.getBudgetTypeId() == null || nightPremiumAssignment.getBudgetTypeId() == 0) {
				nightPremiumAssignment.setBudgetTypeId(null);
			}
			if (nightPremiumAssignment.getContractTypeId() == null || nightPremiumAssignment.getContractTypeId() == 0) {
				nightPremiumAssignment.setContractTypeId(null);
			}
			if (nightPremiumAssignment.getProjectCategoryId() == null || nightPremiumAssignment.getProjectCategoryId() == 0) {
				nightPremiumAssignment.setProjectCategoryId(null);
			}
			if (nightPremiumAssignment.getProjectSpecialRuleId() == null || nightPremiumAssignment.getProjectSpecialRuleId() == 0) {
				nightPremiumAssignment.setProjectSpecialRuleId(null);
			}
			
			nightPremiumAssignment.setEffectiveDate(effectiveDate);
			nightPremiumAssignment.setWorkState(ApplicationConstants.EMPTY_STRING);
			nightPremiumAssignment = this.nightPremiumAssignmentDao.saveOrUpdateNightPremiumAssignment(nightPremiumAssignment);
			BeanUtils.copyProperties(nightPremiumAssignment,nightPremiumAssignmentDto);
			return nightPremiumAssignmentDto;

		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setNightPremiumAssignmentDao(
			NightPremiumAssignmentDao nightPremiumAssignmentDao) {
		this.nightPremiumAssignmentDao = nightPremiumAssignmentDao;
	}

}
