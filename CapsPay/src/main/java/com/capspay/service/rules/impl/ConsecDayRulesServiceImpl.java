package com.capspay.service.rules.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.rules.ConsecDayRulesDao;
import com.capspay.dto.combo.ConsecDayRulesComboDto;
import com.capspay.model.rules.ConsecDayRules;
import com.capspay.service.rules.ConsecDayRulesService;

/**
 * This service class performs CRUD operation for the
 * hg_consec_day_rule(ConsecDayRules) table
 * 
 * @author svangara
 * 
 */

@Service(value = "consecDayRulesService")
@Transactional
public class ConsecDayRulesServiceImpl implements ConsecDayRulesService {
	
	private static final Logger logger = LoggerFactory.getLogger(ConsecDayPayBandServiceImpl.class);

	@Autowired
	ConsecDayRulesDao consecDayRulesDao;

	/**
	 * To get the ConsecDayRules list for ConsecDay Rule combo in Rules -
	 * ConsecDayRules
	 */

	@Override
	public List<ConsecDayRulesComboDto> getConsecDayRulesComboList() {
		logger.info("ConsecDayRulesServiceImpl -> getConsecDayRulesComboList");
		List<ConsecDayRules> consecDayRulesArray = this.consecDayRulesDao.getConsecDayRulesComboList();
		List<ConsecDayRulesComboDto> consecDayRulesComboDtoList = new ArrayList<ConsecDayRulesComboDto>();
		for (ConsecDayRules consecDayRules : consecDayRulesArray) {
			ConsecDayRulesComboDto consecDayRulesComboDto = new ConsecDayRulesComboDto();
			consecDayRulesComboDto.setConsecutiveDayRuleId(consecDayRules.getConsecutiveDayRuleId());
			consecDayRulesComboDto.setConsecutiveDayRuleName(consecDayRules.getConsecutiveDayRuleName());
			consecDayRulesComboDto.setDescription(consecDayRules.getDescription());
			consecDayRulesComboDto.setAny2IdleDaysBreakWk(consecDayRules.getAny2IdleDaysBreakWk());
			consecDayRulesComboDtoList.add(consecDayRulesComboDto);
		}
		return consecDayRulesComboDtoList;

	}

	public void setConsecDayRulesDao(ConsecDayRulesDao consecDayRulesDao) {
		this.consecDayRulesDao = consecDayRulesDao;
	}

}
