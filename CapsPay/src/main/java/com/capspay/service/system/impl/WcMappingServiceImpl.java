package com.capspay.service.system.impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.system.WcMappingDao;
import com.capspay.dto.system.WcMappingDto;
import com.capspay.model.system.WcMapping;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.system.WcMappingService;

/**
 * This service class performs CRUD operation for the ax_work_comp_mapping
 * 
 * @author svangara
 * 
 */
@Service(value = "wcMappingService")
@Transactional
public class WcMappingServiceImpl extends ConcurrencyControllServiceUtility implements WcMappingService {
	private static final Logger logger = LoggerFactory.getLogger(WcMappingServiceImpl.class);

	@Autowired
	WcMappingDao wcMappingDao;

	@Override
	@Transactional(readOnly = true)
	public List<WcMappingDto> getAllWcMappingList(Integer workersCompensationId) throws Exception {
		try {
			logger.info("WcMappingServiceImpl -> getAllWcMappingList");
			List<WcMappingDto> wcMappingsList = wcMappingDao.getAllWcMappingList(workersCompensationId);
			return wcMappingsList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public WcMappingDto saveOrUpdateWcMapping(WcMappingDto wcMappingDto) throws Exception {
		logger.info("WcMappingServiceImpl -> saveOrUpdateWcMapping");
		try {
			WcMapping wcMapping = new WcMapping();
			if (wcMappingDto.getWorkersCompenastionMappingId() != null && wcMappingDto.getWorkersCompenastionMappingId() > 0) {
				wcMapping = getEntityById(WcMapping.class, wcMappingDto.getWorkersCompenastionMappingId());
				checkConcurrencyControl(wcMapping.getUpdateCount(),wcMappingDto.getUpdateCount());
			}
			BeanUtils.copyProperties(wcMappingDto, wcMapping);
			if (wcMapping.getWorkersCompenastionMappingId() == null || wcMapping.getWorkersCompenastionMappingId() <= 0) {
				wcMapping.setWorkersCompenastionMappingId(null);
				wcMapping.setUpdateCount(0);
			} else {
				wcMapping.setUpdateCount(wcMappingDto.getUpdateCount() + 1);
			}
			wcMapping.setUpdateDatetime(new Date());
			wcMapping = this.wcMappingDao.saveOrUpdateWcMapping(wcMapping);
			BeanUtils.copyProperties(wcMapping, wcMappingDto);
			return wcMappingDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setWcMappingDao(WcMappingDao wcMappingDao) {
		this.wcMappingDao = wcMappingDao;
	}
}
