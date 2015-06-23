package com.capspay.service.system.impl;

import java.util.ArrayList;
import java.util.List;

import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.system.WcMappingDao;
import com.capspay.dto.system.WcMappingDto;
import com.capspay.model.system.WcMapping;
import com.capspay.service.system.WcMappingService;

/**
 * This service class performs CRUD operation for the ax_work_comp_mapping
 * 
 * @author svangara
 *
 */
@Service(value = "wcMappingService")
@Transactional
public class WcMappingServiceImpl implements WcMappingService {

	@Autowired
	WcMappingDao wcMappingDao;

	/**
	 * get all wc mapping values from database and assign it to list of
	 * wcmapping dtos.
	 */
	@Override
	public List<WcMappingDto> getAllWcMappingList(Long idaxWorkCompDef) {
		List<WcMapping> wcMappingsList = wcMappingDao.getAllWcMappingList(idaxWorkCompDef);
		List<WcMappingDto> result = new ArrayList<WcMappingDto>();
		for (WcMapping wcMapping : wcMappingsList) {
			WcMappingDto wcMappingDto = new WcMappingDto();
			BeanUtils.copyProperties(wcMapping, wcMappingDto);
			result.add(wcMappingDto);
		}
		return result;
	}

	public void setWcMappingDao(WcMappingDao wcMappingDao) {
		this.wcMappingDao = wcMappingDao;
	}

}
