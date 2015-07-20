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
		List<Object[]> otLongDayRuleArray = this.otLongDayRuleDao
				.getOTLongDayRuleComboList();
		List<OTLongDayRuleComboDto> otLongDayRuleComboDtoList = new ArrayList<OTLongDayRuleComboDto>();
		for (Object[] otLongDayRule : otLongDayRuleArray) {
			OTLongDayRuleComboDto otLongDayRuleComboDto = new OTLongDayRuleComboDto();
			otLongDayRuleComboDto.setId((Long) otLongDayRule[0]);
			otLongDayRuleComboDto.setLongDayName((String) otLongDayRule[1]);
			otLongDayRuleComboDto.setDescription((String) otLongDayRule[2]);
			otLongDayRuleComboDtoList.add(otLongDayRuleComboDto);
		}
		return otLongDayRuleComboDtoList;

	}

	public void setOtLongDayRuleDao(OTLongDayRuleDao otLongDayRuleDao) {
		this.otLongDayRuleDao = otLongDayRuleDao;
	}

}
