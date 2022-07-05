package com.capspay.service.eor.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.eor.EorSUIDao;
import com.capspay.dto.combo.YearDto;
import com.capspay.dto.eor.EorSUIDto;
import com.capspay.model.eor.EorSUI;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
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
public class EorSUIServiceImpl extends ConcurrencyControllServiceUtility implements EorSUIService {

	private static final Logger logger = LoggerFactory.getLogger(EorSUIServiceImpl.class);

	@Autowired
	EorSUIDao eorSUIDao;

	@Override
	public List<EorSUIDto> getEorSUIList(Integer eorId, Integer year) throws Exception {
		logger.info("EorSUIServiceImpl -> getEorSUIList");
		try {
			//Reading EOR SUI List 
			List<EorSUI> eorSUIList = eorSUIDao.getEorSUIList(eorId, year);
			List<EorSUIDto> result = new ArrayList<EorSUIDto>();
			for (EorSUI eorSUI : eorSUIList) {
				EorSUIDto eorSUIDto = new EorSUIDto();
				BeanUtils.copyProperties(eorSUI, eorSUIDto);
				result.add(eorSUIDto);
			}
			return result;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public EorSUIDto saveOrUpdateEorSUI(EorSUIDto eorSUIDto) throws Exception {
		logger.info("EorSUIServiceImpl -> saveOrUpdateEorSUI");
		try {
			EorSUI eorSUI = new EorSUI();
			
			//Concurrency Control
			if (eorSUIDto.getEorSuiId() != null && eorSUIDto.getEorSuiId() > 0) {
				eorSUI = getEntityById(EorSUI.class, eorSUIDto.getEorSuiId());
				checkConcurrencyControl(eorSUI.getUpdateCount(), eorSUIDto.getUpdateCount());
			}
			BeanUtils.copyProperties(eorSUIDto, eorSUI);
			
			//Save/Update/Delete
			if (eorSUI.getEorSuiId() == null || eorSUI.getEorSuiId() <= 0) {
				eorSUI.setEorSuiId(null);
				eorSUI.setUpdateCount(0);
			} else {
				eorSUI.setUpdateCount(eorSUIDto.getUpdateCount() + 1);
			}
			eorSUI.setUpdateDatetime(new Date());
			eorSUI = this.eorSUIDao.saveOrUpdateEorSUI(eorSUI);
			BeanUtils.copyProperties(eorSUI, eorSUIDto);
			return eorSUIDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<YearDto> getYearComboList(final Integer eorId, final String filterParam) throws Exception {
		logger.info("EorSUIServiceImpl -> getYearComboList");
		try {
			//Reading EOR SUI List for Combo
			return eorSUIDao.getYearComboList(eorId, filterParam);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public void saveOrUpdateEorSuiList(List<EorSUIDto> eorSUIList) throws Exception {
		logger.info("EorSUIServiceImpl -> saveOrUpdateEorSuiList");
		
		for (EorSUIDto eorSuiDto : eorSUIList) {
			
			EorSUI eorSUI = new EorSUI();
			// check if there any record with the same Effective date, State and Year
			Integer eorSuiId = eorSUIDao.getExistingEorSuiId(eorSuiDto.getEorId(), eorSuiDto.getYear(), eorSuiDto.getState(), eorSuiDto.getEffectiveDate());
			
			if (eorSuiId != null) {
				eorSuiDto.setEorSuiId(eorSuiId);
			}
			
			BeanUtils.copyProperties(eorSuiDto, eorSUI);
			
			//Save/Update
			if (eorSUI.getEorSuiId() == null || eorSUI.getEorSuiId() <= 0) {
				eorSUI.setEorSuiId(null);
				eorSUI.setUpdateCount(0);
				eorSUI.setCreateDatetime(new Date());
			} else {
				eorSUI.setUpdateCount(eorSuiDto.getUpdateCount() + 1);
			}
			eorSUI.setImportDatetime(new Date());
			eorSUI.setUpdateDatetime(new Date());
			eorSUIDao.saveOrUpdateEorSUI(eorSUI);
		}
		
	}
	
	public void setEorSUIDao(EorSUIDao eorSUIDao) {
		this.eorSUIDao = eorSUIDao;
	}

}
