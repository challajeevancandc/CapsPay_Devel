package com.capspay.service.rules.impl;

import java.math.BigDecimal;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import com.capspay.dao.rules.MpRuleDao;
import com.capspay.dto.combo.MPRulesComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.MpRuleDto;
import com.capspay.dto.rules.MpRuleHeaderDetailDto;
import com.capspay.dto.rules.MpRuleHeaderDto;
import com.capspay.model.rules.MpRule;
import com.capspay.model.rules.MpRuleHeader;
import com.capspay.model.rules.MpRuleHeaderDetail;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.rules.MpRuleService;
import com.capspay.utils.ApplicationConstants;

/**
 * This service class performs CRUD operation for the hg_meal_penalty(MPRules)
 * table
 * 
 * @author svangara
 * 
 */

@Service(value = "mpRulesService")
@Transactional
public class MPRuleServiceImpl extends ConcurrencyControllServiceUtility implements MpRuleService {
	
	private static final Logger logger = LoggerFactory.getLogger(MPRuleServiceImpl.class);

	@Autowired
	MpRuleDao mpRuleDao;

	/**
	 * To get the MPRules list for MPRules Assignment combo in Rules - MPRules
	 * @throws Exception 
	 */

	@Override
	public List<MPRulesComboDto> getMPRulesComboList() throws Exception {
		
		logger.info("MPRulesServiceImpl -> getMPRulesComboList");
		try {
			List<MpRule> mpRulesArray = this.mpRuleDao.getMpRulesComboList();
			List<MPRulesComboDto> mpRulesComboDtoList = new ArrayList<MPRulesComboDto>();
			for (MpRule mpRules : mpRulesArray) {
				MPRulesComboDto mpRulesComboDto = new MPRulesComboDto();
				mpRulesComboDto.setMpRuleId(mpRules.getMpRuleId());
				mpRulesComboDto.setMpName(mpRules.getMpName());
				mpRulesComboDto.setDescription(mpRules.getDescription());
				mpRulesComboDtoList.add(mpRulesComboDto);
			}
			return mpRulesComboDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	/**
	 * To get the MPRules list for Meal Penalty rules
	 */
	@Override
	public List<MpRuleDto> getMPRulesList() throws Exception {
		logger.info("MPRulesServiceImpl -> getMPRulesList");
		try {
			return this.mpRuleDao.getMpRulesList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<RulesEffectiveDateComboDto> getMPRulesEffectiveDates(Integer mpRuleId) throws Exception {		
		logger.info("MPRulesServiceImpl -> getMPRulesEffectiveDates");
		try {
			return mpRuleDao.getMpRulesEffectiveDates(mpRuleId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public MpRuleHeaderDto getMpHeaderDetailsList(Integer mpRuleId, String effectiveDate) throws Exception {
		logger.info("MpRuleServiceImpl -> getMpHeaderDetailsList");
		try {
			String dbEffectiveDate = null;
			Date newDate = new Date();
			if (!StringUtils.isEmpty(effectiveDate)) {
				dbEffectiveDate = effectiveDate;
			} else {
				dbEffectiveDate = new SimpleDateFormat("yyyy-MM-dd").format(newDate);
			}
			MpRuleHeaderDto mpRuleHeaderDto = this.mpRuleDao.getMpHeader(mpRuleId, dbEffectiveDate);
			if(mpRuleHeaderDto != null) {
				List<MpRuleHeaderDetailDto> mpRuleHeaderDetailDtoList = new ArrayList<MpRuleHeaderDetailDto>();
				mpRuleHeaderDetailDtoList = this.mpRuleDao.getMpHeaderDetails(mpRuleHeaderDto.getMpRuleDetailId());
				mpRuleHeaderDto.setMpRuleHeaderDetailDtoList(mpRuleHeaderDetailDtoList);
			}
			return mpRuleHeaderDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public MpRuleDto saveOrUpdateMpRule(MpRuleDto mpRuleDto) throws Exception {
		logger.info("OtRuleServiceImpl -> saveOrUpdateOtRule");
		try {
			MpRule mpRule = new MpRule();
			if (mpRuleDto.getMpRuleId() != null && mpRuleDto.getMpRuleId() > 0) {
				mpRule = (MpRule) getEntityById(MpRule.class, mpRuleDto.getMpRuleId());
				checkConcurrencyControl(mpRule.getUpdateCount(), mpRuleDto.getUpdateCount());
			}
			BeanUtils.copyProperties(mpRuleDto, mpRule);
			if (mpRule.getMpRuleId() == null || mpRule.getMpRuleId() <= 0) {
				mpRule.setMpRuleId(null);
				mpRule.setUpdateCount(0);
			} else {
				mpRule.setUpdateCount(mpRuleDto.getUpdateCount() + 1);
			}
			if (mpRule.getMpRuleNum() == null) {
				mpRule.setMpRuleNum(0);
			}
			mpRule.setUpdateDatetime(new Date());
			mpRule = mpRuleDao.saveOrUpdateMpRule(mpRule);
			
			if (mpRuleDto.getMpRuleHeaderDto() != null) {
				MpRuleHeader mpRuleHeader = new MpRuleHeader();
				BeanUtils.copyProperties(mpRuleDto.getMpRuleHeaderDto(), mpRuleHeader);
				if (mpRuleHeader.getMpRuleDetailId() == null || mpRuleHeader.getMpRuleDetailId() <= 0) {
					mpRuleHeader.setMpRuleDetailId(null);
				} 
				mpRuleHeader.setUpdateCount(mpRule.getUpdateCount());
				mpRuleHeader.setDeleted(mpRule.getDeleted());
				
				mpRuleHeader.setMpRuleId(mpRule.getMpRuleId());
				mpRuleHeader.setUpdateDatetime(new Date());
				mpRuleHeader.setUpdateUser(mpRule.getUpdateUser());
				
				if (mpRuleHeader.getLastMealMinimumHoursAmount() == null) {
					mpRuleHeader.setLastMealMinimumHoursAmount(new BigDecimal(0.00));
				}
				if (mpRuleHeader.getLastMealMinimumHoursCode() == null) {
					mpRuleHeader.setLastMealMinimumHoursCode(ApplicationConstants.EMPTY_STRING);
				}
				if (mpRuleHeader.getPayLastMealTimeCode() == null) {
					mpRuleHeader.setPayLastMealTimeCode(ApplicationConstants.EMPTY_STRING);
				}
				if (mpRuleHeader.getPenaltyIncrementMinutes() == null) {
					mpRuleHeader.setPenaltyIncrementMinutes(0);
				}
				if (mpRuleHeader.getPenaltyMeal1Code() == null) {
					mpRuleHeader.setPenaltyMeal1Code(ApplicationConstants.EMPTY_STRING);
				}
				if (mpRuleHeader.getPenaltyMeal1Rate() == null) {
					mpRuleHeader.setPenaltyMeal1Rate(new BigDecimal(0.00));
				}
				if (mpRuleHeader.getPenaltyTimeMaximum() == null) {
					mpRuleHeader.setPenaltyTimeMaximum(new BigDecimal(0.00));
				}
				if (mpRuleHeader.getPenaltyTimeMinimum() == null) {
					mpRuleHeader.setPenaltyTimeMinimum(new BigDecimal(0.00));
				}
				mpRuleHeader = mpRuleDao.saveOrUpdateMpRuleHeader(mpRuleHeader);
				
				if (mpRuleDto.getMpRuleHeaderDto().getMpRuleHeaderDetailDtoList() != null
						&& !mpRuleDto.getMpRuleHeaderDto().getMpRuleHeaderDetailDtoList().isEmpty()) {
					for (MpRuleHeaderDetailDto mpRuleHeaderDetailDto : mpRuleDto.getMpRuleHeaderDto().getMpRuleHeaderDetailDtoList()) {
						MpRuleHeaderDetail mpRuleHeaderDetail = new MpRuleHeaderDetail();
						
						BeanUtils.copyProperties(mpRuleHeaderDetailDto, mpRuleHeaderDetail);
						
						if (mpRuleHeaderDetail.getMpRuleDetailId() == null || mpRuleHeaderDetail.getMpRuleDetailId() <= 0) {
							mpRuleHeaderDetail.setMpRuleDetailId(null);
						}
						
						/*if (mpRuleHeaderDetailDto.getHgetHasMultiGoldTimeRule() == null) {
							otRuleHeaderDetail.setHasMultiGoldTimeRule(0);
						}*/
						if (mpRuleHeaderDetail.getMealLateFlat() == null) {
							mpRuleHeaderDetail.setMealLateFlat(new BigDecimal(0.00));
						}
						if (mpRuleHeaderDetail.getMealMissedFlat() == null) {
							mpRuleHeaderDetail.setMealMissedFlat(new BigDecimal(0.00));
						}
						
						mpRuleHeaderDetail.setUpdateUser(mpRule.getUpdateUser());
						mpRuleHeaderDetail.setUpdateCount(mpRule.getUpdateCount());
						mpRuleHeaderDetail.setDeleted(mpRule.getDeleted());
						mpRuleHeaderDetail.setUpdateDatetime(new Date());
						mpRuleHeaderDetail.setMpRuleDetailId(mpRuleHeader.getMpRuleDetailId());
						mpRuleHeaderDetail = mpRuleDao.saveOrUpdateMpRuleHeaderDetail(mpRuleHeaderDetail);
					}
				}
			}
			
			BeanUtils.copyProperties(mpRule, mpRuleDto);
			return mpRuleDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	public void setMpRulesDao(MpRuleDao mpRuleDao) {
		this.mpRuleDao = mpRuleDao;
	}

}
