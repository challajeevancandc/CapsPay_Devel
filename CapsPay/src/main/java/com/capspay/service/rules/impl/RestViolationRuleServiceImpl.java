package com.capspay.service.rules.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import javax.transaction.Transactional;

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
import com.capspay.utils.DateUtil;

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
			List<RestViolationRule> restViolationRulesArray = this.restViolationRuleDao.getRestViolationRuleList();
			List<RestViolationRuleComboDto> restViolationRulesComboDtoList = new ArrayList<RestViolationRuleComboDto>();
			for (RestViolationRule restViolationRules : restViolationRulesArray) {
				RestViolationRuleComboDto restViolationRulesComboDto = new RestViolationRuleComboDto();
				restViolationRulesComboDto.setRestViolationRuleId(restViolationRules.getRestViolationRuleId());
				restViolationRulesComboDto.setRuleName(restViolationRules.getRuleName());
				restViolationRulesComboDto.setDescription(restViolationRules.getDescription());
				restViolationRulesComboDtoList.add(restViolationRulesComboDto);
			}
			return restViolationRulesComboDtoList;
		} catch (Exception e) {
			e.printStackTrace();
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
			List<RestViolationRule> restViolationRuleList = this.restViolationRuleDao.getRestViolationRuleList();
			List<RestViolationRuleDto> restViolationRuleDtoList = new ArrayList<RestViolationRuleDto>();
			for (RestViolationRule restViolationRule : restViolationRuleList) {
				RestViolationRuleDto restViolationRuleDto = new RestViolationRuleDto();
				BeanUtils.copyProperties(restViolationRule, restViolationRuleDto);
				restViolationRuleDtoList.add(restViolationRuleDto);
			}
			return restViolationRuleDtoList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public List<RulesEffectiveDateComboDto> getRestViolationRuleEffectiveDateList(Long restViolationRuleId) throws Exception {
		logger.info("RestViolationRulesServiceImpl -> getRestViolationRuleEffectiveDateList");
		try {
			List<RulesEffectiveDateComboDto> restViolationRulEffectiveDates = new ArrayList<RulesEffectiveDateComboDto>();
			List<Object> effectiveDateList = restViolationRuleDao.geRestViolationRuleEffectiveDateList(restViolationRuleId);
			int count = 0;
			for (Object object : effectiveDateList) {
				RulesEffectiveDateComboDto effectiveDate = new RulesEffectiveDateComboDto();
				effectiveDate.setEffectiveDate(object.toString());
				effectiveDate.setId(count++);
				restViolationRulEffectiveDates.add(effectiveDate);
			}
			return restViolationRulEffectiveDates;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public RestViolationRuleDetailDto getRestViolationRuleDetailsList(final Long restViolationRuleId, String effectiveDate) throws Exception {
		try {
			Date dbEffectiveDate = null;
			logger.info("RestViolationRulesServiceImpl -> getRestViolationRuleDetailsList");
			if (!StringUtils.isEmpty(effectiveDate)) {
				dbEffectiveDate = DateUtil.parseDate(effectiveDate);
			} else {
				dbEffectiveDate = new Date(); 
			}

			RestViolationRuleDetailDto restViolationRuleDetailDto = this.restViolationRuleDao.getRestViolationRuleDetail(restViolationRuleId, dbEffectiveDate);

			
			return restViolationRuleDetailDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public RestViolationRuleDto saveOrUpdatRestViolationRule(RestViolationRuleDto restViolationRuleDto) throws Exception {
		try {
			logger.info("RestViolationRulesServiceImpl -> saveOrUpdatRestViolationRule");
			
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
			
			if (restViolationRuleDto.getRestViolationRuleDetailDtoList() != null 
					&& !restViolationRuleDto.getRestViolationRuleDetailDtoList().isEmpty()) {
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
			e.printStackTrace();
			throw e;
		}
	}
	
	public void setRestViolationRuleDao(
			RestViolationRuleDao restViolationRuleDao) {
		this.restViolationRuleDao = restViolationRuleDao;
	}

}
