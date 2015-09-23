package com.capspay.service.rules.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.rules.MPRulesDao;
import com.capspay.dto.combo.MPRulesComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.MPRulesDto;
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
	private static final Logger logger = LoggerFactory.getLogger(MPRulesServiceImpl.class);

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
			mpRulesComboDto.setMpRuleId(mpRules.getMpRuleId());
			mpRulesComboDto.setMpName(mpRules.getMpName());
			mpRulesComboDto.setDescription(mpRules.getDescription());
			mpRulesComboDtoList.add(mpRulesComboDto);
		}
		return mpRulesComboDtoList;
	}
	
	/**
	 * To get the MPRules list for Meal Penalty rules
	 */
	@Override
	public List<MPRulesDto> getMPRulesList() {
		logger.info("MPRulesServiceImpl -> getMPRulesList");
		List<MPRules> mpRulesList = this.mpRulesDao.getMPRulesList();
		List<MPRulesDto> mpRulesDtoList = new ArrayList<MPRulesDto>();
		for (MPRules mpRules : mpRulesList) {
			MPRulesDto mpRulesDto = new MPRulesDto();
			BeanUtils.copyProperties(mpRules, mpRulesDto);
			/*List<OtRuleHeader> otRuleHeaderList = otRule.getOtRuleHeaderList();
			List<OtRuleHeaderDto> otRuleHeaderDtoList = new ArrayList<OtRuleHeaderDto>();
			for (OtRuleHeader otRuleHeader : otRuleHeaderList) {
				OtRuleHeaderDto otRuleHeaderDto = new OtRuleHeaderDto();
				BeanUtils.copyProperties(otRuleHeader, otRuleHeaderDto);
				otRuleHeaderDtoList.add(otRuleHeaderDto);
			}
			otRuleDto.setOtRuleHeaderDtoList(otRuleHeaderDtoList);*/
			mpRulesDtoList.add(mpRulesDto);
		}
		return mpRulesDtoList;
	}
	
	@Override
	public List<RulesEffectiveDateComboDto> getMPRulesEffectiveDateList(Long mpRuleId) {
		List<RulesEffectiveDateComboDto> otRuleEffectiveDates = new ArrayList<RulesEffectiveDateComboDto>();
		List<Object> effectiveDateList = mpRulesDao.getMPRulesEffectiveDateList(mpRuleId);
		int count = 0;
		for (Object object : effectiveDateList) {
			RulesEffectiveDateComboDto effectiveDate = new RulesEffectiveDateComboDto();
			effectiveDate.setEffectiveDate(object.toString());
			effectiveDate.setId(count++);
			otRuleEffectiveDates.add(effectiveDate);
		}
		return otRuleEffectiveDates;
	}

	public void setMpRulesDao(MPRulesDao mpRulesDao) {
		this.mpRulesDao = mpRulesDao;
	}

}
