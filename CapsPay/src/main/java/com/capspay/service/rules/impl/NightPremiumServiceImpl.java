package com.capspay.service.rules.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.rules.NightPremiumDao;
import com.capspay.dto.combo.NightPremiumComboDto;
import com.capspay.dto.rules.NightPremiumDto;
import com.capspay.model.rules.NightPremium;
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
public class NightPremiumServiceImpl implements NightPremiumService {
	private static final Logger logger = LoggerFactory.getLogger(NightPremiumServiceImpl.class);

	@Autowired
	NightPremiumDao nightPremiumDao;

	/**
	 * get all NightPremium values from database and assign it to list of
	 * NightPremium dtos.
	 */
	@Override
	public List<NightPremiumDto> getNightPremiumList() {
		List<NightPremium> nightPremiumList = nightPremiumDao.getNightPremiumList();
		logger.info("NightPremiumServiceImpl -> getNightPremiumList");
		List<NightPremiumDto> result = new ArrayList<NightPremiumDto>();
		for (NightPremium nightPremium : nightPremiumList) {
			NightPremiumDto nightPremiumDto = new NightPremiumDto();
			BeanUtils.copyProperties(nightPremium, nightPremiumDto);
			result.add(nightPremiumDto);
		}
		return result;
	}

	/**
	 * adding/updating setup NightPremium values to database.
	 */

	@Override
	public NightPremiumDto saveOrUpdateNightPremium(NightPremiumDto nightPremiumDto) {
//		nightPremiumDto.setUpdateUser(8264L);
		NightPremium nightPremium = new NightPremium();
		BeanUtils.copyProperties(nightPremiumDto, nightPremium);
		if (nightPremium.getNightPremiumId() <= 0) {
			nightPremium.setNightPremiumId(null);
		}
		nightPremium = this.nightPremiumDao.saveOrUpdateNightPremium(nightPremium);
		logger.info("NightPremiumServiceImpl -> saveOrUpdateNightPremium");
		BeanUtils.copyProperties(nightPremium, nightPremiumDto);
		return nightPremiumDto;
	}
	
	/**
	 * To get the NightPremium list for NightPremium Assignment combo in Rules -
	 * NightPremium
	 */

	@Override
	public List<NightPremiumComboDto> getNightPremiumComboList() {
		logger.info("NightPremiumServiceImpl -> getNightPremiumComboList");
		List<NightPremium> nightPremiumArray = this.nightPremiumDao.getNightPremiumComboList();
		List<NightPremiumComboDto> nightPremiumComboDtoList = new ArrayList<NightPremiumComboDto>();
		for (NightPremium nightPremium : nightPremiumArray) {
			NightPremiumComboDto nightPremiumComboDto = new NightPremiumComboDto();
			nightPremiumComboDto.setNightPremiumId(nightPremium.getNightPremiumId());
			nightPremiumComboDto.setNightPremiumName(nightPremium.getNightPremiumName());
			nightPremiumComboDto.setDescription(nightPremium.getDescription());
			nightPremiumComboDtoList.add(nightPremiumComboDto);
		}
		return nightPremiumComboDtoList;

	}

	public void setNightPremiumDao(NightPremiumDao nightPremiumDao) {
		this.nightPremiumDao = nightPremiumDao;
	}

}
