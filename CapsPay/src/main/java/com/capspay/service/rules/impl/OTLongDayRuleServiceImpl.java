package com.capspay.service.rules.impl;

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

import com.capspay.dao.rules.OTLongDayRuleDao;
import com.capspay.dto.combo.OtLongDayRuleComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.OtLongDayRuleDetailDto;
import com.capspay.dto.rules.OtLongDayRuleDto;
import com.capspay.model.rules.OtLongDayRule;
import com.capspay.model.rules.OtLongDayRuleDetail;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.rules.OTLongDayRuleService;
import com.capspay.utils.DateUtil;

/**
 * This service class performs CRUD operation for the
 * hg_rule_long_day(OTLongDayRule) table
 * 
 * @author svangara
 * 
 */

@Service(value = "otLongDayRuleService")
@Transactional
public class OTLongDayRuleServiceImpl extends ConcurrencyControllServiceUtility implements OTLongDayRuleService {
	
	private static final Logger logger = LoggerFactory.getLogger(OTLongDayRuleServiceImpl.class);

	@Autowired
	OTLongDayRuleDao otLongDayRuleDao;

	/**
	 * To get the OTLongDayRule list for OTLongDayRule combo in Rules -
	 * OTLongDayRule
	 */

	@Override
	public List<OtLongDayRuleComboDto> getOTLongDayRuleComboList() throws Exception {
		logger.info("OTLongDayRuleServiceImpl -> getOTLongDayRuleComboList");
		try {
			List<OtLongDayRule> otLongDayRuleArray = this.otLongDayRuleDao.getOTLongDayRuleComboList();
			List<OtLongDayRuleComboDto> otLongDayRuleComboDtoList = new ArrayList<OtLongDayRuleComboDto>();
			for (OtLongDayRule otLongDayRule : otLongDayRuleArray) {
				OtLongDayRuleComboDto otLongDayRuleComboDto = new OtLongDayRuleComboDto();
				otLongDayRuleComboDto.setId(otLongDayRule.getOtLongDayRuleId());
				otLongDayRuleComboDto.setLongDayName(otLongDayRule.getLongDayName());
				otLongDayRuleComboDto.setDescription(otLongDayRule.getDescription());
				otLongDayRuleComboDtoList.add(otLongDayRuleComboDto);
			}
			return otLongDayRuleComboDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}

	}

	@Override
	public List<OtLongDayRuleDto> getOTLongDayRuleList() throws Exception {
		try {
			return this.otLongDayRuleDao.getOTLongDayRuleList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<OtLongDayRuleDetailDto> getOTLongDayRuleDetailList(String effectiveDate, Integer otLongDayRuleId) throws Exception {
		logger.info("OTLongDayRuleServiceImpl -> getOTLongDayRuleDetailList");
		try {
			Date dbEffectiveDate = null;
			if (!StringUtils.isEmpty(effectiveDate)) {
				dbEffectiveDate = DateUtil.parseDate(effectiveDate);
			} else {
				dbEffectiveDate = new Date();
			}
			return this.otLongDayRuleDao.getOTLongDayRuleDetailList(dbEffectiveDate, otLongDayRuleId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<RulesEffectiveDateComboDto> getOtLongDayRuleEfectiveDateList(Integer otLongDayRuleId) throws Exception {
		logger.info("OTLongDayRuleServiceImpl -> getOtLongDayRuleEfectiveDateList");
		try {
			return otLongDayRuleDao.getOtLongDayRuleEfectiveDateList(otLongDayRuleId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public OtLongDayRuleDto saveOrUpdateOtLongDayRule( OtLongDayRuleDto otLongDayRuleDto) throws Exception {
		logger.info("OTLongDayRuleServiceImpl -> saveOrUpdateOtLongDayRule");
		try {
			OtLongDayRule otLongDayRule = new OtLongDayRule();
			if (otLongDayRuleDto.getOtLongDayRuleId() != null && otLongDayRuleDto.getOtLongDayRuleId() > 0) {
				otLongDayRule = getEntityById(OtLongDayRule.class, otLongDayRuleDto.getOtLongDayRuleId());
				checkConcurrencyControl(otLongDayRuleDto.getUpdateCount(), otLongDayRule.getUpdateCount());
			}
			BeanUtils.copyProperties(otLongDayRuleDto, otLongDayRule);
			if (otLongDayRule.getOtLongDayRuleId() == null || otLongDayRule.getOtLongDayRuleId() <= 0) {
				otLongDayRule.setOtLongDayRuleId(null);
				otLongDayRule.setUpdateCount(0);
				otLongDayRule.setDeleted(0);
			} else {
				otLongDayRule.setUpdateCount(otLongDayRuleDto.getUpdateCount() + 1);
			}
			otLongDayRule.setUpdateDatetime(new Date());
			otLongDayRule = this.otLongDayRuleDao.saveOrUpdateOtLongDayRule(otLongDayRule);

			if (otLongDayRuleDto.getOtLongDayRuleDetailDtoList() != null && !otLongDayRuleDto.getOtLongDayRuleDetailDtoList().isEmpty()) {
				for (OtLongDayRuleDetailDto otLongDayRuleDetailDto : otLongDayRuleDto.getOtLongDayRuleDetailDtoList()) {
					OtLongDayRuleDetail otLongDayRuleDetail = new OtLongDayRuleDetail();

					BeanUtils.copyProperties(otLongDayRuleDetailDto, otLongDayRuleDetail);

					if (otLongDayRuleDetail.getOtLongDayRuleDetailId() == null || otLongDayRuleDetail.getOtLongDayRuleDetailId() <= 0) {
						otLongDayRuleDetail.setOtLongDayRuleDetailId(null);
					}
					otLongDayRuleDetail.setOtLongDayRuleId(otLongDayRule.getOtLongDayRuleId());
					otLongDayRuleDetail.setDeleted(otLongDayRule.getDeleted());
					otLongDayRuleDetail = this.otLongDayRuleDao.saveOrUpdateOtLongDayRuleDetail(otLongDayRuleDetail);
				}
			}
			BeanUtils.copyProperties(otLongDayRule, otLongDayRuleDto);
			return otLongDayRuleDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	public void setOtLongDayRuleDao(OTLongDayRuleDao otLongDayRuleDao) {
		this.otLongDayRuleDao = otLongDayRuleDao;
	}

}
