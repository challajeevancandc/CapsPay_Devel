package com.capspay.service.rules.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.BeansException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.rules.FringeRuleDao;
import com.capspay.dto.combo.FringeRuleComboDto;
import com.capspay.dto.rules.FringeRuleDto;
import com.capspay.model.rules.FringeRule;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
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
public class FringeRuleServiceImpl extends ConcurrencyControllServiceUtility implements FringeRuleService {
	
	private static final Logger logger = LoggerFactory.getLogger(FringeRuleServiceImpl.class);

	@Autowired
	FringeRuleDao fringeRuleDao;

	/**
	 * get all FringeRule values from database and assign it to list of
	 * FringeRule dtos.
	 */
	@Override
	public List<FringeRuleDto> getFringeRuleList() throws Exception {
		logger.info("FringeRuleServiceImpl -> getFringeRuleList");
		try {
			List<FringeRule> fringeRuleList = fringeRuleDao.getFringeRuleList();
			List<FringeRuleDto> result = new ArrayList<FringeRuleDto>();
			for (FringeRule fringeRule : fringeRuleList) {
				FringeRuleDto fringeRuleDto = new FringeRuleDto();
				BeanUtils.copyProperties(fringeRule, fringeRuleDto);
				result.add(fringeRuleDto);
			}
			return result;
		} catch (BeansException e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e; 
		}
	}

	/**
	 * adding/updating setup FringeRule values to database.
	 */

	@Override
	public FringeRuleDto saveOrUpdateFringeRule(FringeRuleDto fringeRuleDto) throws Exception {
		logger.info("FringeRuleServiceImpl -> saveOrUpdateFringeRule");
		try {
			FringeRule fringeRule = new FringeRule();
			if (fringeRuleDto.getFringeRuleId() != null && fringeRuleDto.getFringeRuleId() > 0) {
				fringeRule = getEntityById(FringeRule.class, fringeRuleDto.getFringeRuleId());
				checkConcurrencyControl(fringeRule.getUpdateCount(), fringeRuleDto.getUpdateCount());
			}
			BeanUtils.copyProperties(fringeRuleDto, fringeRule);
			if (fringeRule.getFringeRuleId() == null || fringeRule.getFringeRuleId() <= 0) {
				fringeRule.setFringeRuleId(null);
				fringeRule.setUpdateCount(0);
			} else {
				fringeRule.setUpdateCount(fringeRuleDto.getUpdateCount() + 1);
			}
			fringeRule.setUpdateDatetime(new Date());
			fringeRule = this.fringeRuleDao.saveOrUpdateFringeRule(fringeRule);
			BeanUtils.copyProperties(fringeRule, fringeRuleDto);
			return fringeRuleDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	/**
	 * To get the FringeRule list for FringeRule lines combo in Rules -
	 * FringeRule
	 */

	@Override
	public List<FringeRuleComboDto> getFringeRuleComboList() throws Exception {
		logger.info("FringeRuleServiceImpl -> getFringeRuleComboList");
		try {
			List<FringeRule> fringeRuleArray = this.fringeRuleDao.getFringeRuleComboList();
			List<FringeRuleComboDto> fringeRuleComboDtoList = new ArrayList<FringeRuleComboDto>();
			for (FringeRule fringeRule : fringeRuleArray) {
				FringeRuleComboDto fringeRuleComboDto = new FringeRuleComboDto();
				fringeRuleComboDto.setFringeRuleId(fringeRule.getFringeRuleId());
				fringeRuleComboDto.setFringeCode(fringeRule.getFringeCode());
				fringeRuleComboDto.setFringeDescription(fringeRule.getFringeDescription());
				fringeRuleComboDtoList.add(fringeRuleComboDto);
			}
			return fringeRuleComboDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setFringeRuleDao(FringeRuleDao fringeRuleDao) {
		this.fringeRuleDao = fringeRuleDao;
	}

}
