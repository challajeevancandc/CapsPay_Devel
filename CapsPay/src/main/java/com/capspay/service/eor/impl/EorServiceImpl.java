package com.capspay.service.eor.impl;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import com.capspay.dao.eor.EorDao;
import com.capspay.dto.eor.EorDto;
import com.capspay.dto.eor.EorStatusDto;
import com.capspay.model.eor.Eor;
import com.capspay.model.eor.EorStatus;
import com.capspay.model.eor.SystemStatus;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.eor.EorService;
import com.capspay.utils.ApplicationConstants;

/**
 * Eor service implementation
 * 
 * @author svangara
 * 
 */

@Service(value = "eorService")
@Transactional
public class EorServiceImpl extends ConcurrencyControllServiceUtility implements EorService {

	private static final Logger logger = LoggerFactory.getLogger(EorServiceImpl.class);
	
	@Autowired
	EorDao eorDao;

	/**
	 * get all Eor values from database and assign it to list of
	 * Eor dtos.
	 */
	@Override
	public List<EorDto> getEorList() throws Exception {
		logger.info("EorServiceImpl -> getEorList");
		try {
			List<EorDto> eorList = eorDao.getEorList();
			return eorList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}


	/**
	 * adding/updating setup Eor values to database.
	 */
	@Override
	public EorDto saveOrUpdateEor(EorDto eorDto) throws Exception {
		logger.info("EorServiceImpl -> saveOrUpdateEor");
		try {
			Eor eor = new Eor();
			if (eorDto.getEorId() != null && eorDto.getEorId() > 0) {
				eor = getEntityById(Eor.class, eorDto.getEorId());
				checkConcurrencyControl(eor.getUpdateCount(), eorDto.getUpdateCount());
			}
			BeanUtils.copyProperties(eorDto, eor);
			if (eor.getEorId() == null || eor.getEorId() <= 0) {
				eor.setEorId(null);
				eor.setUpdateCount(0);
			} else {
				eor.setUpdateCount(eorDto.getUpdateCount() + 1);
			}
			eor = this.eorDao.saveOrUpdateEor(eor);
			SystemStatus systemStatus = eorDao.getSystemStatus();
			if (eorDto.getSystemMessage() != null && !StringUtils.isEmpty(eorDto.getSystemMessage())) {
				systemStatus.setDeleted(0);
				systemStatus.setSystemMessage(eorDto.getSystemMessage());
				this.eorDao.saveSystemStatus(systemStatus);
			} else {
				if (systemStatus.getDeleted() == 0) {
					systemStatus.setDeleted(1);
					systemStatus.setSystemMessage(ApplicationConstants.EMPTY_STRING);
					this.eorDao.saveSystemStatus(systemStatus);
				}
			}
			BeanUtils.copyProperties(eor, eorDto);
			return eorDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public List<Eor> getEorComboList(String filterParam) throws Exception {
		logger.info("EorServiceImpl -> getEorComboList");
		try {
			List<Eor> eorList = eorDao.getEorComboList(filterParam);
			return eorList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public List<EorStatusDto> getEorStatusList(Integer eorId) throws Exception {
		logger.info("EorServiceImpl -> getEorStatusList");
		try {
			List<EorStatus> eorStatusList = eorDao.getEorStatusList(eorId);
			List<EorStatusDto> result = new ArrayList<EorStatusDto>();
			for (EorStatus eorStatus : eorStatusList) {
				EorStatusDto eorStatusDto = new EorStatusDto();
				BeanUtils.copyProperties(eorStatus, eorStatusDto);
				result.add(eorStatusDto);
			}
			return result;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	public void setEorDao(EorDao eorDao) {
		this.eorDao = eorDao;
	}
}
