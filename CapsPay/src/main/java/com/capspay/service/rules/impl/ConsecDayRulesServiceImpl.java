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
	private static final Logger logger = LoggerFactory
			.getLogger(ConsecDayPayBandServiceImpl.class);

	@Autowired
	ConsecDayRulesDao consecDayRulesDao;

	/**
	 * To get the ConsecDayRules list for ConsecDay Rule combo in Rules -
	 * ConsecDayRules
	 */

	@Override
	public List<ConsecDayRulesComboDto> getConsecDayRulesComboList() {
		logger.info("ConsecDayRulesServiceImpl -> getConsecDayRulesComboList");
		List<Object[]> consecDayRulesArray = this.consecDayRulesDao
				.getConsecDayRulesComboList();
		List<ConsecDayRulesComboDto> consecDayRulesComboDtoList = new ArrayList<ConsecDayRulesComboDto>();
		for (Object[] consecDayRules : consecDayRulesArray) {
			ConsecDayRulesComboDto consecDayRulesComboDto = new ConsecDayRulesComboDto();
			consecDayRulesComboDto.setId((Long) consecDayRules[0]);
			consecDayRulesComboDto.setRuleName((String) consecDayRules[1]);
			consecDayRulesComboDto.setDescription((String) consecDayRules[2]);
			consecDayRulesComboDto
					.setAny2IdleDaysBreakWk((Integer) consecDayRules[3]);
			consecDayRulesComboDtoList.add(consecDayRulesComboDto);
		}
		return consecDayRulesComboDtoList;

	}

	public void setConsecDayRulesDao(ConsecDayRulesDao consecDayRulesDao) {
		this.consecDayRulesDao = consecDayRulesDao;
	}

}
