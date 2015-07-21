package com.capspay.service.rules.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.rules.NightPremiumDao;
import com.capspay.dto.combo.NightPremiumComboDto;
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
	private static final Logger logger = LoggerFactory
			.getLogger(NightPremiumServiceImpl.class);

	@Autowired
	NightPremiumDao nightPremiumDao;

	/**
	 * To get the NightPremium list for NightPremium Assignment combo in Rules -
	 * NightPremium
	 */

	@Override
	public List<NightPremiumComboDto> getNightPremiumComboList() {
		logger.info("NightPremiumServiceImpl -> getNightPremiumComboList");
		List<Object[]> nightPremiumArray = this.nightPremiumDao
				.getNightPremiumComboList();
		List<NightPremiumComboDto> nightPremiumComboDtoList = new ArrayList<NightPremiumComboDto>();
		for (Object[] nightPremium : nightPremiumArray) {
			NightPremiumComboDto nightPremiumComboDto = new NightPremiumComboDto();
			nightPremiumComboDto.setId((Long) nightPremium[0]);
			nightPremiumComboDto.setNpName((String) nightPremium[1]);
			nightPremiumComboDto.setDescription((String) nightPremium[2]);
			nightPremiumComboDtoList.add(nightPremiumComboDto);
		}
		return nightPremiumComboDtoList;

	}

	public void setNightPremiumDao(NightPremiumDao nightPremiumDao) {
		this.nightPremiumDao = nightPremiumDao;
	}

}
