package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.WcCodeDao;
import com.capspay.dto.combo.WcCodeComboDto;
import com.capspay.dto.setup.WcCodeDto;
import com.capspay.model.setup.WcCode;
import com.capspay.service.setup.WcCodeService;

/**
 * This service class performs CRUD operation for the cf_wc_code(setup WcCode)
 * table
 * 
 * @author svangara
 * 
 */
@Service(value = "wcCodeService")
@Transactional
public class WcCodeServiceImpl implements WcCodeService {
	private static final Logger logger = LoggerFactory
			.getLogger(WcCodeServiceImpl.class);

	@Autowired
	WcCodeDao wcCodeDao;

	/**
	 * get all WcCode values from database and assign it to list of WcCode dtos.
	 */
	@Override
	public List<WcCodeDto> getWcCodeList() {
		List<WcCode> wcCodeList = wcCodeDao.getWcCodeList();
		logger.info("WcCodeServiceImpl -> getWcCodeList");
		List<WcCodeDto> result = new ArrayList<WcCodeDto>();
		for (WcCode wcCode : wcCodeList) {
			WcCodeDto wcCodeDto = new WcCodeDto();
			BeanUtils.copyProperties(wcCode, wcCodeDto);
			result.add(wcCodeDto);
		}
		return result;
	}

	/**
	 * adding/updating setup WcCode values to database.
	 */

	@Override
	public WcCodeDto saveOrUpdateWcCode(WcCodeDto wcCodeDto) {
		WcCode wcCode = new WcCode();
		BeanUtils.copyProperties(wcCodeDto, wcCode);
		if (wcCode.getWcCodeId() <= 0) {
			wcCode.setWcCodeId(null);
		}
		wcCode = this.wcCodeDao.saveOrUpdateWcCode(wcCode);
		logger.info("WcCodeServiceImpl -> saveOrUpdateLocation");
		BeanUtils.copyProperties(wcCode, wcCodeDto);
		return wcCodeDto;
	}

	/**
	 * to get the all WcCode combo list
	 * 
	 * @author svangara
	 */

	@Override
	public List<WcCodeComboDto> getWcCodeComboList(String filterParam) {
		List<WcCode> wcCodeList = wcCodeDao.getWcCodeComboList(filterParam);
		logger.info("WcCodeServiceImpl -> getWcCodeComboList");
		List<WcCodeComboDto> wcCodeComboDtoList = new ArrayList<WcCodeComboDto>();
		for (WcCode wcCode : wcCodeList) {
			WcCodeComboDto wcCodeComboDto = new WcCodeComboDto();
			wcCodeComboDto.setWcCodeId(wcCode.getWcCodeId());
			wcCodeComboDto.setWcCode(wcCode.getWcCode());
			wcCodeComboDto.setDescription(wcCode.getDescription());
			wcCodeComboDtoList.add(wcCodeComboDto);
		}
		return wcCodeComboDtoList;
	}

	public void setWcCodeDao(WcCodeDao wcCodeDao) {
		this.wcCodeDao = wcCodeDao;
	}

}
