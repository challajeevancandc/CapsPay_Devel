package com.capspay.service.rules.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.rules.RestViolationRulesDao;
import com.capspay.dto.combo.RestViolationRulesComboDto;
import com.capspay.model.rules.RestViolationRules;
import com.capspay.service.rules.RestViolationRulesService;

/**
 * This service class performs CRUD operation for the
 * hg_rest_violation_rule(RestViolationRules) table
 * 
 * @author svangara
 * 
 */

@Service(value = "restViolationRulesService")
@Transactional
public class RestViolationRulesServiceImpl implements RestViolationRulesService {
	
	private static final Logger logger = LoggerFactory.getLogger(RestViolationRulesServiceImpl.class);

	@Autowired
	RestViolationRulesDao restViolationRulesDao;

	/**
	 * To get the RestViolationRules list for RestViolationRules Assignment
	 * combo in Rules - RestViolationRules
	 */

	@Override
	public List<RestViolationRulesComboDto> getRestViolationRulesComboList() {
		logger.info("RestViolationRulesServiceImpl -> getRestViolationRulesComboList");
		List<RestViolationRules> restViolationRulesArray = this.restViolationRulesDao.getRestViolationRulesComboList();
		List<RestViolationRulesComboDto> restViolationRulesComboDtoList = new ArrayList<RestViolationRulesComboDto>();
		for (RestViolationRules restViolationRules : restViolationRulesArray) {
			RestViolationRulesComboDto restViolationRulesComboDto = new RestViolationRulesComboDto();
			restViolationRulesComboDto.setRestViolationRuleId(restViolationRules.getRestViolationRuleId());
			restViolationRulesComboDto.setRuleName(restViolationRules.getRuleName());
			restViolationRulesComboDto.setDescription(restViolationRules.getDescription());
			restViolationRulesComboDtoList.add(restViolationRulesComboDto);
		}
		return restViolationRulesComboDtoList;
	}

	public void setRestViolationRulesDao(
			RestViolationRulesDao restViolationRulesDao) {
		this.restViolationRulesDao = restViolationRulesDao;
	}

}
