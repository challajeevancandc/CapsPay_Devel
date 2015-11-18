package com.capspay.service.rules.impl;

import java.math.BigDecimal;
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

import com.capspay.dao.rules.ConsecDayRulesDao;
import com.capspay.dto.combo.ConsecDayRulesComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.rules.ConsecDayRulesDetailDto;
import com.capspay.dto.rules.ConsecDayRulesDto;
import com.capspay.model.rules.ConsecDayRules;
import com.capspay.model.rules.ConsecDayRulesDetail;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.rules.ConsecDayRulesService;
import com.capspay.utils.DateUtil;

/**
 * This service class performs CRUD operation for the
 * hg_consec_day_rule(ConsecDayRules) table
 * 
 * @author svangara
 * 
 */

@Service(value = "consecDayRulesService")
@Transactional
public class ConsecDayRulesServiceImpl extends ConcurrencyControllServiceUtility implements ConsecDayRulesService {
	
	private static final Logger logger = LoggerFactory.getLogger(ConsecDayPayBandServiceImpl.class);

	@Autowired
	ConsecDayRulesDao consecDayRulesDao;

	/**
	 * To get the ConsecDayRules list for ConsecDay Rule combo in Rules -
	 * ConsecDayRules
	 */

	@Override
	public List<ConsecDayRulesComboDto> getConsecDayRulesComboList() throws Exception {
		logger.info("ConsecDayRulesServiceImpl -> getConsecDayRulesComboList");
		try {
			List<ConsecDayRules> consecDayRulesArray = this.consecDayRulesDao.getConsecDayRulesComboList();
			List<ConsecDayRulesComboDto> consecDayRulesComboDtoList = new ArrayList<ConsecDayRulesComboDto>();
			for (ConsecDayRules consecDayRules : consecDayRulesArray) {
				ConsecDayRulesComboDto consecDayRulesComboDto = new ConsecDayRulesComboDto();
				consecDayRulesComboDto.setConsecutiveDayRuleId(consecDayRules.getConsecutiveDayRuleId());
				consecDayRulesComboDto.setConsecutiveDayRuleName(consecDayRules.getConsecutiveDayRuleName());
				consecDayRulesComboDto.setDescription(consecDayRules.getDescription());
				consecDayRulesComboDto.setAny2IdleDaysBreakWk(consecDayRules.getAny2IdleDaysBreakWk());
				consecDayRulesComboDtoList.add(consecDayRulesComboDto);
			}
			return consecDayRulesComboDtoList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}

	}

