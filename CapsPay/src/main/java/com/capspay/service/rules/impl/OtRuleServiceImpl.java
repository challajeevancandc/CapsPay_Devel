package com.capspay.service.rules.impl;

import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.apache.commons.beanutils.BeanUtils;
import org.apache.commons.beanutils.BeanUtilsBean;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import com.capspay.dao.rules.OtRuleDao;
import com.capspay.dto.combo.OtRuleComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.OtRuleDto;
import com.capspay.dto.rules.OtRuleHeaderDetailDto;
import com.capspay.dto.rules.OtRuleHeaderDto;
import com.capspay.dto.rules.OtRuleMultiplierDetailDto;
import com.capspay.dto.rules.OtRuleMultiplierDto;
import com.capspay.model.rules.OtRule;
import com.capspay.model.rules.OtRuleHeader;
import com.capspay.model.rules.OtRuleHeaderDetail;
import com.capspay.model.rules.OtRuleMultiplier;
import com.capspay.model.rules.OtRuleMultiplierDetail;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.rules.OtRuleService;

/**
 * This service class performs CRUD operation for the hg_rule(OTRules) table
 * 
 * @author bpatil
 * 
 */

@Service(value = "otRuleService")
@Transactional
public class OtRuleServiceImpl extends ConcurrencyControllServiceUtility implements OtRuleService {

	private static final Logger logger = LoggerFactory.getLogger(OtRuleServiceImpl.class);

	@Autowired
	OtRuleDao otRuleDao;

