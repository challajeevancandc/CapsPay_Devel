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

import com.capspay.dao.rules.OtRuleDao;
import com.capspay.dto.combo.OtRuleComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.OtRuleDto;
import com.capspay.dto.rules.OtRuleHeaderDetailDto;
import com.capspay.dto.rules.OtRuleHeaderDto;
import com.capspay.model.rules.OtRule;
import com.capspay.service.rules.OtRuleService;

/**
 * This service class performs CRUD operation for the hg_rule(OTRules) table
 * 
 * @author bpatil
 * 
 */

@Service(value = "otRuleService")
@Transactional
public class OtRuleServiceImpl implements OtRuleService {
	private static final Logger logger = LoggerFactory.getLogger(OtRuleServiceImpl.class);

	@Autowired
	OtRuleDao otRuleDao;

	/**
	 * To get the OTRules list for OTRules Assignment combo in Rules - OTRules
	 */
	@Override
	public List<OtRuleComboDto> getOtRuleComboList() {
		logger.info("OTRuleServiceImpl -> getOTRulesComboList");
		List<OtRule> otRuleList = this.otRuleDao.getOTRuleList();
		List<OtRuleComboDto> otRulesComboDtoList = new ArrayList<OtRuleComboDto>();
		for (OtRule otRule : otRuleList) {
			OtRuleComboDto otRuleComboDto = new OtRuleComboDto();
			otRuleComboDto.setOtRuleId(otRule.getOtRuleId());
			otRuleComboDto.setOtRuleName(otRule.getRuleName());
			otRuleComboDto.setDescription(otRule.getDescription());
			otRulesComboDtoList.add(otRuleComboDto);
		}
		return otRulesComboDtoList;

	}
	
	/**
	 * To get the OTRules list for Over time rules
	 */
	@Override
	public List<OtRuleDto> getOtRuleList() {
		logger.info("OTRuleServiceImpl -> getOtRuleList");
		List<OtRule> otRuleList = this.otRuleDao.getOTRuleList();
		List<OtRuleDto> otRuleDtoList = new ArrayList<OtRuleDto>();
		for (OtRule otRule : otRuleList) {
			OtRuleDto otRuleDto = new OtRuleDto();
			BeanUtils.copyProperties(otRule, otRuleDto);
			/*List<OtRuleHeader> otRuleHeaderList = otRule.getOtRuleHeaderList();
			List<OtRuleHeaderDto> otRuleHeaderDtoList = new ArrayList<OtRuleHeaderDto>();
			for (OtRuleHeader otRuleHeader : otRuleHeaderList) {
				OtRuleHeaderDto otRuleHeaderDto = new OtRuleHeaderDto();
				BeanUtils.copyProperties(otRuleHeader, otRuleHeaderDto);
				otRuleHeaderDtoList.add(otRuleHeaderDto);
			}
			otRuleDto.setOtRuleHeaderDtoList(otRuleHeaderDtoList);*/
			otRuleDtoList.add(otRuleDto);
		}
		return otRuleDtoList;
	}
	
	@Override
	public List<RulesEffectiveDateComboDto> getOtRuleEffectiveDateList(final Long otRuleId) {
		List<RulesEffectiveDateComboDto> otRuleEffectiveDates = new ArrayList<RulesEffectiveDateComboDto>();
		List<Object> effectiveDateList = otRuleDao.getOtRuleEffectiveDateList(otRuleId);
		int count = 0;
		for (Object object : effectiveDateList) {
			RulesEffectiveDateComboDto effectiveDate = new RulesEffectiveDateComboDto();
			effectiveDate.setEffectiveDate(object.toString());
			effectiveDate.setId(count++);
			otRuleEffectiveDates.add(effectiveDate);
		}
		return otRuleEffectiveDates;
	}

	@Override
	public OtRuleHeaderDto getOtHeaderDetailsList(final Long otRuleId, Date effectiveDate) {
		logger.info("OtRuleServiceImpl -> getOtHeaderDetailsList");
		if (effectiveDate == null || effectiveDate.toString().length() < 10) {
			effectiveDate = new Date();
		}
		
		OtRuleHeaderDto otRuleHeaderDto = this.otRuleDao.getOtHeader(otRuleId, effectiveDate); 
		
		if (otRuleHeaderDto != null ) {
			List<OtRuleHeaderDetailDto> otRuleHeaderDetailDtoList = new ArrayList<OtRuleHeaderDetailDto>();
			otRuleHeaderDetailDtoList = this.otRuleDao.getOtHeaderDetails(otRuleHeaderDto.getOtRuleHeaderId()); 
			otRuleHeaderDto.setOtRuleHeaderDetailDtoList(otRuleHeaderDetailDtoList);
		}
		return otRuleHeaderDto;
	}
	
	public void setOtRuleDao(OtRuleDao otRuleDao) {
		this.otRuleDao = otRuleDao;
	}

	
}