	@Override
	public List<ConsecDayRulesDto> getConsecDayRuleList() throws Exception {
		logger.info("ConsecDayRulesServiceImpl -> getConsecDayRuleList");
		try {
			return this.consecDayRulesDao.getConsecDayRuleList();
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public List<RulesEffectiveDateComboDto> getConsecDayRuleEfectiveDateList(Long consecutiveDayRuleId) throws Exception {
		logger.info("ConsecDayRulesServiceImpl -> getConsecDayRuleEfectiveDateList");
		try {
			List<RulesEffectiveDateComboDto> consecDayRuleEfectiveDates = new ArrayList<RulesEffectiveDateComboDto>();
			List<Object> effectiveDateList = consecDayRulesDao.getConsecDayRuleEfectiveDateList(consecutiveDayRuleId);
			int count = 0;
			for (Object object : effectiveDateList) {
				RulesEffectiveDateComboDto effectiveDate = new RulesEffectiveDateComboDto();
				effectiveDate.setEffectiveDate(object.toString());
				effectiveDate.setId(count++);
				consecDayRuleEfectiveDates.add(effectiveDate);
			}
			return consecDayRuleEfectiveDates;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public List<ConsecDayRulesDetailDto> getConsecDayRuleHeaderDetailsList(Long consecutiveDayRuleId, String effectiveDate) throws Exception {
		logger.info("ConsecDayRulesServiceImpl -> getConsecDayRuleHeaderDetailsList");
		try {
			Date dbEffectiveDate = null;
			if (!StringUtils.isEmpty(effectiveDate)) {
				dbEffectiveDate = DateUtil.parseDate(effectiveDate);
			} else {
				dbEffectiveDate = new Date();
			}
			return this.consecDayRulesDao.getConsecDayRuleHeaderDetailsList(consecutiveDayRuleId, dbEffectiveDate);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public ConsecDayRulesDto saveOrUpdateConsecDayRules(ConsecDayRulesDto consecDayRulesDto) throws Exception {
		
		logger.info("ConsecDayRulesServiceImpl -> saveOrUpdateConsecDayRules");
		try {
			ConsecDayRules consecDayRules = new ConsecDayRules(); 
			if (consecDayRulesDto.getConsecutiveDayRuleId() != null && consecDayRulesDto.getConsecutiveDayRuleId() >= 1) {
				consecDayRules = getEntityById(ConsecDayRules.class, consecDayRulesDto.getConsecutiveDayRuleId());
				checkConcurrencyControl(consecDayRules.getUpdateCount(), consecDayRulesDto.getUpdateCount());
			}
			BeanUtils.copyProperties(consecDayRulesDto, consecDayRules);
			if (consecDayRules.getConsecutiveDayRuleId() == null || consecDayRules.getConsecutiveDayRuleId() <= 0) {
				consecDayRules.setConsecutiveDayRuleId(null);
				consecDayRules.setUpdateCount(0);
			} else {
				consecDayRules.setUpdateCount(consecDayRulesDto.getUpdateCount() + 1);
			}
			consecDayRules.setUpdateDatetime(new Date());
			consecDayRules = this.consecDayRulesDao.saveOrUpdateConsecDayRules(consecDayRules);
			if (consecDayRulesDto.getConsecutiveDayRuleDetailList() != null && !consecDayRulesDto.getConsecutiveDayRuleDetailList().isEmpty()) {
				for (ConsecDayRulesDetailDto consecDayRulesDetailDto : consecDayRulesDto.getConsecutiveDayRuleDetailList()) {
					ConsecDayRulesDetail consecDayRulesDetail = new ConsecDayRulesDetail();
					BeanUtils.copyProperties(consecDayRulesDetailDto, consecDayRulesDetail);
					if (consecDayRulesDetail.getConsecutiveDayRuleDetailId() == null || consecDayRulesDetail.getConsecutiveDayRuleDetailId() <=0) {
						consecDayRulesDetail.setConsecutiveDayRuleDetailId(null);
					}
					consecDayRulesDetail.setConsecutiveDayRuleId(consecDayRules.getConsecutiveDayRuleId());
					consecDayRulesDetail.setDeleted(consecDayRulesDto.getDeleted());
					//dattype is 1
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
							consecDayRulesDetail.setPayCode("");
						}
						if (consecDayRulesDetail.getPayRateSrc() == null) {
							consecDayRulesDetail.setPayRateSrc("");
						}
					}
					//dattype is 2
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
							consecDayRulesDetail.setPayCode("");
						}
						if (consecDayRulesDetail.getPayRateSrc() == null) {
							consecDayRulesDetail.setPayRateSrc("");
						}
					}
					//dattype is 3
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
							consecDayRulesDetail.setPayCode("");
						}
						if (consecDayRulesDetail.getPayRateSrc() == null) {
							consecDayRulesDetail.setPayRateSrc("");
						}
					}
					//dattype is 4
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
							consecDayRulesDetail.setPayCode("");
						}
						if (consecDayRulesDetail.getPayRateSrc() == null) {
							consecDayRulesDetail.setPayRateSrc("");
						}
					}
					consecDayRulesDetail = this.consecDayRulesDao.saveOrUpdateConsecDayRuleHeaderDetails(consecDayRulesDetail);
				}
			}
			BeanUtils.copyProperties(consecDayRules, consecDayRulesDto);
			return consecDayRulesDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	public void setConsecDayRulesDao(ConsecDayRulesDao consecDayRulesDao) {
		this.consecDayRulesDao = consecDayRulesDao;
	}

}
