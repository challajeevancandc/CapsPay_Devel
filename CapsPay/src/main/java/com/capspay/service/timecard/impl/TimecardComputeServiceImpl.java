package com.capspay.service.timecard.impl;

import static com.capspay.utils.ApplicationConstants.ZERO;
import static com.capspay.utils.HtgConstants.HOURS_24;
import static com.capspay.utils.HtgConstants.PAY_TYPE_REG;
import static com.capspay.utils.HtgConstants.PAY_TYPE_REG_CODE;
import static com.capspay.utils.HtgConstants.RATE_UNIT_DAY;
import static com.capspay.utils.HtgConstants.RATE_UNIT_WEEK;
import static com.capspay.utils.HtgConstants.TC_STATUS_HOA;
import static com.capspay.utils.HtgConstants.TC_STATUS_WORK;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.text.ParseException;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.apache.commons.lang.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.timecard.HtgCalculationDao;
import com.capspay.dto.htg.HtgCdRule;
import com.capspay.dto.htg.HtgCodRule;
import com.capspay.dto.htg.HtgMinCallDto;
import com.capspay.dto.htg.HtgMpRule;
import com.capspay.dto.htg.HtgMpRuleDetail;
import com.capspay.dto.htg.HtgMpRuleDetailIntervals;
import com.capspay.dto.htg.HtgNpRule;
import com.capspay.dto.htg.HtgOtRule;
import com.capspay.dto.htg.HtgPreviousTcDayDetails;
import com.capspay.dto.htg.HtgRvRule;
import com.capspay.dto.timecard.CrewTimeCardHtgDetails;
import com.capspay.dto.timecard.CrewTimecardDayDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.TimecardDayDto;
import com.capspay.dto.timecard.TimecardGrossDto;
import com.capspay.service.htg.HtgService;
import com.capspay.service.timecard.TimecardComputeService;
import com.capspay.utils.DateUtil;

@Transactional (readOnly = true)
@Service
public class TimecardComputeServiceImpl implements TimecardComputeService {
	
	private BigDecimal multiplier = ZERO;
	private BigDecimal additionalMultiplier = ZERO;
	private BigDecimal rate = ZERO;
	private BigDecimal subtractMultiplier = ZERO;
	private BigDecimal increment = ZERO; 
	
	@Autowired
	private HtgCalculationDao htgCalculationDao;
	
	@Autowired
	private HtgService htgService;
	

	@Override
	public void processExemptTimecard(CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails) {
	
		// iterate each time card day
		
		List<TimecardGrossDto> timecardGrossList = new ArrayList<TimecardGrossDto>();
		
		for (CrewTimecardDayDto timecardDay : tch.getTimecardDayList()) {
			
			BigDecimal hourlyRate = ZERO;
			BigDecimal workedHours = ZERO;
			BigDecimal guaranteeHours = timecardDay.getGuaranteeHours() != null && timecardDay.getGuaranteeHours().compareTo(ZERO) > 0 ? timecardDay.getGuaranteeHours() : tch.getGuaranteeHours();
			
			// Find hourly rate & worked hours
			if (RATE_UNIT_DAY.equals(tch.getRateUnit())) {
				hourlyRate = timecardDay.getPayRate() != null && timecardDay.getPayRate().compareTo(ZERO) > 0 ? timecardDay.getPayRate().divide(guaranteeHours) : tch.getNegotiationRate().divide(guaranteeHours);
				workedHours = guaranteeHours;
			} else if (RATE_UNIT_WEEK.equals(tch.getRateUnit())) {
				hourlyRate = timecardDay.getPayRate() != null && timecardDay.getPayRate().compareTo(ZERO) > 0 ? timecardDay.getPayRate().divide(guaranteeHours) : tch.getNegotiationRate().divide(guaranteeHours);
				
				workedHours = guaranteeHours.divide(new BigDecimal(tch.getGuaranteeDays()));
			} else {
				// Assuming hourly rate
				hourlyRate = timecardDay.getPayRate() != null && timecardDay.getPayRate().compareTo(ZERO) > 0 ? timecardDay.getPayRate() : tch.getNegotiationRate();
				workedHours = guaranteeHours;
			}
			
			TimecardGrossDto timecardGross = new TimecardGrossDto();
			
			timecardGross.setTimecardDayId(timecardDay.getTimecardDayId());
			timecardGross.setTimecardHeaderId(tch.getTimecardHeaderId());
			
			timecardGross.setTk1Value(timecardDay.getTk1Value());
			timecardGross.setTk2Value(timecardDay.getTk2Value());
			timecardGross.setTk3Value(timecardDay.getTk3Value());
			timecardGross.setTk4Value(timecardDay.getTk4Value());
			timecardGross.setTk5Value(timecardDay.getTk5Value());
			timecardGross.setTk6Value(timecardDay.getTk6Value());
			timecardGross.setTk7Value(timecardDay.getTk7Value());
			timecardGross.setTk8Value(timecardDay.getTk8Value());
			timecardGross.setTk9Value(timecardDay.getTk9Value());
			timecardGross.setTk10Value(timecardDay.getTk10Value());
			timecardGross.setPayTypeCode(PAY_TYPE_REG_CODE);
			timecardGross.setPayType(PAY_TYPE_REG);
			timecardGross.setMultiplier(100);
			timecardGross.setCalcPayRate(hourlyRate);
			timecardGross.setHours(workedHours);
			timecardGross.setIsFromCalculation(1);
			timecardGross.setPensionHours(ZERO);
			timecardGross.setContractUnionScheduleOccupationId(timecardDay.getContractUnionScheduleOccupationId());
			timecardGross.setTcFringePayoutId(null);
			timecardGross.setTcTimecardDayHnwPayoutId(null);
			timecardGross.setDeleted(0);
			timecardGross.setUpdateCount(0);
			timecardGross.setHourlyScaleRate(ZERO);
			timecardGross.setBenefitHourlyScaleRate(ZERO);
			timecardGross.setSickTimeHours(ZERO);
			timecardGross.setIsOverrideSickTimeHours(0);
			timecardGross.setIsHideRate(0);
		
			timecardGrossList.add(timecardGross);
		}
	}
	
