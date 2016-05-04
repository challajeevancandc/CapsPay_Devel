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

import com.capspay.dao.rules.OtRuleDao;
import com.capspay.dto.combo.OtRuleComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.OtRuleDto;
import com.capspay.dto.rules.OtRuleHeaderDetailDto;
import com.capspay.dto.rules.OtRuleHeaderDto;
import com.capspay.dto.rules.OtRuleMultiplierDetailDto;
import com.capspay.model.rules.OtRule;
import com.capspay.model.rules.OtRuleHeader;
import com.capspay.model.rules.OtRuleHeaderDetail;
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
				BeanUtils.copyProperties(otRule, otRuleDto);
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
			if (otRuleDto.getOtRuleId() != null && otRuleDto.getOtRuleId() > 0) {
				otRule = getEntityById(OtRule.class, otRuleDto.getOtRuleId());
				checkConcurrencyControl(otRule.getUpdateCount(), otRuleDto.getUpdateCount());
			}
			BeanUtils.copyProperties(otRuleDto, otRule);
			if (otRule.getOtRuleId() == null || otRule.getOtRuleId() <= 0) {
				otRule.setOtRuleId(null);
				otRule.setUpdateCount(0);
			} else {
				otRule.setUpdateCount(otRuleDto.getUpdateCount() + 1);
			}
			otRule.setUpdateDatetime(new Date());
			otRule = otRuleDao.saveOrUpdateOtRule(otRule);
			if (otRuleDto.getOtRuleHeaderDto() != null) {
				OtRuleHeader otRuleHeader = new OtRuleHeader();
				BeanUtils.copyProperties(otRuleDto.getOtRuleHeaderDto(), otRuleHeader);
				if (otRuleHeader.getOtRuleHeaderId() == null || otRuleHeader.getOtRuleHeaderId() <= 0) {
					otRuleHeader.setOtRuleHeaderId(null);
				}
				otRuleHeader.setUpdateCount(otRule.getUpdateCount());
				otRuleHeader.setDeleted(otRule.getDeleted());

				otRuleHeader.setOtRuleId(otRule.getOtRuleId());
				otRuleHeader.setUpdateDatetime(new Date());
				otRuleHeader.setUpdateUser(otRule.getUpdateUser());

				otRuleHeader = otRuleDao.saveOrUpdateOtRuleHeader(otRuleHeader);

				if (otRuleDto.getOtRuleHeaderDto().getOtRuleHeaderDetailDtoList() != null
						&& !otRuleDto.getOtRuleHeaderDto().getOtRuleHeaderDetailDtoList().isEmpty()) {
					for (OtRuleHeaderDetailDto otRuleHeaderDetailDto : otRuleDto.getOtRuleHeaderDto()
							.getOtRuleHeaderDetailDtoList()) {
						OtRuleHeaderDetail otRuleHeaderDetail = new OtRuleHeaderDetail();

						BeanUtils.copyProperties(otRuleHeaderDetailDto, otRuleHeaderDetail);

						if (otRuleHeaderDetail.getOtRuleDetailId() == null
								|| otRuleHeaderDetail.getOtRuleDetailId() <= 0) {
							otRuleHeaderDetail.setOtRuleDetailId(null);
						}
						if (otRuleHeaderDetailDto.getIsMultiGoldTimeRule() == null) {
							otRuleHeaderDetail.setIsMultiGoldTimeRule(0);
						}
						otRuleHeaderDetail.setDeleted(otRule.getDeleted());
						otRuleHeaderDetail.setOtRuleHeaderId(otRuleHeader.getOtRuleHeaderId());
						otRuleHeaderDetail = otRuleDao.saveOrUpdateOtRuleHeaderDetail(otRuleHeaderDetail);
					}
				}
			}
			BeanUtils.copyProperties(otRule, otRuleDto);
			return otRuleDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	public void setOtRuleDao(OtRuleDao otRuleDao) {
		this.otRuleDao = otRuleDao;
	}

}
