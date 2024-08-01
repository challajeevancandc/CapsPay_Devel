package com.capspay.service.rules.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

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
	public List<SickTimeAccrualRulesDto> getSickTimeAccrualRulesList() throws Exception {
		logger.info("SickTimeAccrualRulesServiceImpl -> getSickTimeAccrualRulesList");
		try {
			List<SickTimeAccrualRules> sickTimeAccrualRulesList = sickTimeAccrualRulesDao.getSickTimeAccrualRulesList();
			List<SickTimeAccrualRulesDto> result = new ArrayList<SickTimeAccrualRulesDto>();
			for (SickTimeAccrualRules sickTimeAccrualRules : sickTimeAccrualRulesList) {
				SickTimeAccrualRulesDto sickTimeAccrualRulesDto = new SickTimeAccrualRulesDto();
				BeanUtils.copyProperties(sickTimeAccrualRules, sickTimeAccrualRulesDto);
				result.add(sickTimeAccrualRulesDto);
			}
			return result;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	/**
	 * adding/updating setup SickTimeAccrualRules values to database.
	 */

	@Override
	public SickTimeAccrualRulesDto saveOrUpdateSickTimeAccrualRules(SickTimeAccrualRulesDto sickTimeAccrualRulesDto) throws Exception {
		logger.info("SickTimeAccrualRulesServiceImpl -> saveOrUpdateSickTimeAccrualRules");
		try {
			SickTimeAccrualRules sickTimeAccrualRules = new SickTimeAccrualRules();
			BeanUtils.copyProperties(sickTimeAccrualRulesDto, sickTimeAccrualRules);
			if (sickTimeAccrualRules.getSickTimeAccrualRuleId() == null || sickTimeAccrualRules.getSickTimeAccrualRuleId() < 1) {
				sickTimeAccrualRules.setSickTimeAccrualRuleId(null);
				sickTimeAccrualRules.setUpdateCount(0);
			} else {
				if(sickTimeAccrualRulesDto.getDeleted() == 1 ){
					Integer isRuleInUse = sickTimeAccrualRulesDao.isRuleInUse(sickTimeAccrualRulesDto.getSickTimeAccrualRuleId());
					if (isRuleInUse != null && isRuleInUse == 1) {
						logger.error("Rule is in use, cannot be deleted ruleId : "+sickTimeAccrualRulesDto.getSickTimeAccrualRuleId());
						throw new Exception("Rule is in use, cannot be deleted");
					}
				}else{
					Integer isRuleNameChanged = sickTimeAccrualRulesDao.isRuleNameChanged(sickTimeAccrualRules.getSickTimeAccrualRuleId(), sickTimeAccrualRules.getRuleName());
					if (isRuleNameChanged != null && isRuleNameChanged == 1) {
						logger.error("Rule Name cannot be changed ruleId : "+sickTimeAccrualRulesDto.getSickTimeAccrualRuleId());
						throw new Exception("Rule Name cannot be changed");
					}
				}
				sickTimeAccrualRules.setUpdateCount(sickTimeAccrualRulesDto.getUpdateCount() + 1);
			}
			sickTimeAccrualRules.setUpdateDatetime(new Date());
			sickTimeAccrualRules = this.sickTimeAccrualRulesDao.saveOrUpdateSickTimeAccrualRules(sickTimeAccrualRules);
			BeanUtils.copyProperties(sickTimeAccrualRules, sickTimeAccrualRulesDto);
			return sickTimeAccrualRulesDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<SickTimeAccrualRulesDto> getSickTimeAccrualRulesComboList() throws Exception {
		logger.info("SickTimeAccrualRulesServiceImpl -> getSickTimeAccrualRulesComboList");
		try {
			return sickTimeAccrualRulesDao.getSickTimeAccrualRulesComboList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setSickTimeAccrualRulesDao(SickTimeAccrualRulesDao sickTimeAccrualRulesDao) {
		this.sickTimeAccrualRulesDao = sickTimeAccrualRulesDao;
	}

}
