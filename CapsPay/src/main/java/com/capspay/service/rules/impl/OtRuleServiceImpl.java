package com.capspay.service.rules.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.rules.OtRuleDao;
import com.capspay.dto.combo.OtRuleComboDto;
import com.capspay.model.rules.OtRule;
import com.capspay.service.rules.OtRuleService;

/**
 * This service class performs CRUD operation for the hg_rule(OTRules) table
 * 
 * @author bpatil
 * 
 */

@Service(value = "otRuleService")
@Transactional
public class OtRuleServiceImpl implements OtRuleService {
	private static final Logger logger = LoggerFactory
			.getLogger(OtRuleServiceImpl.class);

	@Autowired
	OtRuleDao otRulesDao;

	/**
	 * To get the OTRules list for OTRules Assignment combo in Rules - OTRules
	 */

	@Override
	public List<OtRuleComboDto> getOtRuleComboList() {
		logger.info("OTRulesServiceImpl -> getOTRulesComboList");
		List<OtRule> otRulesArray = this.otRulesDao.getOTRulesComboList();
		List<OtRuleComboDto> otRulesComboDtoList = new ArrayList<OtRuleComboDto>();
		for (OtRule otRules : otRulesArray) {
			OtRuleComboDto otRulesComboDto = new OtRuleComboDto();
			otRulesComboDto.setId(otRules.getOtRuleId());
			otRulesComboDto.setRuleName(otRules.getRuleName());
			otRulesComboDto.setDescription(otRules.getDescription());
			otRulesComboDtoList.add(otRulesComboDto);
		}
		return otRulesComboDtoList;

	}

	public void setOtRulesDao(OtRuleDao otRulesDao) {
		this.otRulesDao = otRulesDao;
	}

}
