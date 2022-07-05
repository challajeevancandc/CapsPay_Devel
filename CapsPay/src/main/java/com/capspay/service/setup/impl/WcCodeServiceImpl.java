package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.WcCodeDao;
import com.capspay.dto.combo.WcCodeComboDto;
import com.capspay.dto.setup.WcCodeDto;
import com.capspay.model.setup.WcCode;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.WcCodeService;

/**
 * 
 * @author svangara
 * 
 */
@Service(value = "wcCodeService")
@Transactional
public class WcCodeServiceImpl extends ConcurrencyControllServiceUtility implements WcCodeService {
	
	private static final Logger logger = LoggerFactory.getLogger(WcCodeServiceImpl.class);

	@Autowired
	WcCodeDao wcCodeDao;

	@Override
	public List<WcCodeDto> getWcCodeList() throws Exception {
		logger.info("WcCodeServiceImpl -> getWcCodeList");
		try {
			List<WcCode> wcCodeList = wcCodeDao.getWcCodeList();
			List<WcCodeDto> result = new ArrayList<WcCodeDto>();
			for (WcCode wcCode : wcCodeList) {
				WcCodeDto wcCodeDto = new WcCodeDto();
				BeanUtils.copyProperties(wcCode, wcCodeDto);
				result.add(wcCodeDto);
			}
			return result;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public WcCodeDto saveOrUpdateWcCode(WcCodeDto wcCodeDto) throws Exception {
		logger.info("WcCodeServiceImpl -> saveOrUpdateWcCode");
		try {
			WcCode wcCode = new WcCode();
			//Concurrency Control
			if (wcCodeDto.getWcCodeId() != null && wcCodeDto.getWcCodeId() > 0) {
				wcCode = getEntityById(WcCode.class, wcCodeDto.getWcCodeId());
				checkConcurrencyControl(wcCode.getUpdateCount(), wcCodeDto.getUpdateCount());
			}
			BeanUtils.copyProperties(wcCodeDto, wcCode);
			//save/Update/Delete WcCode
			if (wcCode.getWcCodeId() == null || wcCode.getWcCodeId() <= 0) {
				wcCode.setWcCodeId(null);
				wcCode.setUpdateCount(0);
			} else {
				wcCode.setUpdateCount(wcCodeDto.getUpdateCount() + 1);
			}
			wcCode.setUpdateDatetime(new Date());
			wcCode = this.wcCodeDao.saveOrUpdateWcCode(wcCode);
			BeanUtils.copyProperties(wcCode, wcCodeDto);
			return wcCodeDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<WcCodeComboDto> getWcCodeComboList(String filterParam) throws Exception {
		logger.info("WcCodeServiceImpl -> getWcCodeComboList");
		try {
			List<WcCode> wcCodeList = wcCodeDao.getWcCodeComboList(filterParam);
			List<WcCodeComboDto> wcCodeComboDtoList = new ArrayList<WcCodeComboDto>();
			for (WcCode wcCode : wcCodeList) {
				WcCodeComboDto wcCodeComboDto = new WcCodeComboDto();
				wcCodeComboDto.setWcCodeId(wcCode.getWcCodeId());
				wcCodeComboDto.setWcCode(wcCode.getWcCode());
				wcCodeComboDto.setDescription(wcCode.getDescription());
				wcCodeComboDtoList.add(wcCodeComboDto);
			}
			return wcCodeComboDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setWcCodeDao(WcCodeDao wcCodeDao) {
		this.wcCodeDao = wcCodeDao;
	}

}