	@Override
	public void processNonExemptTimecard(CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails) throws ParseException {
		
		int firstDayOfTimecard = 1;
		int dayNumber = 1;
		int consecutiveDayNumber = 1;
		boolean prevWeekExist = false;
		int firstDataEntryDay = -1;
		
		BigDecimal weeklyBumpGross = BigDecimal.ZERO;
		
		List<CrewTimecardDayDto> timecardDayList = tch.getTimecardDayList();
		
		// Fetch week time card data
		// find first day with data
		for (CrewTimecardDayDto tcd : timecardDayList) {
			firstDataEntryDay++;
			if (StringUtils.isNotBlank(tcd.getWorkStatus())) {
				break; 
			}
		}
		
		// Every week is fresh week. no need to verify previous data. Reset day number and consecutive day number
		if (htgDetails.getIsConsecutiveDayFromPreviousWeek() == 0) {
			dayNumber = 1;
			consecutiveDayNumber = 1;
		} else {
			// find the proper day number and consecutive day number
		}
				
				
				
		Integer producerStartOfWeekDayNumber = null;
		Calendar c = Calendar.getInstance();
		
		if (StringUtils.isNotBlank(tch.getStartOfProducersWeek()) && tch.getIsOnProducerWeek() == 1) {
				c.setTime(DateUtil.parseDate(tch.getStartOfProducersWeek()));
				producerStartOfWeekDayNumber = c.get(Calendar.DAY_OF_WEEK);
		}
		boolean isProdStartWeekApplied = false;		
		String producerStartOfWeek = tch.getStartOfProducersWeek();
				
				
		CrewTimecardDayDto tcd = timecardDayList.get(firstDataEntryDay);
				
		// Check whether first day of work week is on producer start of week
		if (producerStartOfWeekDayNumber != null) {
			c.setTime(DateUtil.parseDate(tcd.getGridDate()));
			// Reset dates if they are on producer start of week
			if (producerStartOfWeekDayNumber == c.get(Calendar.DAY_OF_WEEK)) {
				tcd.setGridConsecutiveDay(1);
				tcd.setGridDayNumber(1);
				isProdStartWeekApplied = true;
			}
		}
		
		// if producer start of week not applied. Determine start of week
		if (!isProdStartWeekApplied) { 
			determineStartOfWeek(tch, htgDetails, firstDataEntryDay);
		}
		
		
		dayNumber = tcd.getGridDayNumber();
		consecutiveDayNumber = tcd.getGridConsecutiveDay();
				
		// Iterate all day data
		// Determine day numbering
		for (int i = 0; i < 7; i++) {
			tcd = timecardDayList.get(i);
			c.setTime(DateUtil.parseDate(tcd.getGridDate()));
			
			if (dayNumber >= 7 || (producerStartOfWeekDayNumber != null && producerStartOfWeekDayNumber == c.get(Calendar.DAY_OF_WEEK))) {
				dayNumber = 1;
				consecutiveDayNumber = 1;
			}

			if (StringUtils.isNotBlank(tcd.getWorkStatus()) || "Work".equalsIgnoreCase(tcd.getWorkStatus())) {
				tcd.setGridDayNumber(dayNumber++);
				tcd.setGridConsecutiveDay(consecutiveDayNumber++);
			} else {
				// If there is no work status, check for CD rule whether to count towards work, consecutive or idle days
				getConsecutiveDayRuleDetails(tch, htgDetails, firstDataEntryDay, consecutiveDayNumber, dayNumber, i);
			}
			
			if ("WORK".equalsIgnoreCase(tcd.getWorkStatus()) || "HOA".equalsIgnoreCase(tcd.getWorkStatus())) {
				htgDetails.setNumberOfDaysWorked(htgDetails.getNumberOfDaysWorked() + 1);
			}
		}
				
		// Iterate each day and get rule associated
		for (int i = 0; i < 7; i++) {
			tcd = timecardDayList.get(i);
			// TODO: Please revisit # 6734 - 6861
			//Non-Blank Work Status or Hours entered 
			if (StringUtils.isNotBlank(tcd.getWorkStatus()) || tcd.getTimeIn().compareTo(ZERO) > 0 || tcd.getTimeOut().compareTo(ZERO) > 0) {
				// Get previous timecard gross id;
			}
			
			
			// Only process if some form of time to calculate, e.g. Work, Holiday, Travel, Idle, or entered hours (work)
			if (StringUtils.isNotBlank(tcd.getWorkStatus()) || tcd.getTimeIn().compareTo(ZERO) > 0 || tcd.getTimeOut().compareTo(ZERO) > 0 
					|| (tcd.getIsHoliday() == 1 && tcd.getCdRule() != null && "NONE".equalsIgnoreCase(tcd.getCdRule().getPayCode()))) {
			
				// Load minimum Call set up
				htgDetails.getMinCallMap().put(tcd.getGridDate(), getMinCallHours(tch, htgDetails, tcd));
				
				// Load MP rule
				htgDetails.getMpRules().put(tcd.getGridDate(), loadMpRuleDetails(tch, htgDetails, tcd));
				
				// Load NP rule
				if (("WORK".equalsIgnoreCase(tcd.getWorkStatus()) || "HOA".equalsIgnoreCase(tcd.getWorkStatus()))
						&& (tcd.getTimeIn().compareTo(ZERO) > 0 || tcd.getTimeOut().compareTo(ZERO) > 0)) {
					htgDetails.getNpRules().put(tcd.getGridDate(), loadNpRuleDetails(tch, htgDetails, tcd));
				}
				
				// Load RV Rule
				// htgDetails.getRvRules().put(crewTimecardDayDto.getGridDate(), loadRvRuleDetails(tch, htgDetails, crewTimecardDayDto));
				
				// Load COD Rule
				htgDetails.getCodRules().put(tcd.getGridDate(), loadCodRuleDetails(tch, htgDetails, tcd, true, i));
				
				// TODO: Line #7052 - Add logic of pay additional day
				
				// Check for Pay PROD Fee
				if (htgDetails.getIsPayProdFee() == 1) {
					checkForProdFee(tch, htgDetails, tcd);
				} else {
					tcd.setIsPayProdFee(0);
				}
				
				// Load OT Rule
				htgDetails.getOtRules().put(tcd.getGridDate(), loadOtRule(tch, htgDetails, tcd));
			}
			
			if ("W".equals(tch.getRateUnit())) {
				//Bumps for Weekly pay has to be "averaged" across week
				for (CrewTimecardDayDto crewTimecardDayDto : timecardDayList) {
					weeklyBumpGross = weeklyBumpGross.add(crewTimecardDayDto.getBump());
				}
			}
		}
		
		BigDecimal hours = tch.getGuaranteeHours();
		
		if (hours.compareTo(BigDecimal.ZERO) == 0) {
			//Assume 40 hours per week
			hours = new BigDecimal("40");
		}
		
		if (weeklyBumpGross.compareTo(BigDecimal.ZERO) != 0) {
			htgDetails.setHourlyBumpRate(weeklyBumpGross.divide(hours, 6, RoundingMode.HALF_UP));
		} else {
			htgDetails.setHourlyBumpRate(BigDecimal.ZERO);
		}
		
		//Need to Pro-rate Weekly Guarantee and "1.5X After" hours
		
		

		//Start of Weekly Calculation - "For" Loop
		for (CrewTimecardDayDto timecardDay : timecardDayList) {
			try {
				
				if (StringUtils.isNotBlank(timecardDay.getWorkStatus())) {
					htgService.applyHtgRules(timecardDay, htgDetails, htgDetails.getOtRules().get(timecardDay.getGridDate()), 
							htgDetails.getMpRules().get(timecardDay.getGridDate()), htgDetails.getNpRules().get(timecardDay.getGridDate()), htgDetails.getCodRules().get(timecardDay.getGridDate()));
				}
			} catch(Exception e) {
				e.printStackTrace();
			}
		}
		// Load OT Multiplier
				
		// Iterate each day and apply HTG Rule
		// Get information about previous time card for weekly OT & CD Rule
		
		// Iterate throw each day 
		
		// Check for Invalid OT rule if scale rate is specified
		
		// Check against minimum wages 
		
		// Check against scale rate for Unions
		
		// Load OT rule for
		
		// CAll HTG Service
		
		
		// Check RV for all Days
		
		// Check for rest violation rule
		
		
	}
	
