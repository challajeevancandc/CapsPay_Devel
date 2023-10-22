package com.capspay.service.system.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.system.WorkStatusDao;
import com.capspay.dto.combo.TCWorkStatusComboDto;
import com.capspay.dto.combo.WorkStatusComboDto;
import com.capspay.dto.system.WorkStatusDto;
import com.capspay.model.system.WorkStatus;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.system.WorkStatusService;
import com.capspay.utils.ApplicationConstants;

/**
 * This service class performs CRUD operation for the su_work_status
 * 
 * @author svangara
 * 
 */
@Service(value = "workStatusService")
@Transactional
public class WorkStatusServiceImpl extends ConcurrencyControllServiceUtility implements WorkStatusService {
	
	private static final Logger logger = LoggerFactory.getLogger(WorkStatusServiceImpl.class);

	@Autowired
	WorkStatusDao workStatusDao;

	@Override
	@Transactional(readOnly = true)
	public List<WorkStatusDto> getWorkStatusList(String contractType, Integer unionLocalId) throws Exception {
		logger.info("WorkStatusServiceImpl -> getWorkStatusList");
		try {
			return workStatusDao.getWorkStatusList(contractType, unionLocalId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public WorkStatusDto saveOrUpateWorkStatus(WorkStatusDto workStatusDto) throws Exception {
		logger.info("WorkStatusServiceImpl -> saveOrUpateWorkStatus");
		try {
			WorkStatus workStatus = new WorkStatus();
			if (workStatusDto.getWorkStatusId() != null && workStatusDto.getWorkStatusId() > 0) {
				workStatus = getEntityById(WorkStatus.class, workStatusDto.getWorkStatusId());
				checkConcurrencyControl(workStatus.getUpdateCount(), workStatusDto.getUpdateCount());
			}
			BeanUtils.copyProperties(workStatusDto, workStatus);

			if (workStatus.getWorkStatusId() == null || workStatus.getWorkStatusId() <= 0) {
				workStatus.setWorkStatusId(null);
				workStatus.setUpdateCount(0);
			} else {
				workStatus.setUpdateCount(workStatusDto.getUpdateCount() + 1);
			}
			if (workStatus.getUnionLocalId() == null || workStatus.getUnionLocalId() == 0) {
				workStatus.setUnionLocalId(null);
			}
			if (workStatus.getContractTypeId() == null || workStatus.getContractTypeId() == 0) {
				workStatus.setContractTypeId(null);
			}
			workStatus.setUpdateDatetime(new Date());
			workStatus = this.workStatusDao.saveOrUpateWorkStatus(workStatus);
			BeanUtils.copyProperties(workStatus, workStatusDto);
			return workStatusDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional(readOnly = true)
	public List<WorkStatusComboDto> getWorkStatusComboListByDistinctStatus(String filterParam) throws Exception {
		logger.info("WorkStatusServiceImpl -> getWorkStatusComboListByDistinctStatus");
		List<WorkStatusComboDto> workStatusComboDtoDistinctList = new ArrayList<WorkStatusComboDto>();
		try {
			workStatusComboDtoDistinctList = workStatusDao.getWorkStatusComboListByDistinctStatus(filterParam);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return workStatusComboDtoDistinctList;
	}

	@Override
	@Transactional(readOnly = true)
	public List<WorkStatusComboDto> getWorkStatusComboListForDayType() throws Exception {
		logger.info("WorkStatusServiceImpl -> getWorkStatusComboListForDayType");
		List<WorkStatusComboDto> workStatusComboDtoList = new ArrayList<WorkStatusComboDto>();
		try {
			workStatusComboDtoList = workStatusDao.getWorkStatusComboListForDayType();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return workStatusComboDtoList;
	}

	@Override
	@Transactional(readOnly = true)
	public List<WorkStatusComboDto> getWorkStatusComboListAddPayCode() throws Exception {
		logger.info("WorkStatusServiceImpl -> getWorkStatusComboListAddPayCode");
		List<WorkStatusComboDto> workStatusComboDtoList = new ArrayList<WorkStatusComboDto>();
		try {
			workStatusComboDtoList = workStatusDao.getWorkStatusComboListAddPayCode();

			workStatusComboDtoList.add(new WorkStatusComboDto("REG", "REG - Regular Pay")); 
			workStatusComboDtoList.add(new WorkStatusComboDto("STBY", "STBY - Stand By")); 
			workStatusComboDtoList.add(new WorkStatusComboDto("REG+", "REG+ - Regular Pay (made up to guarantee)"));       
			workStatusComboDtoList.add(new WorkStatusComboDto("OREG", "OREG - Over Guarantee")); 
			workStatusComboDtoList.add(new WorkStatusComboDto("HOL", "HOL - Unworked Holiday"));  
			workStatusComboDtoList.add(new WorkStatusComboDto("MA", "MA - Meal Allowance"));       
			workStatusComboDtoList.add(new WorkStatusComboDto("MP", "MP - Meal Penalty"));       
			workStatusComboDtoList.add(new WorkStatusComboDto("LD", "LD - Integer Day Penalty"));       
			workStatusComboDtoList.add(new WorkStatusComboDto("MBUY", "MBUY - Meal Buyout")); 
			workStatusComboDtoList.add(new WorkStatusComboDto("NP", "NP - Night Premium"));      
			
			workStatusComboDtoList.add(new WorkStatusComboDto("PF", "PF - Production Fee"));  
			workStatusComboDtoList.add(new WorkStatusComboDto("RESTV", "RESTV - Rest Violation"));  
			workStatusComboDtoList.add(new WorkStatusComboDto("TRVT", "TRVT - Travel Time"));  
			workStatusComboDtoList.add(new WorkStatusComboDto("*", "* - Any pay type"));       
			workStatusComboDtoList.add(new WorkStatusComboDto("DAY", "DAY - Rolled-up Day"));       
			workStatusComboDtoList.add(new WorkStatusComboDto("DAY6", "DAY6 - Day 6"));      
			workStatusComboDtoList.add(new WorkStatusComboDto("DAY7", "DAY7 - Day 7"));      
			workStatusComboDtoList.add(new WorkStatusComboDto("HWDAY", "HWDAY - Worked Holiday Rolled-up Day"));       
			workStatusComboDtoList.add(new WorkStatusComboDto("HWDAY6", "HWDAY6 - Worked Holiday Day 6"));      
			workStatusComboDtoList.add(new WorkStatusComboDto("HWDAY7", "HWDAY7 - Worked Holiday Day 7"));      
			
			workStatusComboDtoList.add(new WorkStatusComboDto("PWEEK", "PWEEK - Partial Rolled-up Week"));  
			workStatusComboDtoList.add(new WorkStatusComboDto("WEEK", "WEEK - Rolled-up Week"));  
			workStatusComboDtoList.add(new WorkStatusComboDto("WOT", "WOT - Weekly Overtime"));  
			workStatusComboDtoList.add(new WorkStatusComboDto("LOC", "LOC - Location Allowance"));  
			workStatusComboDtoList.add(new WorkStatusComboDto("TLD", "TLD - Truck Loading Bump"));  
			workStatusComboDtoList.add(new WorkStatusComboDto("CONSTR", "CONSTR - Construction"));  
			workStatusComboDtoList.add(new WorkStatusComboDto("HIGH", "HIGH - Work at a height"));  
			workStatusComboDtoList.add(new WorkStatusComboDto("RIG", "RIG - Rigging"));
			
			workStatusComboDtoList.add(new WorkStatusComboDto("PO-HOL", "PO-HOL - Accrued Holiday Payout")); 
			workStatusComboDtoList.add(new WorkStatusComboDto("PO-VAC", "PO-VAC - Accrued Vacation Payout")); 
			workStatusComboDtoList.add(new WorkStatusComboDto("PO-ACC", "PO-ACC - Other Accruals Payout"));
			workStatusComboDtoList.add(new WorkStatusComboDto("SOH", "SOH - Spread of Hours"));
			
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return workStatusComboDtoList;
	}

	@Override
	@Transactional(readOnly = true)
	public List<WorkStatusComboDto> getWorkStatusComboListByStatus(String contractType, String workStatus) throws Exception {
		logger.info("WorkStatusServiceImpl -> getWorkStatusComboListByStatus");
		try {
			if (contractType == null || contractType.isEmpty()) {
				contractType = ApplicationConstants.EMPTY_STRING;
			}
			return this.workStatusDao.getWorkStatusComboListByStatus(contractType, workStatus);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	@Transactional(readOnly = true)
	public List<TCWorkStatusComboDto> getWorkStatusComboListByUnionId(String contractType, String unionId, Integer isInternalUser) throws Exception {
		logger.info("WorkStatusServiceImpl -> getWorkStatusComboListByUnionId");
		try {
			if (contractType == null || contractType.isEmpty()) {
				contractType = ApplicationConstants.EMPTY_STRING;
			}
			return this.workStatusDao.getWorkStatusComboListByUnionId(contractType, unionId, isInternalUser);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setWorkStatusDao(WorkStatusDao workStatusDao) {
		this.workStatusDao = workStatusDao;
	}

}
