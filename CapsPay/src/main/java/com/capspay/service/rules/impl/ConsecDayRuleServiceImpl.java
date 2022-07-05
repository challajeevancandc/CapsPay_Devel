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

import com.capspay.dao.rules.ConsecDayRulesDao;
import com.capspay.dto.combo.ConsecDayRulesComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.ConsecDayRulesDetailDto;
import com.capspay.dto.rules.ConsecDayRuleDto;
import com.capspay.model.rules.ConsecDayRule;
import com.capspay.model.rules.ConsecDayRulesDetail;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.rules.ConsecDayRulesService;
import com.capspay.utils.ApplicationConstants;

/**
 * This service class performs CRUD operation for the
 * hg_consec_day_rule(ConsecDayRules) table
 * 
 * @author svangara
 * 
 */

@Service(value = "consecDayRulesService")
@Transactional
public class ConsecDayRuleServiceImpl extends ConcurrencyControllServiceUtility implements ConsecDayRulesService {

	private static final Logger logger = LoggerFactory.getLogger(ConsecDayRuleServiceImpl.class);

	@Autowired
	ConsecDayRulesDao consecDayRulesDao;

	/**
	 * To get the ConsecDayRules list for ConsecDay Rule combo in Rules -
	 * ConsecDayRules
	 */

	@Override
	public List<ConsecDayRulesComboDto> getConsecDayRulesComboList() throws Exception {
		logger.info("ConsecDayRuleServiceImpl -> getConsecDayRulesComboList");
		try {
			List<ConsecDayRule> consecDayRulesArray = this.consecDayRulesDao.getConsecDayRulesComboList();
			List<ConsecDayRulesComboDto> consecDayRulesComboDtoList = new ArrayList<ConsecDayRulesComboDto>();
			for (ConsecDayRule consecDayRules : consecDayRulesArray) {
				ConsecDayRulesComboDto consecDayRulesComboDto = new ConsecDayRulesComboDto();
				consecDayRulesComboDto.setConsecutiveDayRuleId(consecDayRules.getConsecutiveDayRuleId());
				consecDayRulesComboDto.setConsecutiveDayRuleName(consecDayRules.getConsecutiveDayRuleName());
				consecDayRulesComboDto.setDescription(consecDayRules.getDescription());
				consecDayRulesComboDto.setAny2IdleDaysBreakWk(consecDayRules.getAny2IdleDaysBreakWk());
				consecDayRulesComboDtoList.add(consecDayRulesComboDto);
			}
			return consecDayRulesComboDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}

	}