	private HtgOtRule loadOtRule(CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails, CrewTimecardDayDto tcd) {
		
		HtgOtRule otRule = new HtgOtRule();
		String dayType = "";
		String detailDayType = "5";
		if (tcd.getGridConsecutiveDay() == 6) {
			detailDayType = "6";
		} else if (tcd.getGridConsecutiveDay() == 7) {
			detailDayType = "7";
		}
		dayType = tcd.getWorkStatus().toUpperCase();
		if (!("WORK".equals(dayType) || "IDLE".equals(dayType))) {
			if ("HOL".equals(dayType) || "HOLNOPAY".equals(dayType) || "HOLPAY".equals(dayType)) {
				dayType = "HOL";
			}
			
			if (tcd.getTimeIn().compareTo(ZERO) == 0 && tcd.getTimeOut().compareTo(ZERO) == 0) {
				if (tcd.getIsHoliday() == 1) {
					dayType = "HOL";
				} else {
					dayType = "DOWN";
				}
				
			}
		}
		
		String dayOfWeek = "";
		
		if (tcd.getIsHoliday() == 1) {
			dayOfWeek = "H";
			detailDayType = "H";
		} else {
			Calendar cal = Calendar.getInstance();
			try {
				cal.setTime(DateUtil.parseDate(tcd.getGridDate()));
			} catch (ParseException e) {
				e.printStackTrace();
			}
			dayOfWeek = "" + cal.get(Calendar.DAY_OF_WEEK);
		}
		
		Map<String, Object> params = new HashMap<String, Object>();
		
		params.put("dayType", dayType);
		params.put("detailDayType", detailDayType);
		params.put("dayNumber", tcd.getGridConsecutiveDay());
		params.put("dayOfWeek", dayOfWeek);
		params.put("contractId", tch.getContractId());
		params.put("unionId", tch.getUnionId());
		params.put("unionContractId", tch.getContractUnionId());
		params.put("scheduleId", tch.getScheduleId());
		
		if (tcd.getContractUnionScheduleOccupationId() > 0) {
			params.put("scheduleOccupationId", tcd.getContractUnionScheduleOccupationId());
		} else {
			params.put("scheduleOccupationId", tch.getContractUnionScheduleOccupationId());
		}
		
		// params.put("unionJurisdictionId", crewTimecardDto.getHireLocationId());
		// params.put("contractType", crewTimecardDto.getContractType());
		params.put("projectCategoryId", 0);
		params.put("projectSpecialRuleId", 0);
		params.put("workZone", tcd.getWorkZone());
		
		params.put("numberOfDaysWorked", htgDetails.getNumberOfDaysWorked());
		
		
		if (tcd.getIsProduction() == 1) {
			params.put("prod", "ON");
		} else {
			params.put("prod", "OFF");
		}
		
		params.put("budgetId", 0);
		params.put("effectiveDate", tcd.getGridDate());
		params.put("holidayName", tcd.getHolidayName());
		params.put("workStatusDesc", tcd.getWorkStatusDescription());
		
		if (StringUtils.isNotBlank(tcd.getWorkState())) {
			params.put("workState", tcd.getWorkState());
		} else {
			params.put("workState", tch.getWorkState());
		}
		
		otRule = htgCalculationDao.getOtRule(params);
		
		if (otRule != null) {
			otRule.setOtRuleMultiplierDetailList(htgCalculationDao.getOtRuleMultiplier(otRule.getOtRuleDetailId()));
		} else {
			// Throw Error message
		}
		return otRule;
	}
	
	private void checkForProdFee(CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails, CrewTimecardDayDto tcd) {
		String dayOfWeek = "";
		
		if (tcd.getIsHoliday() == 1) {
			dayOfWeek = "H";
		} else {
			Calendar cal = Calendar.getInstance();
			try {
				cal.setTime(DateUtil.parseDate(tcd.getGridDate()));
			} catch (ParseException e) {
				e.printStackTrace();
			}
			int intDOW = cal.get(Calendar.DAY_OF_WEEK);
			if (intDOW == 1 || intDOW == 7) {
				dayOfWeek = "" + intDOW;
			}
		}
		
		Map<String, Object> params = new HashMap<String, Object>();
		
		params.put("dayNumber", tcd.getGridConsecutiveDay());
		params.put("dayOfWeek", dayOfWeek);
		params.put("contractId", tch.getContractId());
		params.put("unionId", tch.getUnionId());
		params.put("unionContractId", tch.getContractUnionId());
		params.put("scheduleId", tch.getScheduleId());
		
		if (tcd.getContractUnionScheduleOccupationId() > 0) {
			params.put("scheduleOccupationId", tcd.getContractUnionScheduleOccupationId());
		} else {
			params.put("scheduleOccupationId", tch.getContractUnionScheduleOccupationId());
		}
		
		// params.put("unionJurisdictionId", crewTimecardDto.getHireLocationId());
		// params.put("contractType", crewTimecardDto.getContractType());
		params.put("projectCategoryId", 0);
		params.put("projectSpecialRuleId", 0);
		params.put("workZone", tcd.getWorkZone());
		
		params.put("workStatusDesc", tcd.getWorkStatusDescription());
		params.put("workStatus", tcd.getWorkStatus());
		
		if (tcd.getIsProduction() == 1) {
			params.put("prod", "ON");
		} else {
			params.put("prod", "OFF");
		}
		params.put("budgetId", 0);
		
		Integer isPayProdFee = htgCalculationDao.verifyProdFee(params);
		
		if (isPayProdFee != null) {
			tcd.setIsPayProdFee(isPayProdFee);
		} else {
			tcd.setIsPayProdFee(0);
		}
	}
	
	private HtgCodRule loadCodRuleDetails(CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails, CrewTimecardDayDto tcd, boolean isCurrentDay, int currentIndex) {
		String dayOfWeek = "";
		
		String workStatus = tcd.getWorkStatus();
		String workStatusDesc = tcd.getWorkStatusDescription();
		
		if (tcd.getIsHoliday() == 1) {
			if (isCurrentDay) {
				//Current day is Holiday
				dayOfWeek = "H";
			} else {
				//This Day is Prior to a Holiday
				dayOfWeek = "DPH";
				
				workStatus = tch.getTimecardDayList().get(currentIndex + 1).getWorkStatus();
				workStatusDesc = tch.getTimecardDayList().get(currentIndex + 1).getWorkStatusDescription();
			}
			
		} else {
			Calendar cal = Calendar.getInstance();
			try {
				cal.setTime(DateUtil.parseDate(tcd.getGridDate()));
			} catch (ParseException e) {
				e.printStackTrace();
			}
			int intDOW = cal.get(Calendar.DAY_OF_WEEK);
			if (intDOW == 1 || intDOW >= 5) {
				dayOfWeek = "" + intDOW;
			}
		}
		
		Map<String, Object> params = new HashMap<String, Object>();
		
		params.put("dayNumber", tcd.getGridConsecutiveDay());
		params.put("dayOfWeek", dayOfWeek);
		params.put("contractId", tch.getContractId());
		params.put("unionId", tch.getUnionId());
		params.put("unionContractId", tch.getContractUnionId());
		params.put("scheduleId", tch.getScheduleId());
		
		if (tcd.getContractUnionScheduleOccupationId() > 0) {
			params.put("scheduleOccupationId", tcd.getContractUnionScheduleOccupationId());
		} else {
			params.put("scheduleOccupationId", tch.getContractUnionScheduleOccupationId());
		}
		
		// params.put("unionJurisdictionId", crewTimecardDto.getHireLocationId());
		// params.put("contractType", crewTimecardDto.getContractType());
		params.put("projectCategoryId", 0);
		params.put("projectSpecialRuleId", 0);
		params.put("workZone", tcd.getWorkZone());
		
		params.put("workStatusDesc", workStatusDesc);
		params.put("workStatus", workStatus);
		
		if (tcd.getIsProduction() == 1) {
			params.put("prod", "ON");
		} else {
			params.put("prod", "OFF");
		}
		
		params.put("budgetId", 0);
		params.put("effectiveDate", tcd.getGridDate());
		
		return htgCalculationDao.getCodRule(params);
	}
	
