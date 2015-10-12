package com.capspay.service.system.impl;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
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

	/**
	 * get all wc mapping values from database and assign it to list of
	 * wcmapping dtos.
	 */
	@Override
	public List<WcMappingDto> getAllWcMappingList(Long workersCompensationId) throws Exception {
		try{
	    logger.info("WcMappingServiceImpl -> getAllWcMappingList");
		List<WcMapping> wcMappingsList = wcMappingDao.getAllWcMappingList(workersCompensationId);
		List<WcMappingDto> result = new ArrayList<WcMappingDto>();
		for (WcMapping wcMapping : wcMappingsList) {
			WcMappingDto wcMappingDto = new WcMappingDto();
			BeanUtils.copyProperties(wcMapping, wcMappingDto);
			result.add(wcMappingDto);
		}
		return result;
		}catch(Exception e){
			throw e;
		}
	}
	
	/**
	 * adding/updating System WcMapping values to database.
	 */

	@Override
	public WcMappingDto saveOrUpdateWcMapping(WcMappingDto wcMappingDto) throws Exception {
		logger.info("WcMappingServiceImpl -> saveOrUpdateWcMapping");
		try{
		WcMapping wcMapping = new WcMapping();
		if (wcMappingDto.getWorkersCompenastionMappingId() != null && wcMappingDto.getWorkersCompenastionMappingId() > 0) {
			wcMapping = getEntityById(WcMapping.class,wcMappingDto.getWorkersCompenastionMappingId());
			checkConcurrencyControl(wcMapping.getUpdateCount(),wcMappingDto.getUpdateCount());
		}
		BeanUtils.copyProperties(wcMappingDto, wcMapping);
		if (wcMapping.getWorkersCompenastionMappingId() <= 0) {
			wcMapping.setWorkersCompenastionMappingId(null);
		}
		wcMapping = this.wcMappingDao.saveOrUpdateWcMapping(wcMapping);
		
		BeanUtils.copyProperties(wcMapping, wcMappingDto);
		return wcMappingDto;
		}catch(Exception e){
			throw e;
		}
	}

	public void setWcMappingDao(WcMappingDao wcMappingDao) {
		this.wcMappingDao = wcMappingDao;
	}

}
