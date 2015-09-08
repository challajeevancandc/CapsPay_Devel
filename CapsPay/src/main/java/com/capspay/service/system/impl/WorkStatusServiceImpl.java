package com.capspay.service.system.impl;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.system.WorkStatusDao;
import com.capspay.dto.combo.WorkStatusComboDto;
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
	private static final Logger logger = LoggerFactory
			.getLogger(WorkStatusServiceImpl.class);

	@Autowired
	WorkStatusDao workStatusDao;

	/**
	 * to get the all Work Status Combo List By Distinct Status
	 * 
	 * @author svangara
	 */

	@Override
	public List<WorkStatusComboDto> getWorkStatusComboListByDistinctStatus(
			String filterParam) {
		List<WorkStatus> workStatusList = workStatusDao.getWorkStatusComboListByDistinctStatus(filterParam);
		logger.info("WorkStatusServiceImpl -> getWorkStatusComboListByDistinctStatus");
		List<WorkStatusComboDto> workStatusComboDtoList = new ArrayList<WorkStatusComboDto>();
		for (WorkStatus workStatus : workStatusList) {
			WorkStatusComboDto workStatusComboDto = new WorkStatusComboDto();
			// workStatusComboDto.setId((Long) workStatus[0]);
			workStatusComboDto.setWorkStatusDesc(workStatus.getWorkStatusDesc());
			workStatusComboDto.setWorkStatus(workStatus.getWorkStatus());
			workStatusComboDtoList.add(workStatusComboDto);
		}
		return workStatusComboDtoList;
	}

	public void setWorkStatusDao(WorkStatusDao workStatusDao) {
		this.workStatusDao = workStatusDao;
	}

}