	private HtgRvRule loadRvRuleDetails(CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails, CrewTimecardDayDto tcd) {
		HtgRvRule rvRule = new HtgRvRule();
		
		return rvRule;
	}
	
	private HtgNpRule loadNpRuleDetails(CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails, CrewTimecardDayDto tcd) {
		Map<String, Object> params = new HashMap<String, Object>();
		
		params.put("contractId", tch.getContractId());
		params.put("unionId", tch.getUnionId());
		params.put("unionContractId", tch.getContractUnionId());
		params.put("scheduleId", tch.getScheduleId());
		
		if (tcd.getContractUnionScheduleOccupationId() > 0) {
			params.put("scheduleOccupationId", tcd.getContractUnionScheduleOccupationId());
		} else {
			params.put("scheduleOccupationId", tch.getContractUnionScheduleOccupationId());
		}
		
		params.put("unionJurisdictionId", tch.getHireLocationId());
		params.put("contractType", tch.getContractType());
		params.put("projectCategoryId", htgDetails.getProjectCategory());
		params.put("projectSpecialRuleId", htgDetails.getProjectSpecialRule());
		params.put("workZone", tcd.getWorkZone());
		
		params.put("numberOfDaysWorked", htgDetails.getNumberOfDaysWorked());
		
		if (tcd.getIsProduction() == 1) {
			params.put("prod", "ON");
		} else {
			params.put("prod", "OFF");
		}
		
		if (StringUtils.isNotBlank(tcd.getWorkState())) {
			params.put("workState", tcd.getWorkState());
		} else {
			params.put("workState", tch.getWorkState());
		}
		
		params.put("budgetId", htgDetails.getBudget());
		params.put("effectiveDate", tcd.getGridDate());
		
		HtgNpRule npRule = htgCalculationDao.getNpRule(params);
		
		if (npRule != null) {
			npRule.setNpRuleDetailList(htgCalculationDao.getNpRuleDetails(npRule.getNightPremiumId()));
		}
		return npRule;
	}
	
	
	private HtgMpRule loadMpRuleDetails(CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails, CrewTimecardDayDto tcd) {
		HtgMpRule mpRule = new HtgMpRule();
		
		Map<String, Object> params = new HashMap<String, Object>();
		
		params.put("contractId", tch.getContractId());
		params.put("unionId", tch.getUnionId());
		params.put("unionContractId", tch.getContractUnionId());
		params.put("scheduleId", tch.getScheduleId());
		
		if (tcd.getContractUnionScheduleOccupationId() > 0) {
			params.put("scheduleOccupationId", tcd.getContractUnionScheduleOccupationId());
		} else {
			params.put("scheduleOccupationId", tch.getContractUnionScheduleOccupationId());
		}
		
		params.put("unionJurisdictionId", tch.getHireLocationId());
		params.put("contractType", tch.getContractType());
		params.put("projectCategoryId", htgDetails.getProjectCategory());
		params.put("projectSpecialRuleId", htgDetails.getProjectSpecialRule());
		params.put("workZone", tcd.getWorkZone());
		
		params.put("numberOfDaysWorked", htgDetails.getNumberOfDaysWorked());
		
		if (tcd.getIsProduction() == 1) {
			params.put("prod", "ON");
		} else {
			params.put("prod", "OFF");
		}
		
		if (StringUtils.isNotBlank(tcd.getWorkState())) {
			params.put("workState", tcd.getWorkState());
		} else {
			params.put("workState", tch.getWorkState());
		}
		
		params.put("budgetId", htgDetails.getBudget());
		params.put("effectiveDate", tcd.getGridDate());
		mpRule = htgCalculationDao.getMpRule(params);
		
		if (mpRule != null) {
			List<HtgMpRuleDetail> mealDetailList = htgCalculationDao.getMpRuleDetails(mpRule.getMpRuleDetailId());
			
			// Iterate each MP rule detail assign it to the MP Rule Intervals
			if (mealDetailList != null && !mealDetailList.isEmpty()) {
				
				for (HtgMpRuleDetail htgMpRuleDetail : mealDetailList) {
					HtgMpRuleDetailIntervals interval = new HtgMpRuleDetailIntervals();
					
					List<HtgMpRuleDetailIntervals> intervalList = new ArrayList<HtgMpRuleDetailIntervals>();
					
					interval.setIntervalAmount(htgMpRuleDetail.getInterval1Amount());
					interval.setIntervalCode(htgMpRuleDetail.getInterval1Code());
					interval.setIsPayHour(htgMpRuleDetail.getIsPayHour1());
					intervalList.add(interval);
					
					if (StringUtils.isNotBlank(htgMpRuleDetail.getInterval2Code())) {
						interval = new HtgMpRuleDetailIntervals();
						interval.setIntervalAmount(htgMpRuleDetail.getInterval2Amount());
						interval.setIntervalCode(htgMpRuleDetail.getInterval2Code());
						interval.setIsPayHour(htgMpRuleDetail.getIsPayHour2());
						intervalList.add(interval);
						
						if (StringUtils.isNotBlank(htgMpRuleDetail.getInterval3Code())) {
							interval = new HtgMpRuleDetailIntervals();
							interval.setIntervalAmount(htgMpRuleDetail.getInterval3Amount());
							interval.setIntervalCode(htgMpRuleDetail.getInterval3Code());
							interval.setIsPayHour(htgMpRuleDetail.getIsPayHour3());
							intervalList.add(interval);
							
							if (StringUtils.isNotBlank(htgMpRuleDetail.getInterval4Code())) {
								interval = new HtgMpRuleDetailIntervals();
								interval.setIntervalAmount(htgMpRuleDetail.getInterval4Amount());
								interval.setIntervalCode(htgMpRuleDetail.getInterval4Code());
								interval.setIsPayHour(htgMpRuleDetail.getIsPayHour4());
								intervalList.add(interval);
								
								if (StringUtils.isNotBlank(htgMpRuleDetail.getInterval5Code())) {
									interval = new HtgMpRuleDetailIntervals();
									interval.setIntervalAmount(htgMpRuleDetail.getInterval5Amount());
									interval.setIntervalCode(htgMpRuleDetail.getInterval5Code());
									interval.setIsPayHour(htgMpRuleDetail.getIsPayHour5());
									intervalList.add(interval);
								}
							}
						}
					}
					htgMpRuleDetail.setIntervalList(intervalList);
				}
			}
			mpRule.setMealDetailList(mealDetailList);
		}
		return mpRule;
	}
	
	
	
