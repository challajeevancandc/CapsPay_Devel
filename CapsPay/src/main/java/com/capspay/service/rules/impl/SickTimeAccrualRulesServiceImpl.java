package com.capspay.service.rules.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.rules.SickTimeAccrualRulesDao;
import com.capspay.dto.rules.SickTimeAccrualRulesDto;
import com.capspay.model.rules.SickTimeAccrualRules;
import com.capspay.service.rules.SickTimeAccrualRulesService;

/**
 * This service class performs CRUD operation for the
 * hg_night_premium(SickTimeAccrualRules) table
 * 
 * @author svangara
 * 
 */

@Service(value = "sickTimeAccrualRulesService")
@Transactional
public class SickTimeAccrualRulesServiceImpl implements SickTimeAccrualRulesService {
	private static final Logger logger = LoggerFactory.getLogger(SickTimeAccrualRulesServiceImpl.class);

	@Autowired
	SickTimeAccrualRulesDao sickTimeAccrualRulesDao;

	/**
	 * get all SickTimeAccrualRules values from database and assign it to list of
	 * SickTimeAccrualRules dtos.
	 */
	@Override
	public List<SickTimeAccrualRulesDto> getSickTimeAccrualRulesList() {
		List<SickTimeAccrualRules> sickTimeAccrualRulesList = sickTimeAccrualRulesDao.getSickTimeAccrualRulesList();
		logger.info("SickTimeAccrualRulesServiceImpl -> getSickTimeAccrualRulesList");
		List<SickTimeAccrualRulesDto> result = new ArrayList<SickTimeAccrualRulesDto>();
		for (SickTimeAccrualRules sickTimeAccrualRules : sickTimeAccrualRulesList) {
			SickTimeAccrualRulesDto sickTimeAccrualRulesDto = new SickTimeAccrualRulesDto();
			BeanUtils.copyProperties(sickTimeAccrualRules, sickTimeAccrualRulesDto);
			result.add(sickTimeAccrualRulesDto);
		}
		return result;
	}

	/**
	 * adding/updating setup SickTimeAccrualRules values to database.
	 */

	@Override
	public SickTimeAccrualRulesDto saveOrUpdateSickTimeAccrualRules(SickTimeAccrualRulesDto sickTimeAccrualRulesDto) {
//		nightPremiumDto.setUpdateUser(8264L);
		SickTimeAccrualRules sickTimeAccrualRules = new SickTimeAccrualRules();
		BeanUtils.copyProperties(sickTimeAccrualRulesDto, sickTimeAccrualRules);
		if (sickTimeAccrualRules.getSickTimeAccrualRuleId() == null || sickTimeAccrualRules.getSickTimeAccrualRuleId() < 1) {
			sickTimeAccrualRules.setSickTimeAccrualRuleId(null);
		}
		sickTimeAccrualRules = this.sickTimeAccrualRulesDao.saveOrUpdateSickTimeAccrualRules(sickTimeAccrualRules);
		logger.info("SickTimeAccrualRulesServiceImpl -> saveOrUpdateSickTimeAccrualRules");
		BeanUtils.copyProperties(sickTimeAccrualRules, sickTimeAccrualRulesDto);
		return sickTimeAccrualRulesDto;
	}

	public void setSickTimeAccrualRulesDao(SickTimeAccrualRulesDao sickTimeAccrualRulesDao) {
		this.sickTimeAccrualRulesDao = sickTimeAccrualRulesDao;
	}

}
