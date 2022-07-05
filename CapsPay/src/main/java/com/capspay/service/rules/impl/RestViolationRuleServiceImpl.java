package com.capspay.service.rules.impl;

import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import com.capspay.dao.rules.RestViolationRuleDao;
import com.capspay.dto.combo.RestViolationRuleComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.RestViolationRuleDetailDto;
import com.capspay.dto.rules.RestViolationRuleDto;
import com.capspay.model.rules.RestViolationRule;
import com.capspay.model.rules.RestViolationRuleDetail;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.rules.RestViolationRuleService;

/**
 * This service class performs CRUD operation for the
 * hg_rest_violation_rule(RestViolationRules) table
 * 
 * @author svangara
 * 
 */

@Service(value = "restViolationRulesService")
@Transactional
public class RestViolationRuleServiceImpl extends ConcurrencyControllServiceUtility implements RestViolationRuleService {
	
	private static final Logger logger = LoggerFactory.getLogger(RestViolationRuleServiceImpl.class);

	@Autowired
	RestViolationRuleDao restViolationRuleDao;

	/**
	 * To get the RestViolationRules list for RestViolationRules Assignment
	 * combo in Rules - RestViolationRules
	 */

	@Override
	public List<RestViolationRuleComboDto> getRestViolationRuleComboList() throws Exception {
		logger.info("RestViolationRulesServiceImpl -> getRestViolationRulesComboList");
		try {
			List<RestViolationRuleDto> restViolationRulesArray = this.restViolationRuleDao.getRestViolationRuleList();
			List<RestViolationRuleComboDto> restViolationRulesComboDtoList = new ArrayList<RestViolationRuleComboDto>();
			for (RestViolationRuleDto restViolationRules : restViolationRulesArray) {
				RestViolationRuleComboDto restViolationRulesComboDto = new RestViolationRuleComboDto();
				restViolationRulesComboDto.setRestViolationRuleId(restViolationRules.getRestViolationRuleId());
				restViolationRulesComboDto.setRuleName(restViolationRules.getRuleName());
				restViolationRulesComboDto.setDescription(restViolationRules.getDescription());
				restViolationRulesComboDtoList.add(restViolationRulesComboDto);
			}
			return restViolationRulesComboDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	/**
	 * To get the RestViolationRule list 
	 * @throws Exception 
	 */
	@Override
	public List<RestViolationRuleDto> getRestViolationRuleList() throws Exception {
		try {
			logger.info("RestViolationRulesServiceImpl -> getRestViolationRuleList");
			return this.restViolationRuleDao.getRestViolationRuleList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<RulesEffectiveDateComboDto> getRestViolationRuleEffectiveDateList(Integer restViolationRuleId) throws Exception {
		logger.info("RestViolationRulesServiceImpl -> getRestViolationRuleEffectiveDateList");
		try {
			List<RulesEffectiveDateComboDto> effectiveDateList = restViolationRuleDao.geRestViolationRuleEffectiveDateList(restViolationRuleId);
			return effectiveDateList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public RestViolationRuleDetailDto getRestViolationRuleDetailsList(final Integer restViolationRuleId, String effectiveDate) throws Exception {
		logger.info("RestViolationRulesServiceImpl -> getRestViolationRuleDetailsList");
		try {
			String dbEffectiveDate = null;
			Date newDate = new Date();
			if (!StringUtils.isEmpty(effectiveDate)) {
				dbEffectiveDate = effectiveDate;
			} else {
				dbEffectiveDate = new SimpleDateFormat("yyyy-MM-dd").format(newDate);
			}
			RestViolationRuleDetailDto restViolationRuleDetailDto = this.restViolationRuleDao.getRestViolationRuleDetail(restViolationRuleId, dbEffectiveDate);
			return restViolationRuleDetailDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public RestViolationRuleDto saveOrUpdatRestViolationRule(RestViolationRuleDto restViolationRuleDto) throws Exception {
		logger.info("RestViolationRulesServiceImpl -> saveOrUpdatRestViolationRule");
		try {
			RestViolationRule restViolationRule = new RestViolationRule();
			if (restViolationRuleDto.getRestViolationRuleId() != null && restViolationRuleDto.getRestViolationRuleId() > 0) {
				restViolationRule = (RestViolationRule) getEntityById(RestViolationRule.class, restViolationRuleDto.getRestViolationRuleId());
				checkConcurrencyControl(restViolationRule.getUpdateCount(), restViolationRuleDto.getUpdateCount());
			}
			BeanUtils.copyProperties(restViolationRuleDto, restViolationRule);
			if (restViolationRule.getRestViolationRuleId() == null || restViolationRule.getRestViolationRuleId() <= 0) {
				restViolationRule.setRestViolationRuleId(null);
				restViolationRule.setUpdateCount(0);
			} else {
				restViolationRule.setUpdateCount(restViolationRuleDto.getUpdateCount() + 1);
			}
			restViolationRule.setUpdateDatetime(new Date());
			restViolationRule = restViolationRuleDao.saveOrUpdateRestViolationRule(restViolationRule);
			
			if (restViolationRuleDto.getRestViolationRuleDetailDtoList() != null && !restViolationRuleDto.getRestViolationRuleDetailDtoList().isEmpty()) {
				for (RestViolationRuleDetailDto restViolationRuleDetailDto : restViolationRuleDto.getRestViolationRuleDetailDtoList()){
					RestViolationRuleDetail restViolationRuleDetail = new RestViolationRuleDetail();
					
					BeanUtils.copyProperties(restViolationRuleDetailDto, restViolationRuleDetail);
					if (restViolationRuleDetail.getRestViolationRuleDetailId() == null || restViolationRuleDetail.getRestViolationRuleDetailId() <= 0) {
						restViolationRuleDetail.setRestViolationRuleDetailId(null);
					}
					if (restViolationRuleDetail.getInterval() == null) {
						restViolationRuleDetail.setInterval(0);
					}
					restViolationRuleDetail.setRestViolationRuleId(restViolationRule.getRestViolationRuleId());
					restViolationRuleDetail.setDeleted(restViolationRule.getDeleted());
					restViolationRuleDetail = restViolationRuleDao.saveOrUpdateRestViolationRuleDetail(restViolationRuleDetail);
				}	
			}
			BeanUtils.copyProperties(restViolationRule, restViolationRuleDto);
			return restViolationRuleDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	public void setRestViolationRuleDao(RestViolationRuleDao restViolationRuleDao) {
		this.restViolationRuleDao = restViolationRuleDao;
	}

}
