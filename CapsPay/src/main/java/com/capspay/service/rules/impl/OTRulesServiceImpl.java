package com.capspay.service.rules.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.rules.OTRulesDao;
import com.capspay.dto.combo.OTRulesComboDto;
import com.capspay.model.rules.OTRules;
import com.capspay.service.rules.OTRulesService;

/**
 * This service class performs CRUD operation for the hg_rule(OTRules) table
 * 
 * @author svangara
 * 
 */

@Service(value = "otRulesService")
@Transactional
public class OTRulesServiceImpl implements OTRulesService {
	private static final Logger logger = LoggerFactory
			.getLogger(OTRulesServiceImpl.class);

	@Autowired
	OTRulesDao otRulesDao;

	/**
	 * To get the OTRules list for OTRules Assignment combo in Rules - OTRules
	 */

	@Override
	public List<OTRulesComboDto> getOTRulesComboList() {
		logger.info("OTRulesServiceImpl -> getOTRulesComboList");
		List<OTRules> otRulesArray = this.otRulesDao.getOTRulesComboList();
		List<OTRulesComboDto> otRulesComboDtoList = new ArrayList<OTRulesComboDto>();
		for (OTRules otRules : otRulesArray) {
			OTRulesComboDto otRulesComboDto = new OTRulesComboDto();
			otRulesComboDto.setId(otRules.getId());
			otRulesComboDto.setRuleName(otRules.getRuleName());
			otRulesComboDto.setDescription(otRules.getDescription());
			otRulesComboDtoList.add(otRulesComboDto);
		}
		return otRulesComboDtoList;

	}

	public void setOtRulesDao(OTRulesDao otRulesDao) {
		this.otRulesDao = otRulesDao;
	}

}
