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

import com.capspay.dao.system.WorkZoneDao;
import com.capspay.dto.system.WorkZoneDto;
import com.capspay.model.system.WorkZone;
import com.capspay.service.system.WorkZoneService;

@Service(value = "workZoneService")
@Transactional
public class WorkZoneServiceImpl implements WorkZoneService {

private static final Logger logger = LoggerFactory.getLogger(WorkZoneServiceImpl.class);
	
	@Autowired
	WorkZoneDao workZoneDao;
	
	/**
	 * get all WorkZone values from database and assign it to list of
	 * WorkZone dtos.
	 */

	@Override
	public List<WorkZoneDto> getWorkZoneList(String contractType, Long unionLocalId) {
		List<WorkZone> workZoneList = workZoneDao.getWorkZoneList(contractType, unionLocalId);
		logger.info("WorkZoneServiceImpl -> getWorkZoneList");
		List<WorkZoneDto> workZoneDtoList = new ArrayList<WorkZoneDto>();
		for (WorkZone workZone : workZoneList) {
			WorkZoneDto workZoneDto = new WorkZoneDto();
			BeanUtils.copyProperties(workZone, workZoneDto);
			workZoneDtoList.add(workZoneDto);
		}
		return workZoneDtoList;
	}
	
	/**
	 * adding/updating/deleting  WorkZone values to database.
	 */

	@Override
	public WorkZoneDto saveOrUpateWorkZone(WorkZoneDto workZoneDto) {
		logger.info("WorkZoneServiceImpl -> saveOrUpateWorkZone");		

		WorkZone workZone = new WorkZone();
		BeanUtils.copyProperties(workZoneDto, workZone);
		
		if (workZone.getWorkZoneId() == null || workZone.getWorkZoneId() <= 0) {
			workZone.setWorkZoneId(null);
			workZone.setUpdateCount(0);
		} else {
			workZone.setUpdateCount(workZoneDto.getUpdateCount() + 1);
		}
		if (workZone.getUnionLocalId() == null) {
			workZone.setUnionLocalId(0L);
		}
		workZone.setUpdateDatetime(new Date());
		workZone = this.workZoneDao.saveOrUpateWorkZone(workZone);
		BeanUtils.copyProperties(workZone, workZoneDto);
		return workZoneDto;
	}
	
	@Override
	public List<WorkZoneDto> getWorkZoneComboList(String contractType, Long unionLocalId) {
		logger.info("WorkZoneServiceImpl -> getWorkZoneComboList");
		List<WorkZoneDto> WorkZoneDtoList = new ArrayList<WorkZoneDto>();
		try {
			if (contractType == null) {
				contractType = "";
			}
			if (unionLocalId == null) {
				unionLocalId = 0L;
			}
			WorkZoneDtoList = workZoneDao.getWorkZoneComboList(contractType, unionLocalId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return WorkZoneDtoList;
	}

	public void setWorkZoneDao(WorkZoneDao workZoneDao) {
		this.workZoneDao = workZoneDao;
	}

}
