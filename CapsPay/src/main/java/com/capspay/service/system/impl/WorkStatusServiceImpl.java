package com.capspay.service.system.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.system.WorkStatusDao;
import com.capspay.dto.combo.WorkStatusComboDto;
import com.capspay.dto.system.WorkStatusDto;
import com.capspay.model.system.WorkStatus;
import com.capspay.service.system.WorkStatusService;

/**
 * This service class performs CRUD operation for the su_work_status
 * 
 * @author svangara
 * 
 */
@Service(value = "workStatusService")
@Transactional
public class WorkStatusServiceImpl implements WorkStatusService {
	private static final Logger logger = LoggerFactory.getLogger(WorkStatusServiceImpl.class);

	@Autowired
	WorkStatusDao workStatusDao;

	/**
	 * get all WorkStatus values from database and assign it to list of
	 * WorkStatus dtos.
	 */

	@Override
	public List<WorkStatusDto> getWorkStatusList(String contractType, Long unionLocalId) {
		List<WorkStatus> workStatusList = workStatusDao.getWorkStatusList(contractType, unionLocalId);
		logger.info("WorkStatusServiceImpl -> getWorkStatusList");
		List<WorkStatusDto> workStatusDtoList = new ArrayList<WorkStatusDto>();
		for (WorkStatus workStatus : workStatusList) {
			WorkStatusDto workStatusDto = new WorkStatusDto();
			BeanUtils.copyProperties(workStatus, workStatusDto);
			workStatusDtoList.add(workStatusDto);
		}
		return workStatusDtoList;
	}
	
	/**
	 * adding/updating/deleting  WorkStatus values to database.
	 */

	@Override
	public WorkStatusDto saveOrUpateWorkStatus(WorkStatusDto workStatusDto) {
		logger.info("WorkStatusServiceImpl -> saveOrUpateWorkStatus");		

		WorkStatus workStatus = new WorkStatus();
		BeanUtils.copyProperties(workStatusDto, workStatus);
		
		if (workStatus.getWorkStatusId() == null || workStatus.getWorkStatusId() <= 0) {
			workStatus.setWorkStatusId(null);
			workStatus.setUpdateCount(0);
		} else {
			workStatus.setUpdateCount(workStatusDto.getUpdateCount() + 1);
		}
		if (workStatus.getUnionLocalId() == null) {
			workStatus.setUnionLocalId(0L);
		}
		workStatus.setUpdateDatetime(new Date());
		workStatus = this.workStatusDao.saveOrUpateWorkStatus(workStatus);
		BeanUtils.copyProperties(workStatus, workStatusDto);
		return workStatusDto;
	}
	
	/**
	 * to get the all Work Status Combo List By Distinct Status
	 * 
	 * @author svangara
	 */

	@Override
	public List<WorkStatusComboDto> getWorkStatusComboListByDistinctStatus(
			String filterParam) {
		List<WorkStatus> workStatusComboList = workStatusDao.getWorkStatusComboListByDistinctStatus(filterParam);
		logger.info("WorkStatusServiceImpl -> getWorkStatusComboListByDistinctStatus");
		List<WorkStatusComboDto> workStatusComboDtoList = new ArrayList<WorkStatusComboDto>();
		for (WorkStatus workStatus : workStatusComboList) {
			WorkStatusComboDto workStatusComboDto = new WorkStatusComboDto();
			// workStatusComboDto.setId((Long) workStatus[0]);
			workStatusComboDto.setWorkStatusDescription(workStatus.getWorkStatusDescription());
			workStatusComboDto.setWorkStatus(workStatus.getWorkStatus());
			workStatusComboDtoList.add(workStatusComboDto);
		}
		return workStatusComboDtoList;
	}

	/**
	 * to get the all Work Status combo list for Day type
	 * 
	 * @author svangara
	 */

	@Override
	public List<WorkStatusComboDto> getWorkStatusComboListForDayType() {
		logger.info("WorkStatusServiceImpl -> getWorkStatusComboListForDayType");
		List<WorkStatusComboDto> workStatusComboDtoList = new ArrayList<WorkStatusComboDto>();
		try {
			workStatusComboDtoList = workStatusDao.getWorkStatusComboListForDayType();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return workStatusComboDtoList;
	}
	
	public void setWorkStatusDao(WorkStatusDao workStatusDao) {
		this.workStatusDao = workStatusDao;
	}

}
