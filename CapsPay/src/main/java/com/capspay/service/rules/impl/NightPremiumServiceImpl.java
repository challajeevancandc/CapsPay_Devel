package com.capspay.service.rules.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.rules.NightPremiumDao;
import com.capspay.dto.combo.NightPremiumComboDto;
import com.capspay.dto.rules.NightPremiumDto;
import com.capspay.model.rules.NightPremium;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.rules.NightPremiumService;

/**
 * This service class performs CRUD operation for the
 * hg_night_premium(NightPremium) table
 * 
 * @author svangara
 * 
 */

@Service(value = "nightPremiumService")
@Transactional
public class NightPremiumServiceImpl extends ConcurrencyControllServiceUtility implements NightPremiumService {
	
	private static final Logger logger = LoggerFactory.getLogger(NightPremiumServiceImpl.class);

	@Autowired
	NightPremiumDao nightPremiumDao;

	/**
	 * get all NightPremium values from database and assign it to list of
	 * NightPremium dtos.
	 */
	@Override
	public List<NightPremiumDto> getNightPremiumList() throws Exception {
		logger.info("NightPremiumServiceImpl -> getNightPremiumList");
		try {
			return nightPremiumDao.getNightPremiumList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	/**
	 * adding/updating setup NightPremium values to database.
	 */

	@Override
	public NightPremiumDto saveOrUpdateNightPremium(NightPremiumDto nightPremiumDto) throws Exception  {
		logger.info("NightPremiumServiceImpl -> saveOrUpdateNightPremium");
		try {
			NightPremium nightPremium = new NightPremium();
			if (nightPremiumDto.getNightPremiumId() != null && nightPremiumDto.getNightPremiumId() > 0) {
				nightPremium = getEntityById(NightPremium.class, nightPremiumDto.getNightPremiumId());
				checkConcurrencyControl(nightPremium.getUpdateCount(), nightPremiumDto.getUpdateCount());
			}
			BeanUtils.copyProperties(nightPremiumDto, nightPremium);
			if (nightPremiumDto.getNightPremiumId() == null || nightPremiumDto.getNightPremiumId() <= 0) {
				nightPremium.setNightPremiumId(null);
				nightPremium.setUpdateCount(0);
			} else {
				nightPremium.setUpdateCount(nightPremiumDto.getUpdateCount() + 1);
			}
			nightPremium.setUpdateDatetime(new Date());
			nightPremium = this.nightPremiumDao.saveOrUpdateNightPremium(nightPremium);
			BeanUtils.copyProperties(nightPremium, nightPremiumDto);
			return nightPremiumDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	/**
	 * To get the NightPremium list for NightPremium Assignment combo in Rules -
	 * NightPremium
	 */

	@Override
	public List<NightPremiumComboDto> getNightPremiumComboList() throws Exception {
		logger.info("NightPremiumServiceImpl -> getNightPremiumComboList");
		try {
			List<NightPremium> nightPremiumArray = this.nightPremiumDao.getNightPremiumComboList();
			List<NightPremiumComboDto> nightPremiumComboDtoList = new ArrayList<NightPremiumComboDto>();
			for (NightPremium nightPremium : nightPremiumArray) {
				NightPremiumComboDto nightPremiumComboDto = new NightPremiumComboDto();
				nightPremiumComboDto.setNightPremiumId(nightPremium.getNightPremiumId());
				nightPremiumComboDto.setRuleName(nightPremium.getRuleName());
				nightPremiumComboDto.setDescription(nightPremium.getDescription());
				nightPremiumComboDtoList.add(nightPremiumComboDto);
			}
			return nightPremiumComboDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setNightPremiumDao(NightPremiumDao nightPremiumDao) {
		this.nightPremiumDao = nightPremiumDao;
	}

}
