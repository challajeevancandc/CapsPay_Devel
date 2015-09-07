package com.capspay.service.rules.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.rules.OTLongDayRuleDao;
import com.capspay.dto.combo.OTLongDayRuleComboDto;
import com.capspay.model.rules.OTLongDayRule;
import com.capspay.service.rules.OTLongDayRuleService;

/**
 * This service class performs CRUD operation for the
 * hg_rule_long_day(OTLongDayRule) table
 * 
 * @author svangara
 * 
 */

@Service(value = "otLongDayRuleService")
@Transactional
public class OTLongDayRuleServiceImpl implements OTLongDayRuleService {
	private static final Logger logger = LoggerFactory
			.getLogger(OTLongDayRuleServiceImpl.class);

	@Autowired
	OTLongDayRuleDao otLongDayRuleDao;

	/**
	 * To get the OTLongDayRule list for OTLongDayRule combo in Rules -
	 * OTLongDayRule
	 */

	@Override
	public List<OTLongDayRuleComboDto> getOTLongDayRuleComboList() {
		logger.info("OTLongDayRuleServiceImpl -> getOTLongDayRuleComboList");
		List<OTLongDayRule> otLongDayRuleArray = this.otLongDayRuleDao
				.getOTLongDayRuleComboList();
		List<OTLongDayRuleComboDto> otLongDayRuleComboDtoList = new ArrayList<OTLongDayRuleComboDto>();
		for (OTLongDayRule otLongDayRule : otLongDayRuleArray) {
			OTLongDayRuleComboDto otLongDayRuleComboDto = new OTLongDayRuleComboDto();
			otLongDayRuleComboDto.setId(otLongDayRule.getId());
			otLongDayRuleComboDto.setLongDayName(otLongDayRule.getLongDayName());
			otLongDayRuleComboDto.setDescription(otLongDayRule.getDescription());
			otLongDayRuleComboDtoList.add(otLongDayRuleComboDto);
		}
		return otLongDayRuleComboDtoList;

	}

	public void setOtLongDayRuleDao(OTLongDayRuleDao otLongDayRuleDao) {
		this.otLongDayRuleDao = otLongDayRuleDao;
	}

}