	// Gets minimum call set up for the day
	private HtgMinCallDto getMinCallHours(CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails, CrewTimecardDayDto tcd) {
		String dayType = "";
		dayType = tcd.getWorkStatus().toUpperCase();
		if (!("WORK".equals(dayType) || "IDLE".equals(dayType))) {
			if ("HOL".equals(dayType) || "HOLNOPAY".equals(dayType) || "HOLPAY".equals(dayType)) {
				dayType = "HOL";
			}
			
			if (tcd.getTimeIn().compareTo(ZERO) == 0 && tcd.getTimeOut().compareTo(ZERO) == 0) {
				if (tcd.getIsHoliday() == 1) {
					dayType = "HOL";
				} else {
					dayType = "DOWN";
				}
				
			}
		}
		
		String dayNumber = getDayNumberForMinCall(tch, htgDetails, tcd.getGridConsecutiveDay());
		String dayOfWeek = "";
		
		if (tcd.getIsHoliday() == 1) {
			dayOfWeek = "H";
		} else {
			Calendar cal = Calendar.getInstance();
			try {
				cal.setTime(DateUtil.parseDate(tcd.getGridDate()));
			} catch (ParseException e) {
				e.printStackTrace();
			}
			int intDOW = cal.get(Calendar.DAY_OF_WEEK);
			if (intDOW == 1 || intDOW == 7) {
				dayOfWeek = "" + intDOW;
			}
		}
		
		Map<String, Object> params = new HashMap<String, Object>();
		
		params.put("dayType", dayType);
		params.put("dayNumber", dayNumber);
		params.put("dayOfWeek", dayOfWeek);
		params.put("contractId", tch.getContractId());
		params.put("unionId", tch.getUnionId());
		params.put("unionContractId", tch.getContractUnionId());
		params.put("scheduleId", tch.getScheduleId());
		
		if (tcd.getContractUnionScheduleOccupationId() > 0) {
			params.put("scheduleOccupationId", tcd.getContractUnionScheduleOccupationId());
		} else {
			params.put("scheduleOccupationId", tch.getContractUnionScheduleOccupationId());
		}
		
		// params.put("unionJurisdictionId", crewTimecardDto.getHireLocationId());
		// params.put("contractType", crewTimecardDto.getContractType());
		params.put("projectCategoryId", 0);
		params.put("projectSpecialRuleId", 0);
		params.put("workZone", tcd.getWorkZone());
		
		params.put("numberOfDaysWorked", htgDetails.getNumberOfDaysWorked());
		
		if (tcd.getIsProduction() == 1) {
			params.put("prod", "ON");
		} else {
			params.put("prod", "OFF");
		}
		
		params.put("budgetId", 0);
		params.put("effectiveDate", tcd.getGridDate());
		
		return htgCalculationDao.getMinimumCallSetup(params);
	}
	
	private void getConsecutiveDayRuleDetails(CrewTimecardHeaderDto crewTimecardDto, CrewTimeCardHtgDetails htgDetails, int firstDataEntryDay, int consecutiveDayNumber, int gridDayNumber, int i) throws ParseException {
		CrewTimecardDayDto tcd = crewTimecardDto.getTimecardDayList().get(i);
		String workStatus = tcd.getWorkStatus();
		
		if (StringUtils.isNotBlank(workStatus)) {
			workStatus = workStatus.toUpperCase();
		}
		
		if ((StringUtils.isBlank(workStatus) 
				|| "HOL".equalsIgnoreCase(workStatus) 
				|| "HOLNOPAY".equalsIgnoreCase(workStatus) 
				|| "HOLPAY".equalsIgnoreCase(workStatus))
				&& tcd.getTimeIn().compareTo(ZERO) == 0
				&& tcd.getTimeOut().compareTo(ZERO) == 0) {
			if (tcd.getIsHoliday() == 1 && StringUtils.isBlank(workStatus)) {
				workStatus = "HOL";
			} else {
				workStatus = "DOWN";
			}
		} 
		
		String dayNumber = getDayNumber(crewTimecardDto, htgDetails, i, consecutiveDayNumber, gridDayNumber, firstDataEntryDay == i ? 1: 0);
		String dayOfWeek = "";
		
		if (tcd.getIsHoliday() == 1) {
			dayOfWeek = "H";
		} else {
				Calendar cal = Calendar.getInstance();
				try {
					cal.setTime(DateUtil.parseDate(tcd.getGridDate()));
				} catch (ParseException e) {
					e.printStackTrace();
				}
				int intDOW = cal.get(Calendar.DAY_OF_WEEK);
				if (intDOW == 1 || intDOW == 7) {
					dayOfWeek = "" + intDOW;
				}
		}
		
		if ("DOWN".equalsIgnoreCase(workStatus) && htgDetails.getIsFirstWeek() == 1 && firstDataEntryDay == -1) {
			//Ignore "Down" days in first week until something entered
			// htgDetails.setIdleDays(htgDetails.getIdleDays() + 1);
			// htgDetails.setConsecutiveIdleDays(htgDetails.getConsecutiveIdleDays() + 1);
			return;
		} else {
			//Read CD Rule
			
			HtgCdRule cdRule = getCdRule(crewTimecardDto, htgDetails, tcd, workStatus, i, consecutiveDayNumber, gridDayNumber, dayNumber, dayOfWeek);
			
			// TODO: Analyse logic #570
			
/*			if (htgDetails.getFirstDayToCount() == i) {
				if (htgDetails.getIsConsecutiveDayFromPreviousWeek() == 0 && cdRule.getIsCountsToConsec() == 0 && (consecutiveDayNumber == 1 || (consecutiveDayNumber > 1 && (i== 0 && firstDataEntryDay == -1)))) {
					consecutiveDayNumber--;
				}
			} else {
				
				if (cdRule.getIsCountsToConsec() == 1) {
					consecutiveDayNumber++;
				}
			}*/
			
			
			if (cdRule.getIsCountsToConsec() == 1) {
				consecutiveDayNumber++;
			}
			
			if (cdRule.getIsCountsToWorkWeek() == 1) {
				gridDayNumber++;
			}
			
			if (cdRule.getIsCountsToConsecIdle() == 1) {
				htgDetails.setConsecutiveIdleDays(htgDetails.getConsecutiveIdleDays()  + 1);
			}
			
			// If Down/Idle and contract has set up to break work week for any Idle days  or CD rule has set up to break week for 2 idle days 
			if (("DOWN".equalsIgnoreCase(workStatus) || "Idle".equalsIgnoreCase(workStatus)) 
					&& (htgDetails.getIsOneIdleDayBreakWeek() == 1 || (htgDetails.getIsPreviousDayIdle() == 1 && cdRule.getIsAnyIdleDayBreakWeek() == 1))) {
				consecutiveDayNumber = 1;
				gridDayNumber = 1;
			}
			
			tcd.setGridConsecutiveDay(consecutiveDayNumber);
			tcd.setGridDayNumber(gridDayNumber);
		}
		
	}
	
