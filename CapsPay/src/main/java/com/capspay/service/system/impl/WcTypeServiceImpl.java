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

import com.capspay.dao.system.WcTypeDao;
import com.capspay.dto.combo.WcTypeComboDto;
import com.capspay.dto.system.WcTypeDto;
import com.capspay.model.system.WcType;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.system.WcTypeService;

/**
 * This service class performs CRUD operation for the ax_work_comp_def
 * 
 * @author svangara
 * 
 */
@Service(value = "wcTypeService")
@Transactional
public class WcTypeServiceImpl extends ConcurrencyControllServiceUtility implements WcTypeService {
	private static final Logger logger = LoggerFactory.getLogger(WcTypeServiceImpl.class);

	@Autowired
	WcTypeDao wcTypeDao;

	@Override
	@Transactional(readOnly = true)
	public List<WcTypeDto> getAllWcTypeList(String contractType) throws Exception {
		logger.info("WcTypeServiceImpl -> getAllWcTypeList");
		try {
			List<WcTypeDto> wcTypesList = wcTypeDao.getAllWcTypeList(contractType);
			return wcTypesList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public WcTypeDto saveOrUpdateWcType(WcTypeDto wcTypeDto) throws Exception {
		logger.info("WcTypeServiceImpl -> saveOrUpdateWcType");

		try {
			WcType wcType = new WcType();
			if (wcTypeDto.getWorkersCompensationId() != null && wcTypeDto.getWorkersCompensationId() > 0) {
				wcType = getEntityById(WcType.class, wcTypeDto.getWorkersCompensationId());
				checkConcurrencyControl(wcType.getUpdateCount(), wcTypeDto.getUpdateCount());
			}
			BeanUtils.copyProperties(wcTypeDto, wcType);
			if (wcType.getWorkersCompensationId() == null || wcType.getWorkersCompensationId() <= 0) {
				wcType.setWorkersCompensationId(null);
				wcType.setUpdateCount(0);
			} else {
				wcType.setUpdateCount(wcTypeDto.getUpdateCount() + 1);
			}
			if (wcType.getContractTypeId() == null || wcType.getContractTypeId() == 0) {
				wcType.setContractTypeId(null);
			}
			wcType.setUpdateDatetime(new Date());
			wcType = this.wcTypeDao.saveOrUpdateWcType(wcType);
			BeanUtils.copyProperties(wcType, wcTypeDto);
			return wcTypeDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional(readOnly = true)
	public List<WcTypeComboDto> getWcTypeComboListByContractType(String contractType) throws Exception {
		logger.info("WcTypeServiceImpl -> getWcTypeComboListByContractType");
		List<WcTypeComboDto> wcTypeComboDtoList = new ArrayList<WcTypeComboDto>();
		try {
			wcTypeComboDtoList = wcTypeDao.getWcTypeComboListByContractType(contractType);
			return wcTypeComboDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}

	}

	public void setWcTypeDao(WcTypeDao wcTypeDao) {
		this.wcTypeDao = wcTypeDao;
	}

}