	@Override
	public List<ConsecDayRuleDto> getConsecDayRuleList() throws Exception {
		logger.info("ConsecDayRuleServiceImpl -> getConsecDayRuleList");
		try {
			return this.consecDayRulesDao.getConsecDayRuleList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<RulesEffectiveDateComboDto> getConsecDayRuleEfectiveDateList(Integer consecutiveDayRuleId) throws Exception {
		logger.info("ConsecDayRuleServiceImpl -> getConsecDayRuleEfectiveDateList");
		try {
			return consecDayRulesDao.getConsecDayRuleEfectiveDateList(consecutiveDayRuleId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<ConsecDayRulesDetailDto> getConsecDayRuleHeaderDetailsList(Integer consecutiveDayRuleId, String effectiveDate) throws Exception {
		logger.info("ConsecDayRuleServiceImpl -> getConsecDayRuleHeaderDetailsList");
		try {
			String dbEffectiveDate = null;
			Date newDate = new Date();
			if (!StringUtils.isEmpty(effectiveDate)) {
				dbEffectiveDate = effectiveDate;
			} else {
				dbEffectiveDate = new SimpleDateFormat("yyyy-MM-dd").format(newDate);
			}
			return this.consecDayRulesDao.getConsecDayRuleHeaderDetailsList(consecutiveDayRuleId, dbEffectiveDate);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public ConsecDayRuleDto saveOrUpdateConsecDayRules(ConsecDayRuleDto consecDayRulesDto) throws Exception {

		logger.info("ConsecDayRuleServiceImpl -> saveOrUpdateConsecDayRules");
		try {
			ConsecDayRule consecDayRule = new ConsecDayRule();
			if (consecDayRulesDto.getConsecutiveDayRuleId() != null&& consecDayRulesDto.getConsecutiveDayRuleId() >= 1) {
				consecDayRule = getEntityById(ConsecDayRule.class, consecDayRulesDto.getConsecutiveDayRuleId());
				checkConcurrencyControl(consecDayRule.getUpdateCount(), consecDayRulesDto.getUpdateCount());
			}
			BeanUtils.copyProperties(consecDayRulesDto, consecDayRule);
			if (consecDayRule.getConsecutiveDayRuleId() == null || consecDayRule.getConsecutiveDayRuleId() <= 0) {
				consecDayRule.setConsecutiveDayRuleId(null);
				consecDayRule.setUpdateCount(0);
			} else {
				consecDayRule.setUpdateCount(consecDayRulesDto.getUpdateCount() + 1);
			}
			consecDayRule.setUpdateDatetime(new Date());
			consecDayRule = this.consecDayRulesDao.saveOrUpdateConsecDayRules(consecDayRule);

			if (consecDayRulesDto.getConsecutiveDayRuleDetailList() != null && !consecDayRulesDto.getConsecutiveDayRuleDetailList().isEmpty()) {
				for (ConsecDayRulesDetailDto consecDayRulesDetailDto : consecDayRulesDto.getConsecutiveDayRuleDetailList()) {
					ConsecDayRulesDetail consecDayRulesDetail = new ConsecDayRulesDetail();
					BeanUtils.copyProperties(consecDayRulesDetailDto, consecDayRulesDetail);
					if (consecDayRulesDetail.getConsecutiveDayRuleDetailId() == null || consecDayRulesDetail.getConsecutiveDayRuleDetailId() <= 0) {
						consecDayRulesDetail.setConsecutiveDayRuleDetailId(null);
					}
					consecDayRulesDetail.setConsecutiveDayRuleId(consecDayRule.getConsecutiveDayRuleId());
					consecDayRulesDetail.setDeleted(consecDayRulesDto.getDeleted());
					// dattype is 1
					if (consecDayRulesDetail.getDayType() == 1) {
						if (consecDayRulesDetail.getCountsToConsec() == null) {
							consecDayRulesDetail.setCountsToConsec(1);
						}
						if (consecDayRulesDetail.getCountsToWorkweek() == null) {
							consecDayRulesDetail.setCountsToWorkweek(1);
						}
						if (consecDayRulesDetail.getCountsTo2ConsecIdle() == null) {
							consecDayRulesDetail.setCountsTo2ConsecIdle(0);
						}
						if (consecDayRulesDetail.getIncludeInWklyOtTotal() == null) {
							consecDayRulesDetail.setIncludeInWklyOtTotal(1);
						}
						if (consecDayRulesDetail.getIncludeDayInWklyGuar() == null) {
							consecDayRulesDetail.setIncludeDayInWklyGuar(1);
						}
						if (consecDayRulesDetail.getOtPremium() == null) {
							consecDayRulesDetail.setOtPremium(new BigDecimal(0.000000));
						}
						if (consecDayRulesDetail.getPayHours() == null) {
							consecDayRulesDetail.setPayHours(new BigDecimal(0.000000));
						}
						if (consecDayRulesDetail.getPayCode() == null) {
							consecDayRulesDetail.setPayCode(ApplicationConstants.EMPTY_STRING);
						}
						if (consecDayRulesDetail.getPayRateSrc() == null) {
							consecDayRulesDetail.setPayRateSrc(ApplicationConstants.EMPTY_STRING);
						}
					}
					// dattype is 2
					if (consecDayRulesDetail.getDayType() == 2) {
						if (consecDayRulesDetail.getCountsToConsec() == null) {
							consecDayRulesDetail.setCountsToConsec(0);
						}
						if (consecDayRulesDetail.getCountsToWorkweek() == null) {
							consecDayRulesDetail.setCountsToWorkweek(0);
						}
						if (consecDayRulesDetail.getCountsTo2ConsecIdle() == null) {
							consecDayRulesDetail.setCountsTo2ConsecIdle(0);
						}
						if (consecDayRulesDetail.getIncludeInWklyOtTotal() == null) {
							consecDayRulesDetail.setIncludeInWklyOtTotal(0);
						}
						if (consecDayRulesDetail.getIncludeDayInWklyGuar() == null) {
							consecDayRulesDetail.setIncludeDayInWklyGuar(0);
						}
						if (consecDayRulesDetail.getOtPremium() == null) {
							consecDayRulesDetail.setOtPremium(new BigDecimal(0.000000));
						}
						if (consecDayRulesDetail.getPayHours() == null) {
							consecDayRulesDetail.setPayHours(new BigDecimal(0.000000));
						}
						if (consecDayRulesDetail.getPayCode() == null) {
							consecDayRulesDetail.setPayCode(ApplicationConstants.EMPTY_STRING);
						}
						if (consecDayRulesDetail.getPayRateSrc() == null) {
							consecDayRulesDetail.setPayRateSrc(ApplicationConstants.EMPTY_STRING);
						}
					}
					// dattype is 3
					if (consecDayRulesDetail.getDayType() == 3) {
						if (consecDayRulesDetail.getCountsToConsec() == null) {
							consecDayRulesDetail.setCountsToConsec(0);
						}
						if (consecDayRulesDetail.getCountsToWorkweek() == null) {
							consecDayRulesDetail.setCountsToWorkweek(0);
						}
						if (consecDayRulesDetail.getCountsTo2ConsecIdle() == null) {
							consecDayRulesDetail.setCountsTo2ConsecIdle(0);
						}
						if (consecDayRulesDetail.getIncludeInWklyOtTotal() == null) {
							consecDayRulesDetail.setIncludeInWklyOtTotal(0);
						}
						if (consecDayRulesDetail.getIncludeDayInWklyGuar() == null) {
							consecDayRulesDetail.setIncludeDayInWklyGuar(0);
						}
						if (consecDayRulesDetail.getOtPremium() == null) {
							consecDayRulesDetail.setOtPremium(new BigDecimal(0.000000));
						}
						if (consecDayRulesDetail.getPayHours() == null) {
							consecDayRulesDetail.setPayHours(new BigDecimal(0.000000));
						}
						if (consecDayRulesDetail.getPayCode() == null) {
							consecDayRulesDetail.setPayCode(ApplicationConstants.EMPTY_STRING);
						}
						if (consecDayRulesDetail.getPayRateSrc() == null) {
							consecDayRulesDetail.setPayRateSrc(ApplicationConstants.EMPTY_STRING);
						}
					}
					// dattype is 4
					if (consecDayRulesDetail.getDayType() == 4) {
						if (consecDayRulesDetail.getCountsToConsec() == null) {
							consecDayRulesDetail.setCountsToConsec(0);
						}
						if (consecDayRulesDetail.getCountsToWorkweek() == null) {
							consecDayRulesDetail.setCountsToWorkweek(0);
						}
						if (consecDayRulesDetail.getCountsTo2ConsecIdle() == null) {
							consecDayRulesDetail.setCountsTo2ConsecIdle(0);
						}
						if (consecDayRulesDetail.getIncludeInWklyOtTotal() == null) {
							consecDayRulesDetail.setIncludeInWklyOtTotal(0);
						}
						if (consecDayRulesDetail.getIncludeDayInWklyGuar() == null) {
							consecDayRulesDetail.setIncludeDayInWklyGuar(0);
						}
						if (consecDayRulesDetail.getOtPremium() == null) {
							consecDayRulesDetail.setOtPremium(new BigDecimal(0.000000));
						}
						if (consecDayRulesDetail.getPayHours() == null) {
							consecDayRulesDetail.setPayHours(new BigDecimal(0.000000));
						}
						if (consecDayRulesDetail.getPayCode() == null) {
							consecDayRulesDetail.setPayCode(ApplicationConstants.EMPTY_STRING);
						}
						if (consecDayRulesDetail.getPayRateSrc() == null) {
							consecDayRulesDetail.setPayRateSrc(ApplicationConstants.EMPTY_STRING);
						}
					}
					consecDayRulesDetail = this.consecDayRulesDao.saveOrUpdateConsecDayRuleHeaderDetails(consecDayRulesDetail);
				}
			}
			BeanUtils.copyProperties(consecDayRule, consecDayRulesDto);
			return consecDayRulesDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setConsecDayRulesDao(ConsecDayRulesDao consecDayRulesDao) {
		this.consecDayRulesDao = consecDayRulesDao;
	}

}
