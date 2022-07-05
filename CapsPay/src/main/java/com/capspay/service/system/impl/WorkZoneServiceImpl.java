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

import com.capspay.dao.system.WorkZoneDao;
import com.capspay.dto.system.WorkZoneDto;
import com.capspay.model.system.WorkZone;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.system.WorkZoneService;
import com.capspay.utils.ApplicationConstants;

@Service(value = "workZoneService")
@Transactional
public class WorkZoneServiceImpl extends ConcurrencyControllServiceUtility implements WorkZoneService {

	private static final Logger logger = LoggerFactory.getLogger(WorkZoneServiceImpl.class);

	@Autowired
	WorkZoneDao workZoneDao;

	@Override
	@Transactional(readOnly = true)
	public List<WorkZoneDto> getWorkZoneList(String contractType, Integer unionLocalId) throws Exception {
		logger.info("WorkZoneServiceImpl -> getWorkZoneList");
		try {
			/*List<WorkZone> workZoneList = workZoneDao.getWorkZoneList(contractType, unionLocalId);
			List<WorkZoneDto> workZoneDtoList = new ArrayList<WorkZoneDto>();
			for (WorkZone workZone : workZoneList) {
				WorkZoneDto workZoneDto = new WorkZoneDto();
				BeanUtils.copyProperties(workZone, workZoneDto);
				workZoneDtoList.add(workZoneDto);
			}*/
			return workZoneDao.getWorkZoneList(contractType, unionLocalId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public WorkZoneDto saveOrUpateWorkZone(WorkZoneDto workZoneDto) throws Exception {
		logger.info("WorkZoneServiceImpl -> saveOrUpateWorkZone");
		try {
			WorkZone workZone = new WorkZone();
			if (workZoneDto.getWorkZoneId() != null && workZoneDto.getWorkZoneId() > 0) {
				workZone = getEntityById(WorkZone.class, workZoneDto.getWorkZoneId());
				checkConcurrencyControl(workZone.getUpdateCount(), workZoneDto.getUpdateCount());
			}

			BeanUtils.copyProperties(workZoneDto, workZone);

			if (workZone.getWorkZoneId() == null || workZone.getWorkZoneId() <= 0) {
				workZone.setWorkZoneId(null);
				workZone.setUpdateCount(0);
			} else {
				workZone.setUpdateCount(workZoneDto.getUpdateCount() + 1);
			}
			if (workZone.getUnionLocalId() == null || workZone.getUnionLocalId() == 0) {
				workZone.setUnionLocalId(null);
			}
			if (workZone.getContractTypeId() == null || workZone.getContractTypeId() == 0) {
				workZone.setContractTypeId(null);
			}
			
			workZone.setUpdateDatetime(new Date());
			workZone = this.workZoneDao.saveOrUpateWorkZone(workZone);
			BeanUtils.copyProperties(workZone, workZoneDto);
			return workZoneDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional(readOnly = true)
	public List<WorkZoneDto> getWorkZoneComboList(String contractType, Integer unionLocalId) throws Exception {
		logger.info("WorkZoneServiceImpl -> getWorkZoneComboList");
		try {
			List<WorkZoneDto> WorkZoneDtoList = new ArrayList<WorkZoneDto>();
			if (contractType == null) {
				contractType = ApplicationConstants.EMPTY_STRING;
			}
			if (unionLocalId == null) {
				unionLocalId = 0;
			}
			WorkZoneDtoList = workZoneDao.getWorkZoneComboList(contractType, unionLocalId);
			return WorkZoneDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}

	}
	
	@Override
	@Transactional(readOnly = true)
	public List<WorkZoneDto> getWorkZoneComboListByUnionId(String contractType, String unionId) throws Exception {
		logger.info("WorkZoneServiceImpl -> getWorkZoneComboListByUnionId");
		try {
			List<WorkZoneDto> workZoneDtoList = new ArrayList<WorkZoneDto>();
			if (contractType == null) {
				contractType = ApplicationConstants.EMPTY_STRING;
			}
			if (unionId == null) {
				unionId = ApplicationConstants.EMPTY_STRING;
			}
			workZoneDtoList = workZoneDao.getWorkZoneComboListByUnionId(contractType, unionId);
			return workZoneDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setWorkZoneDao(WorkZoneDao workZoneDao) {
		this.workZoneDao = workZoneDao;
	}

}
