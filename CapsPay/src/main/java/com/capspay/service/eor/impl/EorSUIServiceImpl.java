package com.capspay.service.eor.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.eor.EorSUIDao;
import com.capspay.dto.eor.EorSUIDto;
import com.capspay.model.eor.EorSUI;
import com.capspay.service.eor.EorSUIService;

/**
 * This service class performs CRUD operation for the aa_eor_sui(eor EorSUI)
 * table
 * 
 * @author svangara
 * 
 */
@Service(value = "eorSUIService")
@Transactional
public class EorSUIServiceImpl implements EorSUIService {
	private static final Logger logger = LoggerFactory
			.getLogger(EorSUIServiceImpl.class);

	@Autowired
	EorSUIDao eorSUIDao;

	/**
	 * get all EorSUI values from database and assign it to list of EorSUI dtos.
	 */
	@Override
	public List<EorSUIDto> getEorSUIList(Long ideor, Integer year) {
		List<EorSUI> eorSUIList = eorSUIDao.getEorSUIList(ideor, year);
		logger.info("EorSUIServiceImpl -> getEorSUIList");
		List<EorSUIDto> result = new ArrayList<EorSUIDto>();
		for (EorSUI eorSUI : eorSUIList) {
			EorSUIDto eorSUIDto = new EorSUIDto();
			BeanUtils.copyProperties(eorSUI, eorSUIDto);
			result.add(eorSUIDto);
		}
		return result;
	}

	/**
	 * adding/updating setup EorSUI values to database.
	 */

	@Override
	public EorSUIDto saveOrUpdateEorSUI(EorSUIDto eorSUIDto) {
		eorSUIDto.setUpdateUser(8264L);
		EorSUI eorSUI = new EorSUI();
		BeanUtils.copyProperties(eorSUIDto, eorSUI);
		eorSUI = this.eorSUIDao.saveOrUpdateEorSUI(eorSUI);
		logger.info("EorSUIServiceImpl -> saveOrUpdateEorSUI");
		BeanUtils.copyProperties(eorSUI, eorSUIDto);
		return eorSUIDto;
	}

	/**
	 * to get the all Year combo from EorSUI
	 * 
	 * @author svangara
	 */

	@Override
	public List<EorSUIDto> getYearComboList(Long ideor, String filterParam) {
		List<Object[]> yearList = eorSUIDao
				.getYearComboList(ideor, filterParam);
		List<EorSUIDto> eorSUIDtoYearList = new ArrayList<EorSUIDto>();
		for (Object[] year : yearList) {
			EorSUIDto eorSUIDto = new EorSUIDto();
			eorSUIDto.setYear((Integer) year[0]);
			eorSUIDtoYearList.add(eorSUIDto);
		}
		return eorSUIDtoYearList;
	}

	public void setEorSUIDao(EorSUIDao eorSUIDao) {
		this.eorSUIDao = eorSUIDao;
	}

}
