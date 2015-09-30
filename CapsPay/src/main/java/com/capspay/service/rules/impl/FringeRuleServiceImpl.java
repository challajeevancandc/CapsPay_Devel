package com.capspay.service.rules.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.rules.FringeRuleDao;
import com.capspay.dto.combo.FringeRuleComboDto;
import com.capspay.dto.rules.FringeRuleDto;
import com.capspay.model.rules.FringeRule;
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
	 * get all FringeRule values from database and assign it to list of
	 * FringeRule dtos.
	 */
	@Override
	public List<FringeRuleDto> getFringeRuleList() {
		List<FringeRule> fringeRuleList = fringeRuleDao.getFringeRuleList();
		logger.info("FringeRuleServiceImpl -> getFringeRuleList");
		List<FringeRuleDto> result = new ArrayList<FringeRuleDto>();
		for (FringeRule fringeRule : fringeRuleList) {
			FringeRuleDto fringeRuleDto = new FringeRuleDto();
			BeanUtils.copyProperties(fringeRule, fringeRuleDto);
			result.add(fringeRuleDto);
		}
		return result;
	}

	/**
	 * adding/updating setup FringeRule values to database.
	 */

	@Override
	public FringeRuleDto saveOrUpdateFringeRule(FringeRuleDto fringeRuleDto) {
		FringeRule fringeRule = new FringeRule();
		BeanUtils.copyProperties(fringeRuleDto, fringeRule);
		if (fringeRule.getFringeRuleId() <= 0) {
			fringeRule.setFringeRuleId(null);
		}
		if (fringeRule.getUpdateCount() == null) {
			fringeRule.setUpdateCount(0);
		} 
		else {
			fringeRule.setUpdateCount(fringeRule.getUpdateCount() + 1);
		}
	
		fringeRule = this.fringeRuleDao.saveOrUpdateFringeRule(fringeRule);
		logger.info("FringeRuleServiceImpl -> saveOrUpdateFringeRule");
		BeanUtils.copyProperties(fringeRule, fringeRuleDto);
		return fringeRuleDto;
		
	}

	/**
	 * To get the FringeRule list for FringeRule lines combo in Rules -
	 * FringeRule
	 */

	@Override
	public List<FringeRuleComboDto> getFringeRuleComboList() {
		logger.info("FringeRuleServiceImpl -> getFringeRuleComboList");
		List<FringeRule> fringeRuleArray = this.fringeRuleDao
				.getFringeRuleComboList();
		List<FringeRuleComboDto> fringeRuleComboDtoList = new ArrayList<FringeRuleComboDto>();
		for (FringeRule fringeRule : fringeRuleArray) {
			FringeRuleComboDto fringeRuleComboDto = new FringeRuleComboDto();
			fringeRuleComboDto.setFringeRuleId(fringeRule.getFringeRuleId());
			fringeRuleComboDto.setFringeCode(fringeRule.getFringeCode());
			fringeRuleComboDto.setFringeDescription(fringeRule.getFringeDescription());
			fringeRuleComboDtoList.add(fringeRuleComboDto);
		}
		return fringeRuleComboDtoList;

	}

	public void setFringeRuleDao(FringeRuleDao fringeRuleDao) {
		this.fringeRuleDao = fringeRuleDao;
	}

}