	public HtgCdRule getCdRule(CrewTimecardHeaderDto crewTimecardDto, CrewTimeCardHtgDetails htgDetails, CrewTimecardDayDto tcd, String type, 
			int i, int consecutiveDayNumber, int gridDayNumber, String dayNumber, String dayOfWeek) throws ParseException {
		
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("unWorkedDayType", type);
		params.put("workStatusDesc", tcd.getWorkStatusDescription());
		params.put("dayNumber", dayNumber);
		params.put("dayOfWeek", dayOfWeek);
		
		Calendar cal = Calendar.getInstance();
		cal.setTime(DateUtil.parseDate(tcd.getGridDate()));
		int day = cal.get(Calendar.DAY_OF_WEEK);
		
		String dayType = "";
		
		if (htgDetails.getFirstDayToCount() == i) {
			if (htgDetails.getIsFirstWeek() == 1) {
				dayType = "1";
			} else {
				dayType = "2";
			}
		} else {
			if (day == 1 && !"WORK".equalsIgnoreCase(tcd.getWorkStatus())) {
				dayType = "4";
			} else {
				dayType = "3";
			}
		}
		
		params.put("dayType", dayType);
		
		params.put("contractId", crewTimecardDto.getContractId());
		params.put("unionId", crewTimecardDto.getUnionId());
		params.put("unionContractId", crewTimecardDto.getContractUnionId());
		params.put("scheduleId", crewTimecardDto.getScheduleId());
		
		if (tcd.getContractUnionScheduleOccupationId() > 0) {
			params.put("scheduleOccupationId", tcd.getContractUnionScheduleOccupationId());
		} else {
			params.put("scheduleOccupationId", crewTimecardDto.getContractUnionScheduleOccupationId());
		}
		
		// params.put("unionJurisdictionId", crewTimecardDto.getHireLocationId());
		// params.put("contractType", crewTimecardDto.getContractType());
		params.put("projectCategory", htgDetails.getProjectCategory());
		params.put("projectSpecialRule", htgDetails.getProjectSpecialRule());
		params.put("workZone", tcd.getWorkZone());
		
		if (tcd.getIsProduction() == 1) {
			params.put("prod", "ON");
		} else {
			params.put("prod", "OFF");
		}
		
		params.put("budget", htgDetails.getBudget());
		params.put("effectiveDate", tcd.getGridDate());
		
		HtgCdRule cdRule = htgCalculationDao.getCdRule(params);
		
		if (cdRule != null) {
			tcd.setCdRuleId(cdRule.getCdRuleId());
			tcd.setCdRuleName(cdRule.getRuleName());
			
			//Reset First Data Entry Day subscript for unpaid Holiday
		} else {
			cdRule = new HtgCdRule();
			cdRule.setPensionCode("None");
			cdRule.setRuleName("None");
			
			cdRule.setIsCountsToConsecIdle(1);
			cdRule.setIsCountsToConsec(0);
			cdRule.setIsAnyIdleDayBreakWeek(0);
			
			if (i > 0 & tcd.getGridDayNumber() > 0) {
				cdRule.setIsCountsToWorkWeek(1);
			} else {
				cdRule.setIsCountsToWorkWeek(0);
			}
			
			tcd.setPensionHours(ZERO);
			tcd.setCdRuleName("None");
		}
		
		return cdRule;
	}
	
	public String getDayNumber(CrewTimecardHeaderDto crewTimecardDto, CrewTimeCardHtgDetails htgDetails, int i, int consecutiveDayNumber, int gridDayNumber, int incr) {

		String dayNumber = ""; 
		
		if ((consecutiveDayNumber + incr > 7) || (gridDayNumber + incr > 7)) {
			dayNumber = "5";
		}
		else {
			if (consecutiveDayNumber + incr <= 5) {
				dayNumber = "5";
			}
			else {
				dayNumber = ""  + (consecutiveDayNumber + incr);
			}
		}
		return dayNumber;
	}
	
	
	public String getDayNumberForMinCall(CrewTimecardHeaderDto crewTimecardDto, CrewTimeCardHtgDetails htgDetails, int gridDayNumber) {

		String dayNumber = ""; 
		
		if (gridDayNumber > 7) {
			dayNumber = "5";
		}
		else {
			if (gridDayNumber <= 5) {
				dayNumber = "5";
			}
			else {
				dayNumber = ""  + (gridDayNumber);
			}
		}
		return dayNumber;
	}
	
	private void determineStartOfWeek(CrewTimecardHeaderDto crewTimecardDto, CrewTimeCardHtgDetails htgDetails, int dayInd) {
		// Get previous time cards gross amount
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("timecardHeaderId", crewTimecardDto.getTimecardHeaderId());
		params.put("projectEmployeeId", crewTimecardDto.getProjectEmployeeId());
		params.put("startOfWeek", crewTimecardDto.getTimecardDayList().get(dayInd).getGridDate());
		
		BigDecimal previousTimecardGross =  htgCalculationDao.getPreviousTimecardGross(params);
		htgDetails.setPreviousGross(previousTimecardGross);
		
		if (htgDetails.getPreviousGross().compareTo(ZERO) > 0) {
			htgDetails.setIsFirstWeek(0);
			htgDetails.setIsPreviousDayIdle(0);
		} else {
			htgDetails.setIsFirstWeek(1);
			htgDetails.setIsPreviousDayIdle(1);
		}
		
		params.put("startOfWeek2", "2014-01-01");
		params.put("effectiveDate", crewTimecardDto.getTimecardDayList().get(dayInd).getGridDate());
		
		List<HtgPreviousTcDayDetails> previousTimecardDetails = htgCalculationDao.getPreviousTimecardDetails(params);
		
		CrewTimecardDayDto tcd = crewTimecardDto.getTimecardDayList().get(dayInd);
		
		// htgCalculationSqlMap -> getPreviousTimecardDayDetails
		// TODO : Check max prior days
		// No previous days time cards or previous day is idle and contract schedule set up has one idle day to break to week 
		if (previousTimecardDetails == null || previousTimecardDetails.isEmpty() || (htgDetails.getIsOneIdleDayBreakWeek() == 1 && previousTimecardDetails.get(0).getDayGap() < -1)) {
			htgDetails.setPrevDistantDays(0);
			htgDetails.setIsPreviousDayIdle(1);
			
			// Clear day number and consecutive day counter
			for (int i = 0; i < 7; i++) {
				CrewTimecardDayDto t = crewTimecardDto.getTimecardDayList().get(i);
				t.setGridDayNumber(0);
				t.setGridConsecutiveDay(0);
			}
			
			tcd.setGridDayNumber(1);
			tcd.setGridConsecutiveDay(1);
		} else {
			// There are overlapping time cards
			
			htgDetails.setConsecutiveIdleDays(0);
			
			HtgPreviousTcDayDetails prevTcd = previousTimecardDetails.get(0);
			
			htgDetails.setConsecutiveIdleDays(prevTcd.getDayGap() * -1);
			htgDetails.setIdleDays(prevTcd.getDayGap() * -1);
			
			
			// Idle Day counts across TCs
			
			if (prevTcd.getDayGap() == -1) {
				// No Gap between days
				tcd.setGridDayNumber(prevTcd.getWorkDayNum() + 1);
				tcd.setGridConsecutiveDay(prevTcd.getConsecutiveDayNum() + 1);
			} else if (prevTcd.getDayGap() == -2) {
				// One Day Gap  
				tcd.setGridDayNumber(prevTcd.getWorkDayNum() + 2);
				tcd.setGridConsecutiveDay(prevTcd.getConsecutiveDayNum() + 2);
			} else if (prevTcd.getDayGap() == -3) {
				// Two day gap
				tcd.setGridDayNumber(1);
				tcd.setGridConsecutiveDay(1);
			}
		}
	}
	
