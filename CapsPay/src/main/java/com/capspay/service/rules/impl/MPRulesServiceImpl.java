package com.capspay.service.rules.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.rules.MPRulesDao;
import com.capspay.dto.combo.MPRulesComboDto;
import com.capspay.model.rules.MPRules;
import com.capspay.service.rules.MPRulesService;

/**
 * This service class performs CRUD operation for the hg_meal_penalty(MPRules)
 * table
 * 
 * @author svangara
 * 
 */

@Service(value = "mpRulesService")
@Transactional
public class MPRulesServiceImpl implements MPRulesService {
	private static final Logger logger = LoggerFactory
			.getLogger(MPRulesServiceImpl.class);

	@Autowired
	MPRulesDao mpRulesDao;

	/**
	 * To get the MPRules list for MPRules Assignment combo in Rules - MPRules
	 */

	@Override
	public List<MPRulesComboDto> getMPRulesComboList() {
		logger.info("MPRulesServiceImpl -> getMPRulesComboList");
		List<MPRules> mpRulesArray = this.mpRulesDao.getMPRulesComboList();
		List<MPRulesComboDto> mpRulesComboDtoList = new ArrayList<MPRulesComboDto>();
		for (MPRules mpRules : mpRulesArray) {
			MPRulesComboDto mpRulesComboDto = new MPRulesComboDto();
			mpRulesComboDto.setId(mpRules.getId());
			mpRulesComboDto.setMpName(mpRules.getMpName());
			mpRulesComboDto.setDescription(mpRules.getDescription());
			mpRulesComboDtoList.add(mpRulesComboDto);
		}
		return mpRulesComboDtoList;

	}

	public void setMpRulesDao(MPRulesDao mpRulesDao) {
		this.mpRulesDao = mpRulesDao;
	}

}
