package com.capspay.service.rules.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.rules.FringeRuleDao;
import com.capspay.dto.combo.FringeRuleComboDto;
import com.capspay.service.rules.FringeRuleService;

/**
 * This service class performs CRUD operation for the fr_fringe_rule(FringeRule)
 * table
 * 
 * @author svangara
 * 
 */

@Service(value = "fringeRuleService")
@Transactional
public class FringeRuleServiceImpl implements FringeRuleService {
	private static final Logger logger = LoggerFactory
			.getLogger(FringeRuleServiceImpl.class);

	@Autowired
	FringeRuleDao fringeRuleDao;

	/**
	 * To get the FringeRule list for FringeRule lines combo in Rules -
	 * FringeRule
	 */

	@Override
	public List<FringeRuleComboDto> getFringeRuleComboList() {
		logger.info("FringeRuleServiceImpl -> getFringeRuleComboList");
		List<Object[]> fringeRuleArray = this.fringeRuleDao
				.getFringeRuleComboList();
		List<FringeRuleComboDto> fringeRuleComboDtoList = new ArrayList<FringeRuleComboDto>();
		for (Object[] fringeRule : fringeRuleArray) {
			FringeRuleComboDto fringeRuleComboDto = new FringeRuleComboDto();
			fringeRuleComboDto.setId((Long) fringeRule[0]);
			fringeRuleComboDto.setFringeCode((String) fringeRule[1]);
			fringeRuleComboDto.setFringeDescription((String) fringeRule[2]);
			fringeRuleComboDtoList.add(fringeRuleComboDto);
		}
		return fringeRuleComboDtoList;

	}

	public void setFringeRuleDao(FringeRuleDao fringeRuleDao) {
		this.fringeRuleDao = fringeRuleDao;
	}

}