	private void checkForRestViolations(CrewTimeCardHtgDetails crewTimeCardHtgDetails, TimecardDayDto tcd, HtgRvRule rvRule, HtgOtRule otRule, BigDecimal prevTimeout) {
		
		// Check RV rule only when user enter the time and work status - should be work/hoa
		if (tcd.getTimeOut().compareTo(ZERO) != 0 && (TC_STATUS_HOA.equalsIgnoreCase(tcd.getWorkStatus()) || TC_STATUS_WORK.equalsIgnoreCase(tcd.getWorkStatus()))) {
			BigDecimal prevTimeOut = crewTimeCardHtgDetails.getPreviousDayTimeOut();
			BigDecimal inTime = tcd.getTimeIn();
			BigDecimal restTime = HOURS_24.subtract(prevTimeout);   // 24 - prev time out + today's in time =>  rest time
			
			BigDecimal prevMultiplier = crewTimeCardHtgDetails.getPreviousDayMultiplier();
			
			String ruleDurationDaily = ""; 
			String rulePaymentDaily = ""; 
			
			BigDecimal additionalGross = ZERO;
			BigDecimal invadedGross = ZERO;
			

			if ((rvRule.getIsPortalToPortal() == 1 || rvRule.getIsIncludeTravelAm() == 1)) {
				if (tcd.getTravelToLeave().compareTo(ZERO) > 0) {
					inTime = tcd.getTravelToLeave();
				} else if (tcd.getSagMakeUpWardToIn().compareTo(ZERO) > 0) {
					inTime = tcd.getSagMakeUpWardToIn();
				}
			}
			
			//Make any AM/PM adjustments. This is used on some of the DGA contracts
			if (rvRule.getPmAdjustmentHours().compareTo(ZERO) > 0) {
				restTime = restTime.add(rvRule.getPmAdjustmentHours()); 
				prevTimeOut = restTime;
			}
			
			if (rvRule.getAmAdjustmentHours().compareTo(ZERO) > 0) {
				inTime = inTime.subtract(rvRule.getAmAdjustmentHours()); 
			}
			
			
			//prevTimeOut = prevTimeOut.add(rvRule.get)
	
			// total rest time >= RV rules rest time
			restTime = restTime.add(inTime);
			if (restTime.compareTo(rvRule.getDailyBand1()) >= 0) {
				return;
			}
			
			// calculate RV 
			
			BigDecimal invadedHours = rvRule.getDailyBand1().subtract(restTime);
			
			if (restTime.compareTo(rvRule.getDailyBand3()) < 0) {
				ruleDurationDaily = rvRule.getDurationDaily3();
				rulePaymentDaily = rvRule.getPaymentDaily3();
			} else if (restTime.compareTo(rvRule.getDailyBand2()) < 0) {
				ruleDurationDaily = rvRule.getDurationDaily2();
				rulePaymentDaily = rvRule.getPaymentDaily2();
			} else {
				ruleDurationDaily = rvRule.getDurationDaily1();
				rulePaymentDaily = rvRule.getPaymentDaily1();
			}
				
			// If rule says no penalty
			if ("NONE".equalsIgnoreCase(ruleDurationDaily) || "N/A".equalsIgnoreCase(ruleDurationDaily)) {
				return;				
			}
			
			// Determine rate, multiplier
			getRvBandDetails(tcd, rvRule, otRule, ruleDurationDaily, rulePaymentDaily, prevMultiplier);
			
			
			// Apply Penalty duration
			
			if (ruleDurationDaily.equalsIgnoreCase("INVADED") || ruleDurationDaily.equalsIgnoreCase("INVADED R")
					|| ruleDurationDaily.equalsIgnoreCase("INVADEDD R")
					|| ruleDurationDaily.equalsIgnoreCase("INVADEDDIF")) {
				// INVADED - Penalty calculated on Invaded time
				// INVADED R - Penalty calculated on Invaded time rounded to full hour
				// INVADEDDIF - Penalty calculated on Invaded time minus any paid gross
				// INVADEDD R - Penalty calculated on Invaded time rounded to full hour minus any paid gross
				
				if (ruleDurationDaily.equalsIgnoreCase("INVADED R") || ruleDurationDaily.equalsIgnoreCase("INVADEDD R")) {
					invadedHours = invadedHours.setScale(0, RoundingMode.UP);
				}
				
				//Calculate Additional Gross using Grid
				if (additionalMultiplier.compareTo(new BigDecimal("-1")) == 0) {
					BigDecimal tempHours = ZERO;
					BigDecimal tempGross = ZERO;
					
				} else {
					//Use first rate of current day and rule's additional multiplier
					
					if (additionalMultiplier.compareTo(new BigDecimal("0")) > 0) {
						additionalGross = invadedHours.multiply(tcd.getHourlyPayRate()).multiply(additionalMultiplier);
					}
					else {
						additionalGross = ZERO;
					}
				}
				
				if (increment.compareTo(BigDecimal.ONE) != 0 && rvRule.getIsMultiBand() == 1) {
					// Loop through in increments to calculate RV gross
				} else {
					// Use actual invaded time
					
					if (rulePaymentDaily.length() >= 3 && rulePaymentDaily.substring(0, 3).equalsIgnoreCase("DAY")) {
						invadedGross = rate; 
					} else {
						invadedGross = invadedHours.multiply(rate); 
					}
					
					invadedGross = invadedGross.multiply(multiplier);
					
					if (rulePaymentDaily.startsWith("PREV+")) {
		        		invadedGross = invadedGross.add(additionalGross);
		    		}
				}
				
				if (rulePaymentDaily.equalsIgnoreCase("INVADEDDIF")) {
		    		//Only difference
					BigDecimal hourCount = new BigDecimal("0.00");
					BigDecimal grossDiff = new BigDecimal("0.00");
					BigDecimal multDiff = new BigDecimal("0.00");
					BigDecimal multCap = new BigDecimal("0.00");
					
					// TODO: Find the way to calculated hours
					
				} else {
					invadedGross = invadedGross.setScale(2, RoundingMode.HALF_UP);
				}
			} else {
				// REST - Penalty calculated on time until a rest period is received
				// REST DIFF - Penalty calculated on time until a rest period is received minus any paid gross
				
				if (increment.compareTo(ZERO) > 0 || rvRule.getIsMultiBand() == 1) {
					if (increment.compareTo(ZERO) > 0) {
						//Interval specified, calculate based on increments
			    		increment = new BigDecimal(rvRule.getInterval()).divide(new BigDecimal("60.00"), 4, RoundingMode.HALF_UP);
					} else {
						increment = BigDecimal.ONE;
					}
					
					
					if (rvRule.getIsCalcOnElapsed() == 0) { 					
						//Actual Hours, but not including any Deficit time added to reach guarantee
						// TODO: Find a way 
		        		//invadedHours = tcdBD.getG_ActualHours(i).subtract(tcdBD.getG_DeficitHours(i));  
		    		}
		    		else {
		    			//Used in DGA contracts
		    			// TODO: How to find elapsed hours 
		        		// invadedHours = tcdBD.getG_ElapsedHours(i);  
		    		}
					
					
				}
			}
		}
	}
	
	
	private void getRvBandDetails(TimecardDayDto tcd, HtgRvRule rvRule, HtgOtRule otRule, String ruleDurationDaily, String rulePaymentDaily, BigDecimal previousDayMultiplier) {
		
		if (rulePaymentDaily.endsWith("X") && !rulePaymentDaily.startsWith("PREV")) {
			
			if (rulePaymentDaily.length() > 3 && rulePaymentDaily.substring(0, 2).equals("OT")) {
				//OT Multiplier - OT 0.3333X
				multiplier = new BigDecimal("0.333333");
				
				//Get Premium Rate
				rate = tcd.getHourlyOtRate();
				
			} else if (rulePaymentDaily.length() > 4 && rulePaymentDaily.substring(0, 3).equals("DAY")) {
				//Day Multiplier - Day 0.25X, 0.5X, Day1X
				multiplier = new BigDecimal(rulePaymentDaily.substring(4, rulePaymentDaily.length() - 1));
				
				//TODO: Get functionality of getting rate
			} else if (rulePaymentDaily.length() > 5 && rulePaymentDaily.substring(0, 4).equals("PREM")) {
				//Hour Multiplier - 0.5X, 1X, 1.5X, 2X, 2.5X, 3X, Prem1X
				multiplier = new BigDecimal(rulePaymentDaily.substring(4, rulePaymentDaily.length() - 1));
				rate = tcd.getHourlyPayRate();
				if (multiplier.compareTo(BigDecimal.ONE) != 0) {
					//update multiplier rather than use premium rate, always assumes 11/10! 
					multiplier = multiplier.multiply(new BigDecimal("1.1"));
				}
			} else if (rulePaymentDaily.length() > 6 && rulePaymentDaily.substring(0, 4).equals("SCALE")) {
				multiplier = new BigDecimal(rulePaymentDaily.substring(6, rulePaymentDaily.length() - 1));
				
				if (tcd.getHourlyScaleRate().compareTo(ZERO) > 0) {
					rate = tcd.getHourlyScaleRate();
				} else {
					rate = tcd.getHourlyPayRate();
				}
			} else {
				// Current day.
				multiplier = new BigDecimal(rulePaymentDaily.substring(0, rulePaymentDaily.length() - 1));
				rate = tcd.getHourlyPayRate();
			}
		} else if (rulePaymentDaily.endsWith("%")) {
			//Percentage Penalty - e.g. MC 15%, NEG 15%
			if (rulePaymentDaily.length() > 3 && rulePaymentDaily.substring(0, 2).equals("MC")) {
				multiplier = new BigDecimal(rulePaymentDaily.substring(3, rulePaymentDaily.length() - 1)).divide(new BigDecimal("100"), 4, RoundingMode.HALF_UP);
				
				//TODO: Get functionality of getting rate
			} else if (rulePaymentDaily.length() > 4 && rulePaymentDaily.substring(0, 2).equals("NEG")) {
				multiplier = new BigDecimal(rulePaymentDaily.substring(4, rulePaymentDaily.length() - 1)).divide(new BigDecimal("100"), 4, RoundingMode.HALF_UP);
				//TODO: Get functionality of getting rate
			} else {
				
				// TODO - Invalid Rest Violation Rule, contact System Support - No RV Penalty applied on 
				return;
			}
		} else if (rulePaymentDaily.startsWith("PREV")) {
			//Get Last Rate/Multiplier from Previous Day
			if (rulePaymentDaily.endsWith("X")) {
				additionalMultiplier = new BigDecimal(rulePaymentDaily.substring(5, rulePaymentDaily.length() - 1));
			} else if (rulePaymentDaily.endsWith("MULT-1")) {
				//Use Grid
				additionalMultiplier = new BigDecimal("-1");
				subtractMultiplier = new BigDecimal("1");
			} else if (rulePaymentDaily.endsWith("MULT") || rulePaymentDaily.endsWith("RATE")) { 
				additionalMultiplier = new BigDecimal("0.00"); 
			} else if (rulePaymentDaily.endsWith("MULT")) {
				additionalMultiplier = new BigDecimal(rulePaymentDaily.substring(9, 10)); 
			} else {
				//Use Grid
				additionalMultiplier = new BigDecimal("-1");
			}
			
			//Get Previous Rate and Multiplier
			multiplier = previousDayMultiplier;
		}
		
		
		// Get interval information
		if (new BigDecimal(rvRule.getInterval()).compareTo(ZERO) > 0)
		{
			increment = new BigDecimal(rvRule.getInterval()).divide(new BigDecimal("60.00"), 4, RoundingMode.HALF_UP);
			
			if (increment.compareTo(BigDecimal.ONE) != 0 
					&& !(rulePaymentDaily.endsWith("X") && !rulePaymentDaily.startsWith("PREV") && rulePaymentDaily.length() > 3 && rulePaymentDaily.substring(0, 2).equalsIgnoreCase("OT"))) {
				//e.g. if the increment is 30 mins, the multiplier will be doubled
				//     if the increment is 120 mins, the multiplier will be halved
				
				multiplier = multiplier.multiply(BigDecimal.ONE.divide(increment, 4, RoundingMode.HALF_UP));
				if (additionalMultiplier.compareTo(new BigDecimal("0.00")) > 0) {

					additionalMultiplier = additionalMultiplier.multiply(BigDecimal.ONE.divide(increment, 4, RoundingMode.HALF_UP));
				}
			}
		} else {
			increment = BigDecimal.ONE;
		}
		
		// Check RV rule multiplier Cap
		
		if (rvRule.getRvMultipleCap().compareTo(ZERO) > 0) {
			BigDecimal multCap = rvRule.getRvMultipleCap().divide(new BigDecimal("100.00"), 6, RoundingMode.HALF_UP);
			
			if (multiplier.compareTo(multCap) >= 0) {
				multiplier = multCap;
				additionalMultiplier = ZERO;
				// TODO - Error message Rest Violation occurred, but penalty multiplier capped on 
			} else if (multiplier.add(additionalMultiplier).compareTo(multCap) > 0) {
				additionalMultiplier = multCap.subtract(multiplier);
				// TODO - tcd.setG_Message("Rest Violation occurred, but penalty multiplier capped on " + sdfmdy.format(tcd.getG_Date(i)), "", "Info", -1);
			}
		}
	}

	public void setHtgService(HtgService htgService) {
		this.htgService = htgService;
	}
}