	/**
	 * To get the OTRules list for OTRules Assignment combo in Rules - OTRules
	 * 
	 * @throws Exception
	 */
	@Override
	public List<OtRuleComboDto> getOtRuleComboList() throws Exception {
		logger.info("OTRuleServiceImpl -> getOTRulesComboList");
		try {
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
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	/**
	 * To get the OTRules list for Over time rules
	 * 
	 * @throws Exception
	 */
	@Override
	public List<OtRuleDto> getOtRuleList() throws Exception {
		logger.info("OTRuleServiceImpl -> getOtRuleList");
		try {
			List<OtRule> otRuleList = this.otRuleDao.getOTRuleList();
			List<OtRuleDto> otRuleDtoList = new ArrayList<OtRuleDto>();
			for (OtRule otRule : otRuleList) {
				OtRuleDto otRuleDto = new OtRuleDto();
				BeanUtils.copyProperties(otRuleDto, otRule);
				otRuleDtoList.add(otRuleDto);
			}
			return otRuleDtoList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public List<RulesEffectiveDateComboDto> getOtRuleEffectiveDateList(final Integer otRuleId) throws Exception {
		logger.info("OTRuleServiceImpl -> getOtRuleEffectiveDateList");
		try {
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
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public OtRuleHeaderDto getOtHeaderDetailsList(final Integer otRuleId, String effectiveDate) throws Exception {
		logger.info("OtRuleServiceImpl -> getOtHeaderDetailsList");
		try {
			String dbEffectiveDate = null;
			Date newDate = new Date();
			if (!StringUtils.isEmpty(effectiveDate)) {
				dbEffectiveDate = effectiveDate;
			} else {
				dbEffectiveDate = new SimpleDateFormat("yyyy-MM-dd").format(newDate);
			}
			OtRuleHeaderDto otRuleHeaderDto = this.otRuleDao.getOtHeader(otRuleId, dbEffectiveDate);
			if (otRuleHeaderDto != null) {
				List<OtRuleHeaderDetailDto> otRuleHeaderDetailDtoList = new ArrayList<OtRuleHeaderDetailDto>();
				otRuleHeaderDetailDtoList = this.otRuleDao.getOtHeaderDetails(otRuleHeaderDto.getOtRuleHeaderId());
				
				if (otRuleHeaderDetailDtoList != null && !otRuleHeaderDetailDtoList.isEmpty()) {
					for (OtRuleHeaderDetailDto otRuleHeaderDetailDto : otRuleHeaderDetailDtoList) {
						List<OtRuleMultiplierDetailDto> otRuleMultiplierDetailList = otRuleDao.getOtDetailMultipliers(otRuleHeaderDetailDto.getOtRuleDetailId());
						otRuleHeaderDetailDto.setOtRuleMultiplierDetailList(otRuleMultiplierDetailList);
					}
					
				}
				otRuleHeaderDto.setOtRuleHeaderDetailDtoList(otRuleHeaderDetailDtoList);
			}
			return otRuleHeaderDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public OtRuleDto saveOrUpdateOtRule(OtRuleDto otRuleDto) throws Exception {
		logger.info("OtRuleServiceImpl -> saveOrUpdateOtRule");
		try {
			OtRule otRule = new OtRule();
			
			//Concurrency check 
			if (otRuleDto.getOtRuleId() != null && otRuleDto.getOtRuleId() > 0) {
				otRule = getEntityById(OtRule.class, otRuleDto.getOtRuleId());
				checkConcurrencyControl(otRule.getUpdateCount(), otRuleDto.getUpdateCount());
			}
			BeanUtilsBean.getInstance().getConvertUtils().register(false, false, 0);
			BeanUtils.copyProperties(otRule, otRuleDto);
			// Saving Hg_Ot_rule
			if (otRule.getOtRuleId() == null || otRule.getOtRuleId() <= 0) {
				otRule.setOtRuleId(null);
				otRule.setUpdateCount(0);
			} else {
				otRule.setUpdateCount(otRuleDto.getUpdateCount() + 1);
			}
			otRule.setUpdateDatetime(new Date());
			otRule = otRuleDao.saveOrUpdateOtRule(otRule);
			
			Map<String, Integer> savedRuleMultipliers = new HashMap<String, Integer>(); 
			// Saving Hg_Ot_Rule_Header
			if (otRuleDto.getOtRuleHeaderDto() != null && otRule.getOtRuleId() != null) {
				
				OtRuleHeader otRuleHeader = new OtRuleHeader();
				BeanUtils.copyProperties(otRuleHeader, otRuleDto.getOtRuleHeaderDto());
				
				if (otRuleHeader.getOtRuleHeaderId() == null || otRuleHeader.getOtRuleHeaderId() <= 0) {
					otRuleHeader.setOtRuleHeaderId(null);
				}
				
				otRuleHeader.setUpdateCount(otRule.getUpdateCount());
				otRuleHeader.setDeleted(otRule.getDeleted());

				otRuleHeader.setOtRuleId(otRule.getOtRuleId());
				otRuleHeader.setUpdateDatetime(new Date());
				otRuleHeader.setUpdateUser(otRule.getUpdateUser());
				otRuleHeader.setDeleted(otRuleDto.getDeleted());
				
				if (otRuleHeader.getOtRuleLongDayId() == null || otRuleHeader.getOtRuleLongDayId() == 0) {
					otRuleHeader.setOtRuleLongDayId(null);
				}
				
				otRuleHeader = otRuleDao.saveOrUpdateOtRuleHeader(otRuleHeader);
				
				//BeanUtils.copyProperties(otRuleHeader, otRuleDto.getOtRuleHeaderDto());
				
				//Saving Hg_Ot_Rule_Detail
				if (otRuleDto.getOtRuleHeaderDto().getOtRuleHeaderDetailDtoList() != null && !otRuleDto.getOtRuleHeaderDto().getOtRuleHeaderDetailDtoList().isEmpty()) {
					
					for (OtRuleHeaderDetailDto otRuleHeaderDetailDto : otRuleDto.getOtRuleHeaderDto().getOtRuleHeaderDetailDtoList()) {
						
						OtRuleHeaderDetail otRuleDetail = new OtRuleHeaderDetail();
						OtRuleHeaderDetail otRuleHeaderDetail = new OtRuleHeaderDetail();

						BeanUtils.copyProperties(otRuleDetail, otRuleHeaderDetailDto);

						if (otRuleDetail.getOtRuleDetailId() == null || otRuleDetail.getOtRuleDetailId() <= 0) {
							otRuleDetail.setOtRuleDetailId(null);
						}
						otRuleDetail.setDeleted(otRule.getDeleted());
						otRuleDetail.setOtRuleHeaderId(otRuleHeader.getOtRuleHeaderId());
						otRuleDetail.setDeleted(otRuleDto.getDeleted());
						otRuleHeaderDetail = saveOrUpdateOtRuleHeaderDetail(otRuleDetail);
						
						if (otRuleHeaderDetailDto.getOtRuleMultiplierDetailList() != null && !otRuleHeaderDetailDto.getOtRuleMultiplierDetailList().isEmpty()) {
							
							for (OtRuleMultiplierDetailDto otRuleMultiplierDetailDto : otRuleHeaderDetailDto.getOtRuleMultiplierDetailList()) {
								
								Integer ruleMultiplierId = otRuleDao.getRuleMultiplierIdBySortIndex(otRuleMultiplierDetailDto.getRuleSortIndex());
								
								// check whether recently saved
								if (savedRuleMultipliers.containsKey("r" + otRuleMultiplierDetailDto.getRuleSortIndex())) {
									ruleMultiplierId = savedRuleMultipliers.get("r" + otRuleMultiplierDetailDto.getRuleSortIndex());
								}
								
								if (ruleMultiplierId == null || ruleMultiplierId < 1) {
									// if newly added Multiplier - insert 
									OtRuleMultiplierDto otRuleMultiplier = new OtRuleMultiplierDto();
									otRuleMultiplier.setCreateDatetime(new Date());
									otRuleMultiplier.setDeleted(0);
									otRuleMultiplier.setUpdateDatetime(new Date());
									otRuleMultiplier.setUpdateUser(otRuleDto.getUpdateUser());
									otRuleMultiplier.setRuleSortIndex(otRuleMultiplierDetailDto.getRuleSortIndex());
									otRuleMultiplier.setRuleMultiplierName("r" + otRuleMultiplierDetailDto.getRuleSortIndex());
									otRuleMultiplier = saveOrUpdateOtRuleMultiplier(otRuleMultiplier);
									ruleMultiplierId = otRuleMultiplier.getOtRuleMultiplierId();
									savedRuleMultipliers.put(otRuleMultiplier.getRuleMultiplierName(), ruleMultiplierId);
								}
								
								OtRuleMultiplierDetail otRuleMultiplierDetail = new OtRuleMultiplierDetail();
								BeanUtils.copyProperties(otRuleMultiplierDetail, otRuleMultiplierDetailDto);
								
								if (otRuleMultiplierDetail.getRuleMultiplierDetailId() == null || otRuleMultiplierDetail.getRuleMultiplierDetailId() < 1) {
									otRuleMultiplierDetail.setRuleMultiplierDetailId(null);
									otRuleMultiplierDetail.setCreateDatetime(new Date());
								}
								otRuleMultiplierDetail.setOtRuleMultiplierId(ruleMultiplierId);
								
								otRuleMultiplierDetail.setRuleHours(otRuleMultiplierDetailDto.getRuleHours());
								otRuleMultiplierDetail.setRuleMultiplier(otRuleMultiplierDetailDto.getRuleMultiplier());								
								otRuleMultiplierDetail.setOtRuleDetailId(otRuleHeaderDetail.getOtRuleDetailId());
								otRuleMultiplierDetail.setDeleted(otRuleDto.getDeleted());
								otRuleMultiplierDetail.setUpdateDatetime(new Date());
								otRuleMultiplierDetail.setUpdateUser(otRuleDto.getUpdateUser());
								otRuleDao.saveOrUpdateOtRuleMultiplierDetail(otRuleMultiplierDetail);
							}
						}
					}
				}
			}
			BeanUtils.copyProperties(otRuleDto, otRule);
			return otRuleDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	
	private OtRuleHeaderDetail saveOrUpdateOtRuleHeaderDetail(OtRuleHeaderDetail otRuleHeaderDetail) {
		logger.info("OtRuleServiceImpl -> saveOrUpdateOtRuleHeaderDetail");
		return otRuleDao.saveOrUpdateOtRuleHeaderDetail(otRuleHeaderDetail);
	}

	private OtRuleMultiplierDto saveOrUpdateOtRuleMultiplier(OtRuleMultiplierDto otRuleMultiplierDto) throws Exception {
		logger.info("OtRuleServiceImpl -> saveOrUpdateOtRuleMultiplier");
		try {
			OtRuleMultiplier otRuleMultiplier = new OtRuleMultiplier();
			BeanUtils.copyProperties(otRuleMultiplierDto, otRuleMultiplier);
			otRuleMultiplier = otRuleDao.saveOrUpdateOtRuleMultiplier(otRuleMultiplier);
			BeanUtils.copyProperties(otRuleMultiplier, otRuleMultiplierDto);
			return otRuleMultiplierDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	public void setOtRuleDao(OtRuleDao otRuleDao) {
		this.otRuleDao = otRuleDao;
	}
}
