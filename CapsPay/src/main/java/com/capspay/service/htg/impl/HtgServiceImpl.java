package com.capspay.service.htg.impl;


import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static com.capspay.utils.ApplicationConstants.NINTY_NINE;
import static com.capspay.utils.ApplicationConstants.STR_NONE;
import static com.capspay.utils.HtgConstants.ALL;
import static com.capspay.utils.HtgConstants.ALL_WORKING_DAY;
import static com.capspay.utils.HtgConstants.DAY6;
import static com.capspay.utils.HtgConstants.DAY7;
import static com.capspay.utils.HtgConstants.DEFAULT;
import static com.capspay.utils.HtgConstants.HOURS_24;
import static com.capspay.utils.HtgConstants.MINUTES_IN_HOUR;
import static com.capspay.utils.HtgConstants.MULTIPLIER_100X;
import static com.capspay.utils.HtgConstants.MULTIPLIER_150X;
import static com.capspay.utils.HtgConstants.MULTIPLIER_200X;
import static com.capspay.utils.HtgConstants.NUMBER_2;
import static com.capspay.utils.HtgConstants.NUMBER_5;
import static com.capspay.utils.HtgConstants.NUMBER_8;
import static com.capspay.utils.HtgConstants.PAY_CODE_FLATD;
import static com.capspay.utils.HtgConstants.PAY_CODE_FLATG;
import static com.capspay.utils.HtgConstants.PAY_CODE_FLAT_1X;
import static com.capspay.utils.HtgConstants.PAY_CODE_GUAR;
import static com.capspay.utils.HtgConstants.PAY_CODE_GUAR_1X;
import static com.capspay.utils.HtgConstants.PAY_CODE_GUAR_1X_P;
import static com.capspay.utils.HtgConstants.PAY_CODE_HALF;
import static com.capspay.utils.HtgConstants.PAY_CODE_MCALD;
import static com.capspay.utils.HtgConstants.PAY_CODE_MCALL;
import static com.capspay.utils.HtgConstants.PAY_CODE_WORKD;
import static com.capspay.utils.HtgConstants.PAY_CODE_WORKG;
import static com.capspay.utils.HtgConstants.PAY_CODE_WORK_1X;
import static com.capspay.utils.HtgConstants.PENSION_CODE_FLAT;
import static com.capspay.utils.HtgConstants.PENSION_CODE_PAID;
import static com.capspay.utils.HtgConstants.PUNCH_TYPE_MEAL;
import static com.capspay.utils.HtgConstants.PUNCH_TYPE_WORK;
import static com.capspay.utils.HtgConstants.PUNCH_TYPE_WORK_MEAL;
import static com.capspay.utils.HtgConstants.RATE_UNIT_DAY;
import static com.capspay.utils.HtgConstants.RATE_UNIT_HOUR;
import static com.capspay.utils.HtgConstants.RATE_UNIT_WEEK;
import static com.capspay.utils.HtgConstants.STR_DAY1_TO_5;
import static com.capspay.utils.HtgConstants.STR_DAY1_TO_6;
import static com.capspay.utils.HtgConstants.STR_X;
import static com.capspay.utils.HtgConstants.TC_STATUS_HOA;
import static com.capspay.utils.HtgConstants.TC_STATUS_HOL;
import static com.capspay.utils.HtgConstants.TC_STATUS_HOL_NO_PAY;
import static com.capspay.utils.HtgConstants.TC_STATUS_HOL_PAY;
import static com.capspay.utils.HtgConstants.TC_STATUS_TRAVEL;
import static com.capspay.utils.HtgConstants.TC_STATUS_WORK;
import static com.capspay.utils.HtgConstants.TC_TYPE_VENUE;

import java.lang.reflect.InvocationTargetException;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

import com.capspay.dao.common.CommonDao;
import org.apache.commons.beanutils.BeanUtils;
import org.apache.commons.lang3.StringUtils;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.timecard.HtgCalculationDao;
import com.capspay.dto.common.MessageDto;
import com.capspay.dto.htg.HtgCdRule;
import com.capspay.dto.htg.HtgCodRule;
import com.capspay.dto.htg.HtgDayPunchData;
import com.capspay.dto.htg.HtgLongDayRule;
import com.capspay.dto.htg.HtgMpRule;
import com.capspay.dto.htg.HtgMpRuleDetail;
import com.capspay.dto.htg.HtgMpRuleDetailIntervals;
import com.capspay.dto.htg.HtgNpRule;
import com.capspay.dto.htg.HtgNpRuleDetail;
import com.capspay.dto.htg.HtgOtPremiumMultiplierDto;
import com.capspay.dto.htg.HtgOtRule;
import com.capspay.dto.htg.HtgTimecardDayDto;
import com.capspay.dto.htg.HtgTimecardHeaderDto;
import com.capspay.dto.rules.OtRuleMultiplierDetailDto;
import com.capspay.dto.timecard.CrewTimeCardHtgDetails;
import com.capspay.dto.timecard.TimecardGrossDto;
import com.capspay.model.common.TcHtgLog;
import com.capspay.service.htg.HtgService;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.DateUtil;

@Transactional
@Service
public class HtgServiceImpl implements HtgService 
{
	private static final Logger logger = LoggerFactory.getLogger(HtgServiceImpl.class);
	
	@Autowired
	private HtgCalculationDao htgCalculationDao;

	@Autowired
	CommonDao commonDao;
	
	int overrideMultiplier = 0;
	
	BigDecimal hoursPerDay = BigDecimal.ZERO;
	BigDecimal hours = BigDecimal.ZERO;
	
	SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
	SimpleDateFormat sdfShort = new SimpleDateFormat("MM/dd");
	
	Integer totalWeeklyMPs=0;
	
	@Override
	public void applyHtgRules(HtgTimecardHeaderDto tch, HtgTimecardDayDto timecardDay, CrewTimeCardHtgDetails htgDetails, HtgOtRule otRule, HtgMpRule mpRule, 
			HtgNpRule npRule, HtgCodRule codRule, int dayIndex,Map<String,TcHtgLog> htgLog) throws Exception {
		String methodName=new Throwable().getStackTrace()[0].getMethodName();
		TcHtgLog logHtgD=new TcHtgLog();
		logHtgD.setBatchId(htgLog.get(htgLog.keySet().toArray()[0]).getBatchId());
		htgLog.forEach((logK,logV ) -> {
			if (CommonUtil.nullCheck(logV.getHeaderId())!=0 ) 
				logHtgD.setHeaderId(logV.getHeaderId());
			if(!"".equals(CommonUtil.nullCheck(logV.getFirstName())))
				logHtgD.setFirstName(logV.getFirstName());
			if(!"".equals(CommonUtil.nullCheck(logV.getLastName())))
				logHtgD.setLastName(logV.getLastName());
			if(!"".equals(CommonUtil.nullCheck(logV.getLast4Ssn())))
				logHtgD.setLast4Ssn(logV.getLast4Ssn());
			});
		logHtgD.setMessage("applyHtgRules starts");
		logHtgD.setCreatedBy(Long.valueOf(htgLog.get(htgLog.keySet().toArray()[0]).getCreatedBy()));
		logHtgD.setStep(methodName+"-"+logHtgD.getHeaderId()+"-starts");
		logHtgD.setCreatedOn(new Date());
		htgLog.put(logHtgD.getStep(),logHtgD);
		
		BigDecimal totalHours = BigDecimal.ZERO;
		BigDecimal meal1Hours = BigDecimal.ZERO;
		BigDecimal meal2Hours = BigDecimal.ZERO;
		htgDetails.setTotalHours(BigDecimal.ZERO);
		htgDetails.setTotalElapsedHours(BigDecimal.ZERO);
		htgDetails.setIsCodChange(0);
		try {
		if (timecardDay.getGridDayNumber() == 1) {
			htgDetails.setPrevious1xWeekHours(BigDecimal.ZERO);
			htgDetails.setPreviousWeekHours(BigDecimal.ZERO);
			htgDetails.setPrevious1xWeekWorkHours(BigDecimal.ZERO);
			htgDetails.setPreviousWeekWorkHours(BigDecimal.ZERO);
		}
		
		HtgCdRule cdRule = htgDetails.getCdRules().get(timecardDay.getGridDate());
		
		List<HtgDayPunchData> actualPunchList = new ArrayList<HtgDayPunchData>();
		List<HtgDayPunchData> modifiedPunchList = new ArrayList<HtgDayPunchData>();
		
		initRates(tch, timecardDay, htgDetails, otRule, cdRule, dayIndex);
		
		// If On call indicator or no time entered.
		if ((htgDetails.getIsOnCallIndicator() == 1  &&
				htgDetails.getIsOnCallPaySameAsNonExempt() == 0
				&& htgDetails.getIsOnCallPayGoldOtOnly() == 0
				&& htgDetails.getIsOnCallPayMp() == 0
				&& htgDetails.getIsOnCallPayRv() == 0
				&& htgDetails.getIsOnCallPayNp() == 0) || timecardDay.getTimeIn() == null) {
			// Ignore hours entered
			// Use guarantee hours or minimum call hours
			
			BigDecimal guaranteeHours = timecardDay.getGuaranteeHours() != null 
					&& timecardDay.getGuaranteeHours().compareTo(BigDecimal.ZERO) > 0 ? timecardDay.getGuaranteeHours() : tch.getGuaranteeHours();
			
			// Check guarantee hours against minimum call setup
			if (htgDetails.getIsOnCallPayMp() == 0
					&& htgDetails.getIsOnCallPayNp() == 0
					&& htgDetails.getIsOnCallPayRv() == 0
					&& htgDetails.getIsOnCallPayGoldOtOnly() == 0) {
				
				if (timecardDay.getMinimumCallHours().compareTo(BigDecimal.ZERO) > 0) {
					if (guaranteeHours.compareTo(timecardDay.getMinimumCallHours()) < 0) {
						guaranteeHours = timecardDay.getMinimumCallHours();
					}
				} else {
					// If there is no day level min call hours, compare against header level
					if (guaranteeHours.compareTo(htgDetails.getMinimumCallHours()) < 0) {
						guaranteeHours = htgDetails.getMinimumCallHours();
					}
				}
			}
			
			HtgDayPunchData punchData = new HtgDayPunchData();
			punchData.setPunchType(PUNCH_TYPE_WORK);
			punchData.setStartTime(BigDecimal.ZERO);
			punchData.setEndTime(BigDecimal.ZERO);
			punchData.setPunchTime(guaranteeHours);
			punchData.setIsActualWork(1);
			punchData.setIsGuaranteedWork(1);
			punchData.setIsTravel(TC_STATUS_TRAVEL.equalsIgnoreCase(timecardDay.getWorkStatus()) ? 1 : 0);
			punchData.setIsOnGoldTime(0);
			punchData.setIsCalculated(0);
			punchData.setMultiplier(BigDecimal.ZERO);
			punchData.setIsWorkOnGoldTime(0);
			punchData.setMultiplier(MULTIPLIER_100X); // Default multiplier
			actualPunchList.add(punchData);
			
			timecardDay.setActaulHours(guaranteeHours);
			
		} else {
			// Round the punch time based on contract setup 
			applyRoundingsToPunchTime(timecardDay, htgDetails, otRule);
			
			// create hour grid and adjust in and out time properly for calculation.
			
			// Adjust In time
			if (timecardDay.getSagMakeUpWardToIn().compareTo(BigDecimal.ZERO) > 0) {
				// Make up In time is less than In time
				if (timecardDay.getSagMakeUpWardToIn().compareTo(timecardDay.getTimeIn()) < 0) {
					timecardDay.setTimeIn(timecardDay.getSagMakeUpWardToIn());
				}
				
				if (timecardDay.getTravelToLeave().compareTo(timecardDay.getTimeIn()) < 0) {
					timecardDay.setTimeIn(timecardDay.getTravelToLeave());
				}
				
				if (timecardDay.getTravelToArrive().compareTo(BigDecimal.ZERO) > 0) {
					// travel arrived time is less than Make up out time 
					if (timecardDay.getTravelToArrive().compareTo(timecardDay.getSagMakeUpWardToOut()) < 0) {
						timecardDay.setSagMakeUpWardToOut(timecardDay.getTravelToArrive());
					}
				}
			} else if (timecardDay.getTravelToArrive().compareTo(BigDecimal.ZERO) > 0 && timecardDay.getTravelToArrive().compareTo(timecardDay.getTimeIn()) < 0) {
				timecardDay.setTimeIn(timecardDay.getTravelToArrive());
			}
			
			// Adjust Out Time
			if (timecardDay.getSagMakeUpWardFromOut().compareTo(BigDecimal.ZERO) > 0) {
				// Make up out time is greater than out time
				if (timecardDay.getSagMakeUpWardFromOut().compareTo(timecardDay.getTimeOut()) > 0) {
					timecardDay.setTimeOut(timecardDay.getSagMakeUpWardFromOut());
				}

				// travel from leave is less than Make up in time 
				if (timecardDay.getTravelFromLeave().compareTo(BigDecimal.ZERO) > 0 
						&& timecardDay.getTravelFromLeave().compareTo(timecardDay.getSagMakeUpWardFromIn()) > 0) {
					timecardDay.setSagMakeUpWardFromIn(timecardDay.getTravelFromLeave());
				}
			} else if (timecardDay.getTravelFromLeave().compareTo(BigDecimal.ZERO) > 0 && timecardDay.getTravelFromLeave().compareTo(timecardDay.getTimeOut()) > 0) {
				timecardDay.setTimeOut(timecardDay.getTravelFromLeave());
			}
			
			// Calculate punch time, type of punch and total worked hours & apply Rest Violation rule
			if (timecardDay.getTimeIn().compareTo(BigDecimal.ZERO) == 0 && timecardDay.getTimeOut().compareTo(BigDecimal.ZERO) == 0) {
				HtgDayPunchData punchData = new HtgDayPunchData();
				punchData.setIsActualWork(1);	
				punchData.setIsGuaranteedWork(1);
				punchData.setIsTravel(TC_STATUS_TRAVEL.equalsIgnoreCase(timecardDay.getWorkStatus()) ? 1 : 0);
				punchData.setStartTime(timecardDay.getTimeIn());
				punchData.setEndTime(timecardDay.getTimeOut());
				punchData.setPunchType(PUNCH_TYPE_WORK);
				BigDecimal guaranteeHours = timecardDay.getGuaranteeHours() != null 
						&& timecardDay.getGuaranteeHours().compareTo(BigDecimal.ZERO) > 0 ? timecardDay.getGuaranteeHours() : tch.getGuaranteeHours();

				if (timecardDay.getMinimumCallHours().compareTo(BigDecimal.ZERO) > 0) {
					if (guaranteeHours.compareTo(timecardDay.getMinimumCallHours()) < 0) {
						guaranteeHours = timecardDay.getMinimumCallHours();
					}
				} else {
					// If there is no day level min call hours, compare against header level
					if (guaranteeHours.compareTo(htgDetails.getMinimumCallHours()) < 0) {
						guaranteeHours = htgDetails.getMinimumCallHours();
					}
				}
				punchData.setPunchTime(guaranteeHours);	
				
				punchData.setMultiplier(MULTIPLIER_100X); // Default multiplier
				
				actualPunchList.add(punchData);
			} else {
				actualPunchList = calculatePunchTime(tch, timecardDay, htgDetails, otRule, mpRule, codRule);
			}
			
			BigDecimal extraMealHours = BigDecimal.ZERO;
			
			// Check for meal length. Drop extra meals if possible.
			if (!STR_NONE.equalsIgnoreCase(mpRule.getRuleName())) {
				int numMeals = 0;
				BigDecimal runningTime = BigDecimal.ZERO;
				BigDecimal hoursSincePriorMeal = BigDecimal.ZERO;
				for (int i = 0; i < actualPunchList.size(); i++) {
					HtgDayPunchData htgDayPunchData = actualPunchList.get(i);
					
					if (PUNCH_TYPE_MEAL.equalsIgnoreCase(htgDayPunchData.getPunchType()) || PUNCH_TYPE_WORK_MEAL.equalsIgnoreCase(htgDayPunchData.getPunchType())) {
						boolean mealCancelled = false;
						numMeals++;
						if (htgDayPunchData.getPunchTime().compareTo(mpRule.getMealLengthMinimum().divide(MINUTES_IN_HOUR, 4, RoundingMode.HALF_UP)) < 0) {
							// If meal taken is less than allowed minimum length of meal. then ignore this meal
							htgDayPunchData.setPunchType(PUNCH_TYPE_WORK);
							htgDayPunchData.setIsActualWork(1);
							
							if (htgDayPunchData.getIsSecondMeal() == 1) 
							{
								tch.getMessageList().add(new MessageDto(0, "Meal 2 is less than the Minimum Allowed and has been ignored on " + timecardDay.getGridDate()));
							} else {
								tch.getMessageList().add(new MessageDto(0, "Meal 1 is less than the Minimum Allowed and has been ignored on " + timecardDay.getGridDate()));
							}
							mealCancelled = true;
							runningTime = runningTime.add(htgDayPunchData.getPunchTime());
							
						} else if (htgDayPunchData.getPunchTime().compareTo(mpRule.getMealLengthMaximum().divide(MINUTES_IN_HOUR, 4, RoundingMode.HALF_UP)) > 0) {
							// If meal taken is greater than allowed minimum length of meal. then correct the meal hours, rest will become the work hours
							extraMealHours = htgDayPunchData.getPunchTime().subtract(mpRule.getMealLengthMaximum().divide(MINUTES_IN_HOUR, 4, RoundingMode.HALF_UP));
							
							htgDayPunchData.setPunchTime(mpRule.getMealLengthMaximum().divide(MINUTES_IN_HOUR, 4, RoundingMode.HALF_UP));
							htgDayPunchData.setEndTime(htgDayPunchData.getEndTime().subtract(extraMealHours));
							
							HtgDayPunchData longMeal = new HtgDayPunchData();
							
							longMeal.setStartTime(htgDayPunchData.getEndTime());
							longMeal.setEndTime(longMeal.getStartTime().add(extraMealHours));
							longMeal.setPunchTime(extraMealHours);
							longMeal.setIsLongMeal(1);
							longMeal.setPunchType(PUNCH_TYPE_WORK);
							longMeal.setIsActualWork(1);
							longMeal.setIsMealCancelled(1);

							actualPunchList.add(++i, longMeal);
							
							hoursSincePriorMeal = BigDecimal.ZERO;
							if (htgDayPunchData.getIsSecondMeal() == 1) 
							{
								tch.getMessageList().add(new MessageDto(0, "Meal 2 is more than the Maximum allowed and has been reduced on " + timecardDay.getGridDate()));
							} else {
								tch.getMessageList().add(new MessageDto(0, "Meal 1 is more than the Maximum allowed and has been reduced on " + timecardDay.getGridDate()));
							}
							
							htgDayPunchData.setIsMealCancelled(1);
							mealCancelled = true;
							
							htgDetails.setWorkedHours(htgDetails.getWorkedHours().add(extraMealHours));
						//	htgDetails.setTotalHours(htgDetails.getTotalHours().add(extraMealHours));
							htgDetails.setTotalMealHours(htgDetails.getTotalMealHours().subtract(extraMealHours));
							
							runningTime = runningTime.add(longMeal.getPunchTime());
						} else if (!mealCancelled && numMeals > 1 && htgDayPunchData.getIsOnGoldTime() == 1 &&  mpRule.getMealNdInGoldTime() == 1 && otRule.getIsGoldOnElapsed() == 1) {
							htgDayPunchData.setPunchType(PUNCH_TYPE_WORK_MEAL);
							htgDayPunchData.setIsActualWork(1);
							runningTime = runningTime.add(htgDayPunchData.getPunchTime());
							
							if (htgDayPunchData.getIsSecondMeal() == 1) 
							{
								tch.getMessageList().add(new MessageDto(0, "Meal 2 occurs in Gold Time and has been ignored on " + timecardDay.getGridDate()));
							} else {
								tch.getMessageList().add(new MessageDto(0, "Meal 1 occurs in Gold Time and has been ignored on " + timecardDay.getGridDate()));
							}
						}
						else if (!mealCancelled && numMeals > 1 && mpRule.getLastMealTotalWorkMinimum().compareTo(BigDecimal.ZERO) > 0 && runningTime.compareTo(mpRule.getLastMealTotalWorkMinimum()) < 0) {
							htgDayPunchData.setPunchType(PUNCH_TYPE_WORK);
							htgDayPunchData.setIsActualWork(1);
							runningTime = runningTime.add(htgDayPunchData.getPunchTime());
							mealCancelled = true;
							tch.getMessageList().add(new MessageDto(0, "Working Hours not sufficient for more than 1 Meal on " + timecardDay.getGridDate()));
						} else if (!mealCancelled && numMeals > 1 && StringUtils.isNotBlank(mpRule.getOnly1MealWithinCode())) {
							if (mpRule.getOnly1MealWithinCode().equalsIgnoreCase("MC")) {
								if (runningTime.compareTo(timecardDay.getMinimumCallHours().add(mpRule.getOnly1MealWithinAmount())) < 0) {
									tch.getMessageList().add(new MessageDto(0, "Only one Meal allowed within Minimum Call  plus " + mpRule.getOnly1MealWithinAmount() + " hours and has been ignored on " + timecardDay.getGridDate()));
									htgDayPunchData.setPunchType(PUNCH_TYPE_WORK);
									htgDayPunchData.setIsActualWork(1);
									mealCancelled = true;
								}
							} else {
								if (mpRule.getOnly1MealWithinAmount().compareTo(BigDecimal.ZERO) > 0 && runningTime.compareTo(mpRule.getOnly1MealWithinAmount()) < 0) {
									tch.getMessageList().add(new MessageDto(0, "Only one Meal allowed within " + mpRule.getOnly1MealWithinAmount() + " hours and has been ignored on " + timecardDay.getGridDate()));
									htgDayPunchData.setPunchType(PUNCH_TYPE_WORK);
									htgDayPunchData.setIsActualWork(1);
									mealCancelled = true;
								}
							}
							
						}
						hoursSincePriorMeal = BigDecimal.ZERO;
						// More than 1 Meal restrictions
						
					} else {
						runningTime = runningTime.add(htgDayPunchData.getPunchTime());
						hoursSincePriorMeal = hoursSincePriorMeal.add(htgDayPunchData.getPunchTime());
						
					}
				}
			}
		} 
		
		// Apply OT rule and create punches based on OT grid set up
		if (PUNCH_TYPE_WORK.equalsIgnoreCase(timecardDay.getWorkStatus())) {
			
			HtgOtRule tempOtRule = otRule;
			// Check for COD rule OT grid change
			if (htgDetails.getIsCodChange() == 1) {
				HtgCodRule codNextDayRule = htgDetails.getCodNextDayRules().get(timecardDay.getGridDate());
				if (codRule != null && StringUtils.isNotBlank(codRule.getProcessOption())) {
					if (codRule.getProcessOption().equalsIgnoreCase("Day7_Curr")) {
						// Change OT Grid to Day 7 for current Day
						tempOtRule.setOtRuleMultiplierDetailList(codRule.getOtRuleMultiplierDetailList());
						htgDetails.setIsCodChange(0);
					}
				} else if (codNextDayRule != null && StringUtils.isNotBlank(codNextDayRule.getProcessOption())) {
					if (codNextDayRule.getProcessOption().equalsIgnoreCase("Day7_Curr")) {
						// Change OT Grid to Day 7 for current Day
						tempOtRule.setOtRuleMultiplierDetailList(codNextDayRule.getOtRuleMultiplierDetailList());
						htgDetails.setIsCodChange(0);
					}
				}
			}
			
			modifiedPunchList = applyOtRule(htgDetails, timecardDay, tempOtRule, mpRule, codRule, cdRule, actualPunchList,htgLog) ;
		}
		
		totalHours = htgDetails.getTotalHours();
		
		timecardDay.setElapsedHours(totalHours);
		
		if (timecardDay.getMeal1TimeIn().compareTo(BigDecimal.ZERO) > 0) {
			meal1Hours = timecardDay.getMeal1TimeIn().subtract(timecardDay.getMeal1TimeOut());
		}
		
		if (timecardDay.getMeal2TimeIn().compareTo(BigDecimal.ZERO) > 0) {
			meal2Hours = timecardDay.getMeal2TimeIn().subtract(timecardDay.getMeal2TimeOut());
		}
		
		if (!PUNCH_TYPE_WORK.equalsIgnoreCase(timecardDay.getWorkStatus())) {
			
			HtgOtRule tempOtRule = otRule;
			
			if (htgDetails.getOtRuleByCd().get(timecardDay.getGridDate()) != null) {
				tempOtRule = htgDetails.getOtRuleByCd().get(timecardDay.getGridDate());
			}
			modifiedPunchList = applyCdRule(tch, htgDetails, timecardDay, tempOtRule, cdRule, actualPunchList, dayIndex,htgLog);
		}
		
		BigDecimal  totalWorkedHours = totalHours.subtract(meal1Hours).subtract(meal2Hours);
		
		// Check total worked hours against minimum call set up and guarantee hours.
		if (timecardDay.getMinimumCallHours().compareTo(BigDecimal.ZERO) > 0) {
			if (totalHours.compareTo(timecardDay.getMinimumCallHours()) < 0) {
				totalHours = timecardDay.getMinimumCallHours();
			}
		} else {
			// If there is no day level min call hours, compare against header level
			if (totalHours.compareTo(htgDetails.getMinimumCallHours()) < 0) {
				totalHours = timecardDay.getMinimumCallHours();
			}
		}
		
		if (totalHours.compareTo(tch.getGuaranteeHours())  < 0 ) {
			totalHours = tch.getGuaranteeHours();
		}
	
		timecardDay.setActaulHours(totalHours);
		if (timecardDay.getIsMeal1Ignored() == 0) {
			timecardDay.setActaulHours(timecardDay.getActaulHours().subtract(meal1Hours));
		}
		
		if (timecardDay.getIsMeal2Ignored() == 0) {
			timecardDay.setActaulHours(timecardDay.getActaulHours().subtract(meal2Hours));
		}
		
		timecardDay.setDeficitHours(totalHours.subtract(totalWorkedHours));
		
		// meal1hours > MP rule's allowed meal hours		
		if (meal1Hours.compareTo(mpRule.getMealLengthMaximum()) > 0) {
			meal1Hours = mpRule.getMealLengthMaximum().divide(MINUTES_IN_HOUR);
		}
		
		// Check for meal penalties
		// Calculate Meal penalties only if they satisfy set up @ schedule 
		if (mpRule != null && !STR_NONE.equalsIgnoreCase(mpRule.getRuleName())  && mpRule.getMealDetailList() != null && !mpRule.getMealDetailList().isEmpty() 
				&& (htgDetails.getIsOnCallIndicator() == 0 || htgDetails.getIsOnCallPaySameAsNonExempt() == 1 || htgDetails.getIsOnCallPayMp() == 1)
				&& htgDetails.getIsBatchWaiveMp() == 0 
				&& TC_STATUS_WORK.equalsIgnoreCase(timecardDay.getWorkStatus()) 
				&& (timecardDay.getTimeOut().compareTo(BigDecimal.ZERO) != 0) // Assuming time card has IN and OUT time
				&& !("BEREAVEMENT".equalsIgnoreCase(timecardDay.getWorkStatusDescription()) || "VACATION".equalsIgnoreCase(timecardDay.getWorkStatusDescription()) 
						|| "SICK".equalsIgnoreCase(timecardDay.getWorkStatusDescription())  || "SICK PAY".equalsIgnoreCase(timecardDay.getWorkStatusDescription()))) {
			applyMealPenaltyRule(tch, mpRule, otRule, modifiedPunchList, timecardDay, htgDetails);
		}
		
		// TODO: 14718 - Verify functionality
		
		if (npRule != null  && timecardDay.getTimeIn().compareTo(BigDecimal.ZERO) > 0 && (htgDetails.getIsOnCallIndicator() == 0 || htgDetails.getIsOnCallPaySameAsNonExempt() == 1 || htgDetails.getIsOnCallPayNp() == 1)) {
			applyNightPremiumRule(npRule, htgDetails, timecardDay, modifiedPunchList);
		}
		
		// Check against guarantee days
		if ((timecardDay.getIsHalfDay() == 0 && !cdRule.getPayCode().equals(PAY_CODE_WORK_1X) && !cdRule.getPayCode().startsWith("WG")) 
				|| (timecardDay.getIsHalfDay() == 0 && cdRule.getPayCode().equalsIgnoreCase(PAY_CODE_GUAR) 
						&& !cdRule.getPayCode().equalsIgnoreCase(PAY_CODE_GUAR_1X)  && !cdRule.getPayCode().equalsIgnoreCase(PAY_CODE_GUAR_1X_P))) {
			checkForGuaranteeHours(htgDetails, timecardDay, modifiedPunchList,tch);
		}
		
		// Check weekly OT Limit
		if (otRule.getWeekOtAfter().compareTo(NINTY_NINE) < 0 && cdRule.getIsIncludeInWeeklyOt() == 1) {
			if (ALL.equalsIgnoreCase(otRule.getWorkTotalDaysToCount())
					|| (STR_DAY1_TO_6.equalsIgnoreCase(otRule.getWorkTotalDaysToCount()) && timecardDay.getGridConsecutiveDay() <= 6)
					|| (STR_DAY1_TO_5.equalsIgnoreCase(otRule.getWorkTotalDaysToCount()) && timecardDay.getGridConsecutiveDay() <= 5)
					|| (ALL_WORKING_DAY.equalsIgnoreCase(otRule.getWorkTotalDaysToCount()) 
							&& (TC_STATUS_HOA.equalsIgnoreCase(timecardDay.getWorkStatus()) || TC_STATUS_WORK.equalsIgnoreCase(timecardDay.getWorkStatus())))) {
				modifiedPunchList = checkForWeeklyOt(htgDetails, timecardDay, otRule, mpRule, codRule, modifiedPunchList);	
			}
			
		}
		
		// check for OREG
		if ((timecardDay.getGuaranteeHours().compareTo(BigDecimal.ZERO) > 0 || tch.getGuaranteeHours().compareTo(BigDecimal.ZERO) > 0) 
				&& ((timecardDay.getIsHalfDay() == 0 && cdRule.getPayCode().startsWith("WG")) || (cdRule.getPayCode().startsWith(PAY_CODE_GUAR) && cdRule.getCdRuleId() <= 0))) {
			modifiedPunchList = checkOreg(tch, timecardDay, htgDetails, modifiedPunchList);
		} else {
			
			if (timecardDay.getGuaranteeHours().compareTo(BigDecimal.ZERO) > 0 || tch.getGuaranteeHours().compareTo(BigDecimal.ZERO) > 0) {
				BigDecimal guarHours = timecardDay.getGuaranteeHours();
				
				if (guarHours.compareTo(BigDecimal.ZERO) > 0) {
					guarHours = tch.getGuaranteeHours();
				}
				
				BigDecimal workedHours = BigDecimal.ZERO;
				
				for (HtgDayPunchData htgDayPunchData : modifiedPunchList) {
					workedHours = workedHours.add(htgDayPunchData.getPunchTime());
				}
				
				if (workedHours.compareTo(guarHours) > 0) {
					modifiedPunchList = checkOreg(tch, timecardDay, htgDetails, modifiedPunchList);
				}
			}
			
		}
		
		if (StringUtils.isNotBlank(cdRule.getPensionCode()) && PENSION_CODE_PAID.equalsIgnoreCase(cdRule.getPensionCode())) {
			timecardDay.setPensionHours(BigDecimal.ZERO);
		} else if (PUNCH_TYPE_WORK.equalsIgnoreCase(timecardDay.getWorkStatus()) && StringUtils.isNotBlank(cdRule.getPensionCode()) && !STR_NONE.equalsIgnoreCase(cdRule.getPensionCode())) { 
			if (PAY_CODE_GUAR.equalsIgnoreCase(cdRule.getPensionCode())) {
				timecardDay.setPensionHours(hoursPerDay);
			} else if (PAY_CODE_MCALL.equalsIgnoreCase(cdRule.getPensionCode())) {
				timecardDay.setPensionHours(htgDetails.getMinimumCallHours());
			} else if (PAY_CODE_HALF.equalsIgnoreCase(cdRule.getPensionCode())) {
				timecardDay.setPensionHours(hoursPerDay.divide(NUMBER_2, 4, RoundingMode.HALF_UP));
			} else if (PENSION_CODE_FLAT.equalsIgnoreCase(cdRule.getPensionCode()) && cdRule.getPensionHours().compareTo(BigDecimal.ZERO) > 0) {
				timecardDay.setPensionHours(cdRule.getPensionHours());
			}
		}
		
		
		// Check for long day rule
		if (otRule.getOtRuleLongDayId() != null && otRule.getOtRuleLongDayId() > 0 
				&& otRule.getLongDayRuleDeatils() != null 
				&& !otRule.getLongDayRuleDeatils().isEmpty() 
				&& otRule.getLongDayRuleDeatils().get(0).getNumHours().compareTo(BigDecimal.ZERO) > 0) {
			HtgLongDayRule longDayRule = otRule.getLongDayRuleDeatils().get(0);
			if ((longDayRule.getIsElapsed() == 1 && timecardDay.getElapsedHours().compareTo(longDayRule.getNumHours()) > 0)
					|| (longDayRule.getIsElapsed() == 0 && htgDetails.getTotalHours().compareTo(longDayRule.getNumHours()) > 0)) {
				modifiedPunchList = checkForLongDayRule(htgDetails, tch, timecardDay, modifiedPunchList, otRule, cdRule);	
			}
			
		}
		//Check for Stand By Hours
		if (timecardDay.getSickOrVacation()!=null && "SB".equalsIgnoreCase(timecardDay.getSickOrVacation()) && timecardDay.getSickOrVacationHours().compareTo(new BigDecimal("0.00"))!=0) {
		    checkForStandByHours(htgDetails, timecardDay, modifiedPunchList);
		}    
		// Write to TCG
		writeToTcg(htgDetails, timecardDay, modifiedPunchList, cdRule);
		
		if (tch.getRateUnit().equalsIgnoreCase(RATE_UNIT_WEEK)) {
			if (cdRule.getIsIncludeDayInWeeklyGuar() == 1) {
				htgDetails.setTotalWeeklyGaurHours(htgDetails.getTotalWeeklyGaurHours().add(timecardDay.getGuaranteeHours()));
				htgDetails.setTotalWeeklyGaurGross(htgDetails.getTotalWeeklyGaurGross().add(timecardDay.getTotalGross()));
			}
		}
		
		// Calculate for PROD Fee
		if (htgDetails.getIsPayProdFee() == 1 && !tch.getRateUnit().equalsIgnoreCase("H") && timecardDay.getProdFee().compareTo(BigDecimal.ZERO) > 0) {
			BigDecimal prodFee = timecardDay.getProdFee();
			
			// If weekly, calculate prod fee / guar days.
			if (tch.getRateUnit().equalsIgnoreCase("W")) {
				
				if (tch.getGuaranteeDays() > 0) {
					prodFee = prodFee.divide(new BigDecimal(tch.getGuaranteeDays())).setScale(2, RoundingMode.HALF_UP);	
				} else {
					// Assume 5 working days
					prodFee = prodFee.divide(new BigDecimal(5)).setScale(2, RoundingMode.HALF_UP);
				}
			}
			
			// Check weekly production fee limit
			if (tch.getProdFeeCap().compareTo(BigDecimal.ZERO) > 0) {
				if ("W".equalsIgnoreCase(tch.getProdFeeUnits())) {
					// Weekly limit
					if (htgDetails.getTotalProdFee().compareTo(tch.getProdFeeCap()) >= 0) {
						prodFee = BigDecimal.ZERO;
					} else if (htgDetails.getTotalProdFee().add(prodFee).compareTo(tch.getProdFeeCap()) >= 0) {
						// Partial prod fee
						prodFee = tch.getProdFeeCap().subtract(htgDetails.getTotalProdFee());
					}
				} else if ("D".equalsIgnoreCase(tch.getProdFeeUnits())) {
					// Daily limit
					if (tch.getProdFeeCap().compareTo(prodFee) >= 0) {
						prodFee = tch.getProdFeeCap();
					}
				}
			}
			
			if (prodFee.compareTo(BigDecimal.ZERO) > 0) {
				TimecardGrossDto tcg = new TimecardGrossDto();
				
				tcg.setPayTypeCode("PF");
				tcg.setMp1Units(0);
				tcg.setMp2Units(0);
				tcg.setHours(BigDecimal.ONE);
				tcg.setActualWorkHours(BigDecimal.ZERO);
				tcg.setMultiplier(new BigDecimal(100));
				tcg.setCalcPayRate(prodFee);
				tcg.setGross(prodFee);
				tcg.setPensionHours(BigDecimal.ZERO);
				tcg.setHourlyPayRate(timecardDay.getHourlyPayRate());
				timecardDay.setTotalGross(timecardDay.getTotalGross().add(prodFee));
				htgDetails.setTotalProdFee(htgDetails.getTotalProdFee().add(prodFee));
				timecardDay.getTimecardGrossList().add(tcg);
			}
		}
		
		// Check for drive time
		if (htgDetails.getIsHideDriveTime() == 0 && timecardDay.getTravelHours().compareTo(BigDecimal.ZERO) > 0) {
			// Add drive time/ travel hours for 1X
			
			TimecardGrossDto tcg = null;
			BigDecimal gross = BigDecimal.ZERO;
			BigDecimal mult = BigDecimal.ZERO;
			if(otRule.getIsDriveTimeOtCalc()==1) {
				for(HtgDayPunchData pdata: modifiedPunchList) {
					if("TRVD".equals(pdata.getPunchType())) {
						tcg = new TimecardGrossDto();
						mult=pdata.getMultiplier();
						gross=timecardDay.getHourlyPayRate().multiply(pdata.getPunchTime()).setScale(2, RoundingMode.HALF_UP)
								.multiply(mult.divide(new BigDecimal(100), 1, RoundingMode.HALF_UP)).setScale(2, RoundingMode.HALF_UP);
						tcg.setMultiplier(mult);
						tcg.setPayTypeCode("TRVT");
						tcg.setMp1Units(0);
						tcg.setMp2Units(0);
						tcg.setHours(pdata.getPunchTime());
						tcg.setActualWorkHours(BigDecimal.ZERO);
						tcg.setCalcPayRate(timecardDay.getHourlyPayRate());
						tcg.setGross(gross);
						tcg.setPensionHours(pdata.getPunchTime());
						tcg.setHourlyPayRate(timecardDay.getHourlyPayRate());
						timecardDay.setTotalGross(timecardDay.getTotalGross().add(tcg.getGross()));
						timecardDay.getTimecardGrossList().add(tcg);
					}
				}
			}else {
				tcg = new TimecardGrossDto();
				mult=new BigDecimal(100);
				gross=timecardDay.getHourlyPayRate().multiply(timecardDay.getTravelHours()).setScale(2, RoundingMode.HALF_UP);
				tcg.setMultiplier(mult);
				tcg.setPayTypeCode("TRVT");
				tcg.setMp1Units(0);
				tcg.setMp2Units(0);
				tcg.setHours(timecardDay.getTravelHours());
				tcg.setActualWorkHours(BigDecimal.ZERO);
				tcg.setCalcPayRate(timecardDay.getHourlyPayRate());
				tcg.setGross(gross);
				tcg.setPensionHours(timecardDay.getTravelHours());
				tcg.setHourlyPayRate(timecardDay.getHourlyPayRate());
				timecardDay.setTotalGross(timecardDay.getTotalGross().add(tcg.getGross()));
				timecardDay.getTimecardGrossList().add(tcg);
			}
			
		}
	}catch(Exception e) {
		TcHtgLog logHtgDE=new TcHtgLog();
		logHtgDE.setBatchId(htgLog.get(htgLog.keySet().toArray()[0]).getBatchId());
		logHtgDE.setFirstName(CommonUtil.nullCheck(htgLog.get(htgLog.keySet().toArray()[0]).getFirstName()));
		logHtgDE.setHeaderId(tch.getTimecardHeaderId());
		logHtgDE.setLast4Ssn(CommonUtil.nullCheck(htgLog.get(htgLog.keySet().toArray()[0]).getLast4Ssn()));
		logHtgDE.setLastName(CommonUtil.nullCheck(htgLog.get(htgLog.keySet().toArray()[0]).getLastName()));
		logHtgDE.setMessage("applyHtgRules ends with Exception "+ ExceptionUtils.getStackTrace(e));
		logHtgDE.setCreatedBy(Long.valueOf(htgLog.get(htgLog.keySet().toArray()[0]).getCreatedBy()));
		logHtgDE.setStep(methodName+"-ends");
		logHtgDE.setCreatedOn(new Date());
		htgLog.put(logHtgDE.getStep(),logHtgDE);
		throw e;	
	}
	}
	
	// Check for long day rule
	 List<HtgDayPunchData> checkForLongDayRule(CrewTimeCardHtgDetails htgDetails, HtgTimecardHeaderDto tch, HtgTimecardDayDto timecardDay, List<HtgDayPunchData> punchList, HtgOtRule otRule, HtgCdRule cdRule) {
		
		HtgLongDayRule longDayRule = otRule.getLongDayRuleDeatils().get(0);
		
		List<HtgDayPunchData> modifiedPunchList = new ArrayList<HtgDayPunchData>();
		
		BigDecimal dayHours = BigDecimal.ZERO;
		BigDecimal totalWork = BigDecimal.ZERO;
		
		BigDecimal penaltyStartHours = longDayRule.getNumHours();
		
		if (longDayRule.getPenaltyHours().compareTo(BigDecimal.ZERO) > 0) {
			penaltyStartHours = longDayRule.getPenaltyHours();
		}
		
		
		if (longDayRule.getIsElapsed() == 1) {
			dayHours = timecardDay.getElapsedHours();
		} else {
			dayHours = htgDetails.getTotalHours(); 
		}
		
		if (longDayRule.getIsReplaceHoursAfterPenalty() == 1) {
			for (HtgDayPunchData htgDayPunchData : punchList) {
				if (PUNCH_TYPE_WORK.equals(htgDayPunchData.getPunchType()) || PUNCH_TYPE_WORK_MEAL.equals(htgDayPunchData.getPunchType())) {
					if (totalWork.compareTo(penaltyStartHours) > 0) {
						htgDayPunchData.setPunchTime(BigDecimal.ZERO);
					} else {
						BigDecimal temp = totalWork;
						temp = temp.add(htgDayPunchData.getPunchTime());
						if (temp.compareTo(penaltyStartHours) > 0) {
							htgDayPunchData.setPunchTime(penaltyStartHours.subtract(totalWork));
						}
						modifiedPunchList.add(htgDayPunchData);
					}
					
					totalWork = totalWork.add(htgDayPunchData.getPunchTime());
				} else {
					modifiedPunchList.add(htgDayPunchData);
				}
			}
		} else {
			modifiedPunchList = punchList;
		}
		
		BigDecimal overage = dayHours.subtract(penaltyStartHours);
		BigDecimal interval = BigDecimal.ZERO;
		BigDecimal time = BigDecimal.ZERO;
		BigDecimal increment = BigDecimal.ZERO;
		BigDecimal temp = BigDecimal.ZERO;
		BigDecimal multiplier = MULTIPLIER_100X;
		BigDecimal rate = BigDecimal.ZERO;
		
		for (HtgLongDayRule htgLongDayRule : otRule.getLongDayRuleDeatils()) {
			// No penalties or all penalties applied
			if (overage.compareTo(BigDecimal.ZERO) <= 0) {
				break;
			}
			
			time = BigDecimal.ZERO;
			interval = new BigDecimal(htgLongDayRule.getMinutesLength()).divide(MINUTES_IN_HOUR, 4, RoundingMode.HALF_UP);
			
			if ("HOUR".equalsIgnoreCase(htgLongDayRule.getDayType())) {
				increment = BigDecimal.ONE;
				if (htgLongDayRule.getPenaltyType().equalsIgnoreCase(STR_NONE)) {
					multiplier = BigDecimal.ZERO;
				} else if (htgLongDayRule.getPenaltyType().endsWith(STR_X)) {
					temp = new BigDecimal(htgLongDayRule.getPenaltyType().substring(0, htgLongDayRule.getPenaltyType().indexOf(STR_X)));
					multiplier = temp.multiply(MULTIPLIER_100X);
				} else {
					// Assume Prevailing Multiplier
					for (int i = modifiedPunchList.size() - 1; i >= 0; i--) {
						HtgDayPunchData htgDayPunchData = modifiedPunchList.get(i);
						if (PUNCH_TYPE_WORK.equals(htgDayPunchData.getPunchType()) || PUNCH_TYPE_WORK_MEAL.equals(htgDayPunchData.getPunchType())) {
							multiplier = getCurrentMultiplier(htgDayPunchData.getStartTime(), otRule);
							break;
						}
					}
					
				}
				
				if (multiplier.compareTo(MULTIPLIER_100X) == 0 || (multiplier.compareTo(MULTIPLIER_200X) < 0 && timecardDay.getHourlyPayRate().compareTo(timecardDay.getHourlyOtRate()) <= 0) ) {
					rate = timecardDay.getHourlyPayRate();
				} else {
					if (timecardDay.getHourlyOtRate().compareTo(BigDecimal.ZERO) != 0) {
						rate = timecardDay.getHourlyOtRate();
					} else {
						rate = timecardDay.getHourlyPayRate();
					}
				}
			} else {
				// Daily Penalty
				// Assume Day's Starting Multiplier
				for (HtgDayPunchData htgDayPunchData : modifiedPunchList) {
					if (PUNCH_TYPE_WORK.equals(htgDayPunchData.getPunchType()) || PUNCH_TYPE_WORK_MEAL.equals(htgDayPunchData.getPunchType())) {
						multiplier = htgDayPunchData.getMultiplier();
						break;
					}
				}
				
				if (htgLongDayRule.getPenaltyType().equalsIgnoreCase(PAY_CODE_GUAR)) {
					increment = timecardDay.getGuaranteeHours();
					
					if (increment.compareTo(BigDecimal.ZERO) == 0) {
						increment = tch.getGuaranteeHours();
					}
					
					if (increment.compareTo(BigDecimal.ZERO) == 0) {
						
						//No Guaranteed Hours, can't process Day Rule
						tch.getMessageList().add(new MessageDto(1, "Long Day Rule with Day option cannot be applied without Guaranteed Hours on " + timecardDay.getGridDate()));
						return modifiedPunchList;
					}
					
					// Assumes Daily Pay Rate
					if (increment.compareTo(HOURS_24) >= 0) {
						// TODO: May not occur
					} else {
						increment = BigDecimal.ONE;
					}
						
					if (StringUtils.isNotBlank(cdRule.getPayRateSource()) && cdRule.getPayRateSource().equalsIgnoreCase("SCALE")) {
						if (timecardDay.getHourlyScaleRate().compareTo(BigDecimal.ZERO) > 0) {
							rate = timecardDay.getHourlyScaleRate().divide(increment, 6, RoundingMode.HALF_UP);    
						} else {
							rate = tch.getHourlyScaleRate().divide(increment, 6, RoundingMode.HALF_UP);    
						}
					} else {
						if (timecardDay.getPayRate().compareTo(BigDecimal.ZERO) > 0) {
							rate = timecardDay.getPayRate().divide(increment, 6, RoundingMode.HALF_UP);    
						} else {
							rate = tch.getNegotiationRate().divide(increment, 6, RoundingMode.HALF_UP);    
						}
					}
					
					if (tch.getRateUnit().equalsIgnoreCase(RATE_UNIT_WEEK)) {
						// TODO: Check whether it is required
					}
					
					if (htgLongDayRule.getDayType().startsWith("Day/")) {
						rate = rate.divide(new BigDecimal(htgLongDayRule.getDayType().substring(4, 5)), 4, RoundingMode.HALF_UP);
					}
					
					rate = rate.add(timecardDay.getBump());	
				} else if (htgLongDayRule.getPenaltyType().equalsIgnoreCase(STR_NONE)) {
					multiplier = BigDecimal.ZERO;
				} else {
					// Assume Min. Call
					if (timecardDay.getMinimumCallHours().compareTo(BigDecimal.ZERO) > 0) {
						increment = timecardDay.getMinimumCallHours();
					} else {
						increment = htgDetails.getMinimumCallHours();
					}
				}
			}
			
			for (int k = 0; k < htgLongDayRule.getIntervals(); k++) {
				if (overage.compareTo(BigDecimal.ZERO) <= 0) {
					break;
				}
				
				time = time.add(increment); 									
				overage = overage.subtract(interval);
			}
			
			if (time.compareTo(BigDecimal.ZERO) > 0 && rate.compareTo(BigDecimal.ZERO) > 0 && multiplier.compareTo(BigDecimal.ZERO) > 0) {
				rate = rate.multiply(multiplier.multiply(time).divide(MULTIPLIER_100X, 6, RoundingMode.HALF_UP));
				timecardDay.setLongDayAmount(timecardDay.getLongDayAmount().add(rate.setScale(2, RoundingMode.HALF_UP)));
			}
		}
		
		return modifiedPunchList;
		
	}
	
	void combineTravelHours(HtgTimecardDayDto tcd, HtgCdRule cdRule) throws IllegalAccessException, InvocationTargetException {
		List<TimecardGrossDto> timecardGrossList = tcd.getTimecardGrossList();
		
		
		
		if (timecardGrossList != null && !timecardGrossList.isEmpty()) {
			TimecardGrossDto tcg = timecardGrossList.get(0);
			
			if (cdRule.getPensionHours().compareTo(BigDecimal.ZERO) > 0 && tcg.getActualWorkHours().compareTo(cdRule.getPensionHours()) < 0) {
				tcg.setActualWorkHours(cdRule.getPensionHours());
			} else {
				tcg.setActualWorkHours(tcg.getHours());
			}
			
			tcg.setMultiplier(new BigDecimal(100));
			
			BigDecimal grossAmount = BigDecimal.ZERO;
			
			for (TimecardGrossDto timecardGrossDto : timecardGrossList) {
				grossAmount = grossAmount.add(timecardGrossDto.getGross());
			}
			
			tcd.setTimecardGrossList(new ArrayList<TimecardGrossDto>());
			tcg.setGross(grossAmount);
			
			tcd.getTimecardGrossList().add(tcg);
		}
	}
	
	List<HtgDayPunchData> checkOreg(HtgTimecardHeaderDto tch, HtgTimecardDayDto timecardDay, CrewTimeCardHtgDetails htgDetails, List<HtgDayPunchData> punchList) throws Exception {
		List<HtgDayPunchData> modifiedPunchList = new ArrayList<HtgDayPunchData>();
		BigDecimal workedHours = BigDecimal.ZERO;
		boolean isOreg = false;
		HtgDayPunchData oregPunchData = new HtgDayPunchData();
		
		HtgCdRule cdRule = htgDetails.getCdRules().get(timecardDay.getGridDate());
		
		boolean isWorkedHours = false;
		
		if (cdRule != null && cdRule.getPayCode().startsWith("WORK")) {
			isWorkedHours = true;
		}
		
		for (HtgDayPunchData punchData : punchList) {
			if (PUNCH_TYPE_WORK.equalsIgnoreCase(punchData.getPunchType()) || PUNCH_TYPE_WORK_MEAL.equalsIgnoreCase(punchData.getPunchType())) {
				workedHours = workedHours.add(punchData.getPunchTime());
				
				if (workedHours.compareTo(hoursPerDay) > 0 && !isOreg) {
					isOreg = true;
					// ORREG
					
					oregPunchData = new HtgDayPunchData();
					
					BeanUtils.copyProperties(oregPunchData, punchData);
					
					oregPunchData.setPunchTime(workedHours.subtract(hoursPerDay));
					oregPunchData.setStartTime(oregPunchData.getEndTime().subtract(workedHours.subtract(hoursPerDay)));
					oregPunchData.setPayType("OREG");
					
					if (punchData.getPunchTime().subtract(workedHours.subtract(hoursPerDay)).compareTo(BigDecimal.ZERO) != 0) {
						punchData.setPayType("REG");
						punchData.setPunchTime(punchData.getPunchTime().subtract(workedHours.subtract(hoursPerDay)));
						punchData.setEndTime(oregPunchData.getStartTime());
						
						if (timecardDay.getGridConsecutiveDay() > 5  && tch.getIsPayPremiumOt() == 1 && htgDetails.getOtPremiumMultiplierList() != null && !htgDetails.getOtPremiumMultiplierList().isEmpty()) {
							punchData.setMultiplier(getOtMultiplier(tch, timecardDay, htgDetails.getOtPremiumMultiplierList(), punchData.getMultiplier(), isWorkedHours));
						}
						modifiedPunchList.add(punchData);
					}
					
					if (tch.getIsPayPremiumOt() == 1 && htgDetails.getOtPremiumMultiplierList() != null && !htgDetails.getOtPremiumMultiplierList().isEmpty()) {
						oregPunchData.setMultiplier(getOtMultiplier(tch, timecardDay, htgDetails.getOtPremiumMultiplierList(), oregPunchData.getMultiplier(), isWorkedHours));
					}
					
					modifiedPunchList.add(oregPunchData);
					
				} else {
					if (isOreg) {
						punchData.setPayType("OREG");
						if (tch.getIsPayPremiumOt() == 1 && htgDetails.getOtPremiumMultiplierList() != null && !htgDetails.getOtPremiumMultiplierList().isEmpty()) {
							punchData.setMultiplier(getOtMultiplier(tch, timecardDay, htgDetails.getOtPremiumMultiplierList(), punchData.getMultiplier(), isWorkedHours));
						}
					} else {
						punchData.setPayType("REG");
						
						if (timecardDay.getGridConsecutiveDay() > 5  && tch.getIsPayPremiumOt() == 1 && htgDetails.getOtPremiumMultiplierList() != null && !htgDetails.getOtPremiumMultiplierList().isEmpty()) {
							punchData.setMultiplier(getOtMultiplier(tch, timecardDay, htgDetails.getOtPremiumMultiplierList(), punchData.getMultiplier(), isWorkedHours));
						}
					}
				
					modifiedPunchList.add(punchData);
					
				}
			} else {
				modifiedPunchList.add(punchData);
			}
		}
		
		return modifiedPunchList;
	}
	
	
	BigDecimal getOtMultiplier(HtgTimecardHeaderDto tch, HtgTimecardDayDto tcd, List<HtgOtPremiumMultiplierDto> otMultipliers, BigDecimal multiplier, boolean isWorkedHours) {
		
		if (tcd.getWorkStatus().equalsIgnoreCase(TC_STATUS_WORK) || tcd.getWorkStatus().equalsIgnoreCase(TC_STATUS_HOA) || isWorkedHours) {
			for (HtgOtPremiumMultiplierDto htgOtPremiumMultiplierDto : otMultipliers) {
				if (multiplier.compareTo(htgOtPremiumMultiplierDto.getMultiplier()) == 0) {
					return htgOtPremiumMultiplierDto.getOtPremiumMultiplier();
				}
			}
		}
		
		return multiplier;
	}
	
	void checkForGuaranteeHours(CrewTimeCardHtgDetails htgDetails, HtgTimecardDayDto timecardDay, List<HtgDayPunchData> modifiedPunchList, HtgTimecardHeaderDto tch) {
		// find worked hours
		
		BigDecimal dailyMaxHours = hoursPerDay;

		if (dailyMaxHours.compareTo(timecardDay.getMinimumCallHours()) < 0) {
			dailyMaxHours = timecardDay.getMinimumCallHours();
			timecardDay.getMinimumCallHours();
		}

		if (dailyMaxHours.compareTo(timecardDay.getStateMinimumCallHours()) < 0) {
			dailyMaxHours = timecardDay.getStateMinimumCallHours();
			timecardDay.setIsStateMinCallHours(1);
		}

		BigDecimal paidHours = BigDecimal.ZERO;
		for (HtgDayPunchData punchData : modifiedPunchList) {
			if (PUNCH_TYPE_WORK.equalsIgnoreCase(punchData.getPunchType()) || PUNCH_TYPE_WORK_MEAL.equalsIgnoreCase(punchData.getPunchType())) {
				paidHours = paidHours.add(punchData.getPunchTime());
			}
		}
		
		if (dailyMaxHours.compareTo(paidHours) > 0) {
			// Add extra hours as REG and apply OT Rule.
			
			HtgDayPunchData lastPunchData = modifiedPunchList.get(modifiedPunchList.size() - 1);
			HtgDayPunchData htgDayPunchData = new HtgDayPunchData();
			htgDayPunchData.setStartTime(lastPunchData.getEndTime());
			htgDayPunchData.setEndTime(lastPunchData.getEndTime().add(dailyMaxHours.subtract(paidHours)));
			htgDayPunchData.setIsWeeklyOt(lastPunchData.getIsWeeklyOt());
			htgDayPunchData.setPunchTime(dailyMaxHours.subtract(paidHours));
			htgDayPunchData.setPunchType(PUNCH_TYPE_WORK);
			htgDayPunchData.setIsGuaranteedWork(1);
			htgDayPunchData.setIsTravel(TC_STATUS_TRAVEL.equalsIgnoreCase(timecardDay.getWorkStatus()) ? 1 : 0);

			
			HtgOtRule otRule =  htgDetails.getOtRules().get(timecardDay.getGridDate());
			int i = otRule.getCurrentIndicator();
			List<OtRuleMultiplierDetailDto> otRuleDetailMultipliers = otRule.getOtRuleMultiplierDetailList();
			OtRuleMultiplierDetailDto otRuleMultiplier = otRuleDetailMultipliers.get(i);
			
			
			
			BigDecimal hoursWorked = paidHours;
			
			while (htgDayPunchData.getIsCalculated() == 0) {
				HtgDayPunchData punchData = new HtgDayPunchData();
				
				punchData.setPunchType(htgDayPunchData.getPunchType());
				punchData.setStartTime(htgDayPunchData.getStartTime());
				punchData.setEndTime(htgDayPunchData.getEndTime());
				punchData.setIsActualWork(htgDayPunchData.getIsActualWork());
				punchData.setIsGuaranteedWork(htgDayPunchData.getIsGuaranteedWork());
				punchData.setIsWeeklyOt(htgDayPunchData.getIsWeeklyOt());
				punchData.setIsTravel(htgDayPunchData.getIsTravel());
				punchData.setIsOnGoldTime(0);
				punchData.setIsCalculated(1);
				punchData.setMultiplier(otRuleMultiplier.getRuleMultiplier());
				
				modifiedPunchList.add(punchData);
				if(timecardDay.getIsStateMinCallHours()==1) {
					try{
						tch.getMessageList().add(new MessageDto(0, "The hours entered on " + sdfShort.format(sdf.parse(timecardDay.getGridDate()))+ " do not meet state requirements for minimum call hours, and have been adjusted to meet those requirements. Please contact CAPS with any questions. Thank you." ));
						timecardDay.setIsStateMinCallHours(0);
					} catch(Exception e) {
						logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
					}
				}
				// If not actual work, don't allocate through OT rule
				// Check whether worked hours + punch time fit into the OT Grid row.,
				if (hoursWorked.add(htgDayPunchData.getPunchTime()).compareTo(otRuleMultiplier.getRuleHours()) <= 0) {
					// hours worked is less than OT grid rule hours, assign OT multiplier to punch hours
					hoursWorked = hoursWorked.add(htgDayPunchData.getPunchTime());
					punchData.setPunchTime(htgDayPunchData.getPunchTime());

					// Mark punch data as completed
					htgDayPunchData.setPunchTime(BigDecimal.ZERO);
					htgDayPunchData.setIsCalculated(1);
					break;
				} else if (hoursWorked.compareTo(otRuleMultiplier.getRuleHours()) < 0) {
					// if partial hours worked is less than OT grid rule hours, assign OT multiplier to punch hours
					BigDecimal temp = otRuleMultiplier.getRuleHours().subtract(hoursWorked);
					punchData.setPunchTime(temp);						
					punchData.setEndTime(punchData.getStartTime().add(temp));
					
					// Remove partial allocated hours from punch data and continue to iterate through next OT rule grid.
					htgDayPunchData.setPunchTime(htgDayPunchData.getPunchTime().subtract(temp));
					htgDayPunchData.setStartTime(htgDayPunchData.getStartTime().add(temp));
					hoursWorked = hoursWorked.add(temp);
					
					// Load next OT rule grid details
					otRuleMultiplier = otRuleDetailMultipliers.get(++i);
					otRule.setCurrentIndicator(i);
				} else if (hoursWorked.compareTo(otRuleMultiplier.getRuleHours()) >= 0 ) {
					otRuleMultiplier = otRuleDetailMultipliers.get(++i);
					otRule.setCurrentIndicator(i);
				}
			}
		}
	}
	
	private void writeToTcg(CrewTimeCardHtgDetails htgDetails, HtgTimecardDayDto timecardDay, List<HtgDayPunchData> modifiedPunchList, HtgCdRule cdRule) {
		List<TimecardGrossDto> timecardGrossList = new ArrayList<TimecardGrossDto>();
		
		BigDecimal prevMultiplier = BigDecimal.ZERO;
		BigDecimal punchPayAmount = BigDecimal.ZERO;
		String prevPayType = EMPTY_STRING;
		int isTravel = -1;
		TimecardGrossDto tcg = null;
		
		BigDecimal pensionHours = cdRule.getPensionHours();
		 
		
		
		if (timecardDay.getPensionHours().compareTo(BigDecimal.ZERO) > 0) {
			pensionHours = timecardDay.getPensionHours();
		}
		BigDecimal sickTimeHours = BigDecimal.ZERO;
		
		if (timecardDay.getTimeIn().compareTo(BigDecimal.ZERO) > 0) {
			BigDecimal meal1Hours = timecardDay.getMeal1TimeIn().subtract(timecardDay.getMeal1TimeOut());
			BigDecimal meal2Hours = timecardDay.getMeal2TimeIn().subtract(timecardDay.getMeal2TimeOut());
			sickTimeHours = timecardDay.getTimeOut().subtract(timecardDay.getTimeIn()).subtract(meal1Hours).subtract(meal2Hours);
		} else {
			sickTimeHours = timecardDay.getGuaranteeHours();
		}
		 
		// Normal hours
		for (HtgDayPunchData punchData : modifiedPunchList) {
			if (PUNCH_TYPE_WORK.equals(punchData.getPunchType()) || PUNCH_TYPE_WORK_MEAL.equals(punchData.getPunchType())) {
				if(punchData.getStandBy()==1) {
					punchData.setPayType("STBY");
				}
				if (prevMultiplier.compareTo(punchData.getMultiplier()) != 0 || !punchData.getPayType().equals(prevPayType) || isTravel != punchData.getIsTravel()) {
					prevMultiplier = punchData.getMultiplier();
					prevPayType = punchData.getPayType();
					isTravel = punchData.getIsTravel();
					tcg = new TimecardGrossDto();
					
					tcg.setIsActualWork(1);
					
					if (htgDetails.getIsScaleOtIndicator() == 1 && "OREG".equalsIgnoreCase(punchData.getPayType())) {
						tcg.setMultiplier(new BigDecimal(100));
						punchPayAmount = punchData.getPunchTime().multiply(timecardDay.getHourlyOtRate());
						tcg.setGross(tcg.getGross().add(punchPayAmount));
						tcg.setCalcPayRate(timecardDay.getHourlyOtRate());
					} else {
						tcg.setMultiplier(punchData.getMultiplier());
						punchPayAmount = punchData.getMultiplier().divide(MULTIPLIER_100X, 6, RoundingMode.HALF_UP).multiply(punchData.getPunchTime()).multiply(timecardDay.getHourlyPayRate());
						tcg.setGross(tcg.getGross().add(punchPayAmount));
						tcg.setCalcPayRate(timecardDay.getHourlyPayRate());
					}
					
					tcg.setHours(tcg.getHours().add(punchData.getPunchTime()));
					
					if (punchData.getIsTravel() == 1) {
						tcg.setPayTypeCode(TC_STATUS_TRAVEL);
					} else if ("IDLE".equalsIgnoreCase(timecardDay.getWorkStatus())) {
						tcg.setPayTypeCode("IDLE");
					} else if ("HNW".equalsIgnoreCase(timecardDay.getWorkStatus()) || "HOLPAY".equalsIgnoreCase(timecardDay.getWorkStatus())) {
						tcg.setPayTypeCode("HOLPAY");
					} else if ("CANC".equalsIgnoreCase(timecardDay.getWorkStatus())) {
						tcg.setPayTypeCode("CANC");
					} else if ("HWDAY".equalsIgnoreCase(timecardDay.getWorkStatus())) {
						tcg.setPayTypeCode("HWDAY");
					} else if ("DOWN".equalsIgnoreCase(timecardDay.getWorkStatus())) {
						tcg.setPayTypeCode("DOWN");
					} else if ("WOT".equalsIgnoreCase(timecardDay.getWorkStatus())) {
						tcg.setPayTypeCode("WOT");
					} else if ("HOL".equalsIgnoreCase(timecardDay.getWorkStatus()) && "HOLNOPAY".equalsIgnoreCase(timecardDay.getWorkStatus())) {
						tcg.setPayTypeCode("HOL");
					} else if(punchData.getStandBy()==1){
						tcg.setPayTypeCode("STBY");
					}else {
						tcg.setPayTypeCode(punchData.getPayType());
					}
					
					
					tcg.setMp1Units(0);
					tcg.setMp2Units(0);
					tcg.setActualWorkHours(tcg.getHours());
					
					timecardGrossList.add(tcg);
				} else {
					if (htgDetails.getIsScaleOtIndicator() == 1 && "OREG".equalsIgnoreCase(punchData.getPayType())) {
						tcg.setMultiplier(new BigDecimal(100));
						punchPayAmount = punchData.getPunchTime().multiply(timecardDay.getHourlyOtRate());
						tcg.setGross(tcg.getGross().add(punchPayAmount));
						tcg.setCalcPayRate(timecardDay.getHourlyOtRate());
					} else {
						tcg.setMultiplier(punchData.getMultiplier());
						tcg.setCalcPayRate(timecardDay.getHourlyPayRate());
						punchPayAmount = punchData.getMultiplier().divide(MULTIPLIER_100X, 6, RoundingMode.HALF_UP).multiply(punchData.getPunchTime()).multiply(timecardDay.getHourlyPayRate());
						tcg.setGross(tcg.getGross().add(punchPayAmount));
					}
					
					tcg.setHours(tcg.getHours().add(punchData.getPunchTime()));
					tcg.setActualWorkHours(tcg.getHours());
				}
				
				if (PENSION_CODE_PAID.equalsIgnoreCase(cdRule.getPensionCode())) {
					tcg.setPensionHours(tcg.getHours());
				} else if (PAY_CODE_HALF.equalsIgnoreCase(cdRule.getPensionCode())) {
					tcg.setHours(tcg.getHours().divide(NUMBER_2, 2, RoundingMode.HALF_UP));
					tcg.setPensionHours(tcg.getHours());
				} else if (PENSION_CODE_FLAT.equalsIgnoreCase(cdRule.getPensionCode()) && pensionHours.compareTo(BigDecimal.ZERO) != 0) {
					tcg.setPensionHours(pensionHours);
					pensionHours = BigDecimal.ZERO;					
				}
				
				
				if (tcg.getMultiplier().compareTo(new BigDecimal(100)) == 0) {
					timecardDay.setPaid1xHours(timecardDay.getPaid1xHours().add(punchData.getPunchTime()));
				} else {
					timecardDay.setPaidAllHours(timecardDay.getPaidAllHours().add(punchData.getPunchTime()));
				}
				prevMultiplier = punchData.getMultiplier();
				if (htgDetails.getIsSickTimeAccrual() == 1 && sickTimeHours.compareTo(BigDecimal.ZERO) > 0) {
					if (punchData.getPunchTime().compareTo(sickTimeHours) <= 0) {
						// assign partial sick time
						tcg.setSickTimeHours(tcg.getSickTimeHours().add(punchData.getPunchTime()));
						sickTimeHours = sickTimeHours.subtract(punchData.getPunchTime());
					} else {
						// assign full sick time
						tcg.setSickTimeHours(tcg.getSickTimeHours().add(sickTimeHours));
						sickTimeHours = BigDecimal.ZERO;
					}
				}
			}
		}
		
		// Round TCG and update total gross
		for (TimecardGrossDto timecardGrossDto : timecardGrossList) {
			timecardGrossDto.setGross(timecardGrossDto.getGross().setScale(2, RoundingMode.HALF_UP));
			timecardDay.setTotalGross(timecardDay.getTotalGross().add(timecardGrossDto.getGross()));
		}
		
		if (pensionHours.compareTo(BigDecimal.ZERO) != 0) {
			tcg.setPensionHours(tcg.getPensionHours().add(pensionHours));
		}
		
		timecardDay.setLastUsedMultiplier(tcg.getMultiplier());
		timecardDay.setLastUsedRate(tcg.getCalcPayRate());
		
		// check for contract rounding.
		if (!timecardGrossList.isEmpty() && htgDetails.getOtRoundingMinutes() > 0) {
			checkForOtRoundings(timecardDay, timecardGrossList, htgDetails.getOtRoundingMinutes());
		}
		
		// combine by Day or week.
		if (StringUtils.isNotBlank(htgDetails.getSumToTotal())) {
			if ("D".equals(htgDetails.getSumToTotal())) {
				tcg = new TimecardGrossDto();
				
				tcg.setMultiplier(new BigDecimal(100));
				tcg.setPayTypeCode("DAY");
				tcg.setMp1Units(0);
				tcg.setMp2Units(0);
				tcg.setHours(BigDecimal.ZERO);
				tcg.setActualWorkHours(BigDecimal.ZERO);
				for (TimecardGrossDto timecardGrossDto : timecardGrossList) {
					tcg.setPensionHours(tcg.getPensionHours().add(timecardGrossDto.getPensionHours()));
					tcg.setGross(tcg.getGross().add(timecardGrossDto.getGross()));
					tcg.setHours(tcg.getHours().add(timecardGrossDto.getHours()));
				}
				
				if (htgDetails.getIsShowDailyRate() == 1) {
					tcg.setCalcPayRate(tcg.getGross().setScale(2, RoundingMode.HALF_UP));
					tcg.setHours(BigDecimal.ONE);
					tcg.setActualWorkHours(BigDecimal.ONE);
				} else {
					tcg.setActualWorkHours(tcg.getHours());
					tcg.setCalcPayRate(timecardDay.getHourlyPayRate());
				}
			} else {
				
			}
			
			timecardGrossList.clear();
			timecardGrossList.add(tcg);
		}
		
		// Meal penalties if any
		if (timecardDay.getMpAmount().compareTo(BigDecimal.ZERO) > 0) {
			tcg = new TimecardGrossDto();
			
			tcg.setPayTypeCode("MP");
			tcg.setMp1Units(timecardDay.getMeal1Units());
			tcg.setMp2Units(timecardDay.getMeal2Units());
			tcg.setHours(BigDecimal.ONE);
			tcg.setActualWorkHours(BigDecimal.ZERO);
			tcg.setMultiplier(new BigDecimal(88888));
			tcg.setCalcPayRate(timecardDay.getMpAmount());
			tcg.setGross(timecardDay.getMpAmount().setScale(2, RoundingMode.HALF_UP));
			tcg.setPensionHours(BigDecimal.ZERO);
			tcg.setHourlyPayRate(timecardDay.getMpAmount());
			tcg.setPayRate(timecardDay.getMpAmount());
			timecardDay.setTotalGross(timecardDay.getTotalGross().add(tcg.getGross()));
			timecardGrossList.add(tcg);
		}
		
		// Night Premiums if any
		if (timecardDay.getNpAmount().compareTo(BigDecimal.ZERO) > 0) {
			tcg = new TimecardGrossDto();
			
			tcg.setPayTypeCode("NP");
			tcg.setMp1Units(0);
			tcg.setMp2Units(0);
			tcg.setHours(BigDecimal.ONE);
			tcg.setActualWorkHours(BigDecimal.ZERO);
			tcg.setMultiplier(new BigDecimal(100));
			tcg.setCalcPayRate(timecardDay.getNpAmount());
			tcg.setGross(timecardDay.getNpAmount().setScale(2, RoundingMode.HALF_UP));
			tcg.setHourlyPayRate(timecardDay.getNpAmount());
			timecardDay.setTotalGross(timecardDay.getTotalGross().add(tcg.getGross()));
			timecardGrossList.add(tcg);	
		}
	
		// Long Day amount
		if (timecardDay.getLongDayAmount().compareTo(BigDecimal.ZERO) > 0) {
			tcg = new TimecardGrossDto();
			
			tcg.setPayTypeCode("LD");
			tcg.setMp1Units(0);
			tcg.setMp2Units(0);
			tcg.setHours(BigDecimal.ONE);
			tcg.setActualWorkHours(BigDecimal.ZERO);
			tcg.setMultiplier(new BigDecimal(100));
			tcg.setCalcPayRate(timecardDay.getLongDayAmount());
			tcg.setGross(timecardDay.getLongDayAmount().setScale(2, RoundingMode.HALF_UP));
			tcg.setHourlyPayRate(timecardDay.getLongDayAmount());
			timecardDay.setTotalGross(timecardDay.getTotalGross().add(tcg.getGross()));
			timecardGrossList.add(tcg);	
		}
		
		// sick/ Vacation
		if (!"SB".equalsIgnoreCase(timecardDay.getSickOrVacation()) && timecardDay.getSickOrVacationHours().compareTo(BigDecimal.ZERO) > 0) {
			tcg = new TimecardGrossDto();
			
			tcg.setMultiplier(new BigDecimal(100));
			tcg.setHours(timecardDay.getSickOrVacationHours());
			tcg.setGross(timecardDay.getSickOrVacationHours().multiply(timecardDay.getHourlyPayRate()).setScale(2, RoundingMode.HALF_UP));
			tcg.setSickTimeHours(timecardDay.getSickOrVacationHours());
			
			if (timecardDay.getSickOrVacation() != null && timecardDay.getSickOrVacation().equalsIgnoreCase("S")) {
				tcg.setPayTypeCode("SICK");
				tcg.setPayType("SICK");
			} else {
				tcg.setPayTypeCode("383");
				tcg.setPayType("383");
			}
			
			tcg.setMp1Units(0);
			tcg.setMp2Units(0);
			tcg.setActualWorkHours(BigDecimal.ZERO);
			tcg.setIsActualWork(1);
			tcg.setIsForce(0);
			tcg.setIsTaxable(1);
			tcg.setIsBillable(1);
			tcg.setIsCompable(0);
			tcg.setIsHoliday(0);
			tcg.setIsPensionable(0);
			tcg.setIsVacation(0);
			tcg.setContractUnionScheduleOccupationId(null);
			
			timecardGrossList.add(tcg);	
		}
		
		timecardDay.setTimecardGrossList(timecardGrossList);
	}
	
	private void checkForOtRoundings(HtgTimecardDayDto timecardDay, List<TimecardGrossDto> timecardGrossList, int otRoundingMinutes) {

		int size = timecardGrossList.size() - 1;
		
		for (int i = size; i > 0; i--) {
			TimecardGrossDto tcg = timecardGrossList.get(i);
			
			if (tcg.getMultiplier().compareTo(new BigDecimal(100)) > 0 && tcg.getHours().compareTo(BigDecimal.ZERO) > 0) {
				BigDecimal roundedHours = roundHoursByPunchTime(tcg.getHours(), otRoundingMinutes);
				
				if (roundedHours.compareTo(tcg.getHours()) != 0) {
					tcg.setHours(roundedHours);
					
					tcg.setActualWorkHours(roundedHours);
					BigDecimal punchPayAmount = tcg.getMultiplier().divide(MULTIPLIER_100X, 6, RoundingMode.HALF_UP).multiply(tcg.getHours()).multiply(timecardDay.getHourlyPayRate());
					
					tcg.setGross(punchPayAmount.setScale(2, RoundingMode.HALF_UP));
				}
				
				BigDecimal roundedPensionHours = roundHoursByPunchTime(tcg.getPensionHours(), otRoundingMinutes);
				
				if (roundedPensionHours.compareTo(tcg.getPensionHours()) != 0) {
					tcg.setPensionHours(roundedPensionHours);
				}
				
				break;
			}
			
			
		}
		
		
	}
	private List<HtgDayPunchData> applyCdRule(HtgTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails, HtgTimecardDayDto tcd, HtgOtRule otRule, HtgCdRule cdRule, List<HtgDayPunchData> punchList, int dayIndex,Map<String,TcHtgLog> htgLog) throws Exception {
		String methodName=new Throwable().getStackTrace()[0].getMethodName();
		Date gDate = null;
		TcHtgLog logHtg=new TcHtgLog();
		try {
		logHtg.setBatchId(htgLog.get(htgLog.keySet().toArray()[0]).getBatchId());
		logHtg.setFirstName(CommonUtil.nullCheck(htgLog.get(htgLog.keySet().toArray()[0]).getFirstName()));
		logHtg.setHeaderId(tch.getTimecardHeaderId());
		logHtg.setLast4Ssn(CommonUtil.nullCheck(htgLog.get(htgLog.keySet().toArray()[0]).getLast4Ssn()));
		logHtg.setLastName(CommonUtil.nullCheck(htgLog.get(htgLog.keySet().toArray()[0]).getLastName()));
		logHtg.setMessage("applyCdRule starts");
		logHtg.setCreatedBy(Long.valueOf(htgLog.get(htgLog.keySet().toArray()[0]).getCreatedBy()));
		logHtg.setStep(methodName+"-starts");
		logHtg.setCreatedOn(new Date());
		htgLog.put(logHtg.getStep(),logHtg);
	
		try {
			gDate = sdf.parse(tcd.getGridDate());
		} catch(Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		boolean processDay = true;
		String prevDayWorkStatus = null;
		if (dayIndex > 0) {
			prevDayWorkStatus = tch.getTimecardDayList().get(dayIndex - 1).getWorkStatus();
		}
		
		
		if (tcd.getIsHoliday() == 1 
				&& ("HOA".equalsIgnoreCase(tcd.getWorkStatus()) ||  "IDLE".equalsIgnoreCase(tcd.getWorkStatus()))
				&& (cdRule.getMustWorkAfter() > 0 || cdRule.getMustWorkBefore() > 0)) {
			//Holiday not Worked with "Must Work Before/After" criteria
			String result = null;
			
			if (cdRule.getMustWorkBefore() > 0) {
				// One day vochure card.
				if (dayIndex == htgDetails.getFirstDayToCount() || htgDetails.getTimecardType().startsWith("1D")) {
					//Check has to be performed on prior TC
					result = workedBeforeAfterOK(htgDetails, tch, tcd, true, dayIndex);
					
					if (!"OK".equals(result)) {
						processDay = false;
						
						if ("NOTC".equals(result)) {
							tch.setIsSucces(1);
							tch.getMessageList().add(new MessageDto(0, "No prior Time Card - Holiday Not Worked does not qualify for pay/pension on " + sdfShort.format(gDate)));
						} else {
							tch.setIsSucces(1);
							tch.getMessageList().add(new MessageDto(0, result + " - Holiday Not Worked does not qualify for pay/pension on " + sdfShort.format(gDate)));
						}
					}
				} else if ((dayIndex == 2 || (dayIndex == htgDetails.getFirstDayToCount() + 1)) && cdRule.getMustWorkBefore() == 2) {
					
					if (PUNCH_TYPE_WORK.equalsIgnoreCase(prevDayWorkStatus)) {
						result = workedBeforeAfterOK(htgDetails, tch, tcd, true, dayIndex);
						
						if (!"OK".equals(result)) {
							processDay = false;
							
							if ("NOTC".equals(result)) {
								tch.setIsSucces(1);
								tch.getMessageList().add(new MessageDto(0, "No prior TC - Holiday Not Worked does not qualify for pay/pension on " + sdfShort.format(gDate)));
							} else {
								tch.setIsSucces(1);
								tch.getMessageList().add(new MessageDto(0, result + " Holiday Not Worked does not qualify for pay/pension on " + sdfShort.format(gDate)));
							}
						}
					} else {
						//This HNW does not qualify to be paid
						processDay = false;
						tch.setIsSucces(1);
						tch.getMessageList().add(new MessageDto(0, "Holiday Not Worked does not qualify for pay/pension on " + sdfShort.format(gDate)));
					}
				} else if (!((cdRule.getMustWorkBefore() == 1 || cdRule.getMustWorkBefore() == 2) 							
							&& (PUNCH_TYPE_WORK.equalsIgnoreCase(prevDayWorkStatus) || "HOA".equalsIgnoreCase(prevDayWorkStatus) || ("IDLE".equalsIgnoreCase(prevDayWorkStatus) && htgDetails.getIsOneIdleDayBreakWeek() == 1)))) {
					//Can check on this TC
					//This HNW does not qualify to be paid
					processDay = false;
					tch.setIsSucces(1);
					tch.getMessageList().add(new MessageDto(0, "Holiday Not Worked does not qualify for pay/pension on " + sdfShort.format(gDate)));
				}
			} 
			
			if (processDay && cdRule.getMustWorkAfter() > 0) {
				if ((dayIndex == 5 && cdRule.getMustWorkAfter() == 2)
					|| (dayIndex == 6 && cdRule.getMustWorkAfter() == 1)
					|| htgDetails.getTimecardType().startsWith("1D")) {
					//Check has to be performed on subsequent TC
					result = workedBeforeAfterOK(htgDetails, tch, tcd, false, dayIndex);
					
					if (!"OK".equals(result)) {
						processDay = false;
						
						if ("NOTC".equals(result)) {
							tch.setIsSucces(1);
							tch.getMessageList().add(new MessageDto(0, "Next TC not found - Holiday Not Worked qualification for pay/pension cannot be determined on " + sdfShort.format(gDate)));
						} else {
							tch.setIsSucces(1);
							tch.getMessageList().add(new MessageDto(0, "No work in range - Holiday Not Worked does not qualify for pay/pension on " + sdfShort.format(gDate)));
						}
					}
				} else if (!((cdRule.getMustWorkAfter() == 1 || cdRule.getMustWorkAfter() == 2) 							
						&& (PUNCH_TYPE_WORK.equalsIgnoreCase(tch.getTimecardDayList().get(dayIndex + 1).getWorkStatus()) 
								|| "HOA".equalsIgnoreCase(tch.getTimecardDayList().get(dayIndex + 1).getWorkStatus()) 
								|| ("IDLE".equalsIgnoreCase(tch.getTimecardDayList().get(dayIndex + 1).getWorkStatus()) && htgDetails.getIsOneIdleDayBreakWeek() == 1))
						&& (PUNCH_TYPE_WORK.equalsIgnoreCase(tch.getTimecardDayList().get(dayIndex + 2).getWorkStatus()) 
								|| "HOA".equalsIgnoreCase(tch.getTimecardDayList().get(dayIndex + 2).getWorkStatus()) 
								|| ("IDLE".equalsIgnoreCase(tch.getTimecardDayList().get(dayIndex + 2).getWorkStatus()) && htgDetails.getIsOneIdleDayBreakWeek() == 1)))) {
					//This HNW does not qualify to be paid
					processDay = false;
					tch.setIsSucces(1);
					tch.getMessageList().add(new MessageDto(0, "Holiday Not Worked does not qualify for pay/pension on " + sdfShort.format(gDate)));
				}
			}
		}
		
		
		
		if (processDay 
				&& !"HOLNOPAY".equalsIgnoreCase(tcd.getWorkStatus())
				&& (!"HOL".equalsIgnoreCase(tcd.getWorkStatus()) 
						|| htgDetails.getIsOnCallIndicator() == 0 
						|| (RATE_UNIT_WEEK.equals(tch.getRateUnit()) && tch.getGuaranteeDays() >= tcd.getGridConsecutiveDay())) ) {
			
			if (cdRule.getConsecutiveDayPayBandId() == null || cdRule.getConsecutiveDayPayBandId() < 0) {
				// No Pay Bands specified
				punchList = calculatedCd(tch, htgDetails, tcd, otRule, cdRule, punchList, dayIndex,htgLog);
			} else {
				//Pay Bands specified
			}
		}
		
		return punchList;
	}catch(Exception e) {
		TcHtgLog logHtgE=new TcHtgLog();
		logHtgE.setBatchId(htgLog.get(htgLog.keySet().toArray()[0]).getBatchId());
		logHtgE.setFirstName(CommonUtil.nullCheck(htgLog.get(htgLog.keySet().toArray()[0]).getFirstName()));
		logHtgE.setHeaderId(tch.getTimecardHeaderId());
		logHtgE.setLast4Ssn(CommonUtil.nullCheck(htgLog.get(htgLog.keySet().toArray()[0]).getLast4Ssn()));
		logHtgE.setLastName(CommonUtil.nullCheck(htgLog.get(htgLog.keySet().toArray()[0]).getLastName()));
		logHtgE.setMessage("applyCdRule ends with exception "+ExceptionUtils.getStackTrace(e));
		logHtgE.setCreatedBy(Long.valueOf(htgLog.get(htgLog.keySet().toArray()[0]).getCreatedBy()));
		logHtgE.setStep(methodName+"-ends");
		logHtgE.setCreatedOn(new Date());
		htgLog.put(logHtgE.getStep(),logHtgE);
		
		throw e;
	}
	}
	
	private List<HtgDayPunchData> calculatedCd(HtgTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails, HtgTimecardDayDto tcd, HtgOtRule otRule, HtgCdRule cdRule, List<HtgDayPunchData> punchList, int dayIndex,Map<String,TcHtgLog> htgLog) {
		String methodName=new Throwable().getStackTrace()[0].getMethodName();
		TcHtgLog logHtg=new TcHtgLog();
		try {
		logHtg.setBatchId(htgLog.get(htgLog.keySet().toArray()[0]).getBatchId());
		logHtg.setFirstName(CommonUtil.nullCheck(htgLog.get(htgLog.keySet().toArray()[0]).getFirstName()));
		logHtg.setHeaderId(tch.getTimecardHeaderId());
		logHtg.setLast4Ssn(CommonUtil.nullCheck(htgLog.get(htgLog.keySet().toArray()[0]).getLast4Ssn()));
		logHtg.setLastName(CommonUtil.nullCheck(htgLog.get(htgLog.keySet().toArray()[0]).getLastName()));
		logHtg.setMessage("calculatedCd starts");
		logHtg.setCreatedBy(Long.valueOf(htgLog.get(htgLog.keySet().toArray()[0]).getCreatedBy()));
		logHtg.setStep(methodName+"-starts");
		logHtg.setCreatedOn(new Date());
		htgLog.put(logHtg.getStep(),logHtg);
		String payCode = cdRule.getPayCode().toUpperCase();
		HtgDayPunchData punchData = punchList.get(0);
		
		htgDetails.setCdPayHours(BigDecimal.ZERO);
		
		if (StringUtils.isBlank(payCode) || STR_NONE.equalsIgnoreCase(payCode)) {
			if (TC_STATUS_TRAVEL.equalsIgnoreCase(tcd.getWorkStatus())) {
				BigDecimal origPunchTime = punchData.getPunchTime();
				htgDetails.setCdPayHours(origPunchTime);
				
				if (origPunchTime.compareTo(BigDecimal.ZERO) == 0) {
					payCode = PAY_CODE_GUAR;
					punchData.setPunchTime(htgDetails.getDailyGuaranteeHours());
					htgDetails.setCdPayHours(htgDetails.getDailyGuaranteeHours());
				}
				
				if (punchData.getPunchTime().compareTo(otRule.getTravelMinMultiplier()) < 0) {
					//Travel less than contract minimum
					if (!tch.getRateUnit().equals(RATE_UNIT_DAY) || htgDetails.getDailyGuaranteeHours().compareTo(BigDecimal.ONE) != 0) {
						punchData.setPunchTime(otRule.getTravelMinMultiplier());
						htgDetails.setCdPayHours(otRule.getTravelMinMultiplier());
					} else {
						htgDetails.setCdPayHours(punchData.getPunchTime());
					}
				} else if (otRule.getTravelMaxMultiplier().compareTo(BigDecimal.ZERO) != 0 && punchData.getPunchTime().compareTo(otRule.getTravelMaxMultiplier()) > 0) {
					//Travel exceeds contract maximum 
					punchData.setPunchTime(otRule.getTravelMaxMultiplier());
					htgDetails.setCdPayHours(otRule.getTravelMaxMultiplier());
				}
				
				//Special processing for Travel Days even when a CD Payment is not specified
				
				if (tcd.getIsHalfDay() == 1) {
					payCode = PAY_CODE_HALF;
					punchData.setPunchTime(punchData.getPunchTime().divide(NUMBER_2, 4, RoundingMode.HALF_UP));
				}
				
				if (origPunchTime.compareTo(BigDecimal.ZERO) > 0) {
					return punchList;
				}
			} else {
				return punchList;
			}
			
		}
		punchData.setPunchType(PUNCH_TYPE_WORK);
		
		if (payCode.startsWith(PENSION_CODE_FLAT)) {
			if (cdRule.getPayHours().compareTo(BigDecimal.ZERO) > 0) {
				punchData.setPunchTime(cdRule.getPayHours());
			}
			punchData.setMultiplier(MULTIPLIER_100X);
		} else if (payCode.startsWith("WG/3") 
				|| payCode.startsWith("WG/5") 
				|| payCode.startsWith("WG/6") 
				|| payCode.startsWith("WG/56") 
				|| payCode.startsWith("WG/12")) {
			// Already set the hourly rate.
			
		} else if (payCode.equalsIgnoreCase(PAY_CODE_GUAR) 
				|| payCode.equalsIgnoreCase(PAY_CODE_GUAR_1X) 
				|| payCode.equalsIgnoreCase(PAY_CODE_GUAR_1X_P) 
				|| payCode.equalsIgnoreCase(PAY_CODE_HALF)) {
			BigDecimal daysHours = BigDecimal.ZERO;
			
			if (htgDetails.getDailyGuaranteeHours().compareTo(BigDecimal.ZERO) > 0) {
				daysHours = htgDetails.getDailyGuaranteeHours();
			} else {
				daysHours = htgDetails.getDailyMinCall();
			}
			
			if (daysHours.compareTo(BigDecimal.ZERO) > 0) {
				if (PUNCH_TYPE_WORK.equalsIgnoreCase(tcd.getWorkStatus())) {
					punchData.setPunchTime(daysHours);
					htgDetails.setCdPayHours(daysHours);
				} else if (RATE_UNIT_WEEK.equals(htgDetails.getSumToTotal()) && daysHours.compareTo(otRule.getOtRuleMultiplierDetailList().get(0).getRuleHours()) > 0) {
					punchData.setPunchTime(otRule.getOtRuleMultiplierDetailList().get(0).getRuleHours());
					htgDetails.setCdPayHours(otRule.getOtRuleMultiplierDetailList().get(0).getRuleHours());
				} else {
					punchData.setPunchTime(daysHours);
					htgDetails.setCdPayHours(daysHours);
				}
			}
			
			if (payCode.equalsIgnoreCase(PAY_CODE_GUAR_1X)|| payCode.equalsIgnoreCase(PAY_CODE_GUAR_1X_P)) {
				punchData.setMultiplier(MULTIPLIER_100X);
			}
			
		} else if (payCode.startsWith("MC")) {
			/*if (htgDetails.getMinCallMap().get(tcd.getGridDate()).getMinimumCallHours().compareTo(punchData.getPunchTime()) > 0) {
				punchData.setPunchTime(tcd.getMinimumCallHours());
				htgDetails.setCdPayHours(punchData.getPunchTime());
			}*/
			punchData.setPunchTime(tcd.getMinimumCallHours());
			htgDetails.setCdPayHours(punchData.getPunchTime());
		} else {
			if (payCode.startsWith(PUNCH_TYPE_WORK) && punchData.getPunchTime().compareTo(BigDecimal.ZERO) > 0) {
				
				if (tcd.getWorkStatus().equals(TC_STATUS_TRAVEL)) {
					if (htgDetails.getTravelMinHours().compareTo(BigDecimal.ZERO) > 0 && htgDetails.getTravelMinHours().compareTo(punchData.getPunchTime()) > 0) {
						punchData.setPunchTime(htgDetails.getTravelMinHours());	
					} else if (htgDetails.getTravelMaxHours().compareTo(BigDecimal.ZERO) > 0 && htgDetails.getTravelMaxHours().compareTo(punchData.getPunchTime()) < 0) {
						punchData.setPunchTime(htgDetails.getTravelMaxHours());	 
					}
				}
				
				if (payCode.equalsIgnoreCase(PAY_CODE_WORK_1X)) {
					// WORK1 - Actual Hours all at 1X
					htgDetails.setCdPayHours(punchData.getPunchTime());
					punchData.setMultiplier(MULTIPLIER_100X);
				} else if (payCode.equalsIgnoreCase(PAY_CODE_WORKD) || payCode.equalsIgnoreCase(PAY_CODE_WORKG)) {
					// WORKD - Actual Hours using OT Grid of day
					// WORKG - Actual Hours using OT Grid (Day 1 - 5)
				} 
			}
		}
		
		
		if (htgDetails.getTimeRoundingDayMinutes() > 0) {
			punchData.setPunchTime(roundHoursByPunchTime(punchData.getPunchTime(), htgDetails.getTimeRoundingDayMinutes()));
		}
		
		if (tcd.getWorkStatus().equalsIgnoreCase(TC_STATUS_TRAVEL) && tcd.getIsHalfDay() == 0) { 
			if (htgDetails.getIsOnCallIndicator() == 1 && (RATE_UNIT_DAY.equals(tch.getRateUnit()) || RATE_UNIT_WEEK.equals(tch.getRateUnit()))) {
				//punchData.setPunchTime(BigDecimal.ONE);
				htgDetails.setCdPayHours(BigDecimal.ONE);
			} else {
				if (punchData.getPunchTime().compareTo(otRule.getTravelMinMultiplier()) < 0) {
					//Travel less than contract minimum
					if (!tch.getRateUnit().equals(RATE_UNIT_DAY) || htgDetails.getDailyGuaranteeHours().compareTo(BigDecimal.ONE) != 0) {
						punchData.setPunchTime(otRule.getTravelMinMultiplier());
						htgDetails.setCdPayHours(otRule.getTravelMinMultiplier());
					} else {
						htgDetails.setCdPayHours(punchData.getPunchTime());
					}
				} else if (otRule.getTravelMaxMultiplier().compareTo(BigDecimal.ZERO) != 0 && punchData.getPunchTime().compareTo(otRule.getTravelMaxMultiplier()) > 0) {
					//Travel exceeds contract maximum 
					punchData.setPunchTime(otRule.getTravelMaxMultiplier());
					htgDetails.setCdPayHours(otRule.getTravelMaxMultiplier());
				}
			}
			
			
			if (htgDetails.getTravelMaxHours().compareTo(BigDecimal.ZERO) > 0 && punchData.getPunchTime().compareTo(htgDetails.getTravelMaxHours()) > 0) {
				punchData.setPunchTime(htgDetails.getTravelMaxHours());
			} else if (htgDetails.getTravelMinHours().compareTo(BigDecimal.ZERO) > 0 &&  punchData.getPunchTime().compareTo(htgDetails.getTravelMinHours()) < 0) {
				punchData.setPunchTime(htgDetails.getTravelMinHours());
			}
			
		}
		
		if (punchData.getPunchTime().compareTo(BigDecimal.ZERO) > 0) {
			if (payCode.equals(PAY_CODE_FLAT_1X)
					|| payCode.equals(PAY_CODE_GUAR_1X)
					|| payCode.equals(PAY_CODE_GUAR_1X_P)
					|| payCode.equals("MC1X")) {
				// Don't use Grid and always 1X
				overrideMultiplier = 100;
				punchData.setMultiplier(MULTIPLIER_100X);
				if (payCode.equals(PAY_CODE_GUAR_1X_P)) {
					// TODO: Use check premium guarantee
				}
			} else if (payCode.equals(PAY_CODE_FLATD)) {
				// Don't use Grid, but first rate of day, e.g. 1X Days 1 - 5, 1.5X Day 6 and 2X Day 7
				// TODO: 
			}
		}
		
		//If using Grid Multipliers, distribute hours
		if (payCode.equalsIgnoreCase(PAY_CODE_GUAR)
				|| payCode.equalsIgnoreCase(PAY_CODE_MCALL)
				|| payCode.equalsIgnoreCase(PAY_CODE_MCALD)
				|| payCode.equalsIgnoreCase(PAY_CODE_FLATG)
				|| payCode.equalsIgnoreCase(PAY_CODE_FLATD)
				|| payCode.equalsIgnoreCase(PAY_CODE_WORKD) 
				|| payCode.equalsIgnoreCase(PAY_CODE_WORKG)
				|| payCode.equalsIgnoreCase(PAY_CODE_HALF)) {
			
			for (HtgDayPunchData htgDayPunchData : punchList) {
				htgDayPunchData.setIsCalculated(0);
			}
			
			
			punchList = applyOtRule(htgDetails, tcd, otRule, htgDetails.getMpRules().get(tcd.getGridDate()), htgDetails.getCodRules().get(tcd.getGridDate()),cdRule, punchList,htgLog);
			
			if (payCode.equalsIgnoreCase(PAY_CODE_HALF) || tcd.getIsHalfDay() == 1) {
				for (HtgDayPunchData htgDayPunchData : punchList) {
					htgDayPunchData.setPunchTime(htgDayPunchData.getPunchTime().divide(NUMBER_2, 4, RoundingMode.HALF_UP));
				}
				
				htgDetails.setCdPayHours(htgDetails.getCdPayHours().divide(NUMBER_2, 4, RoundingMode.HALF_UP));
			}
		}
		
		if (tcd.getWorkStatus().equalsIgnoreCase(TC_STATUS_TRAVEL) && tch.getRateUnit().equals(RATE_UNIT_WEEK) && otRule.getIsIncludeTravelInWorkTotal() == 1) {
			// TODO: hours, actual hours
		}
		
		return punchList;
	}catch(Exception e)
	{
		TcHtgLog logHtgE=new TcHtgLog();
		logHtgE.setBatchId(htgLog.get(htgLog.keySet().toArray()[0]).getBatchId());
		logHtgE.setFirstName(CommonUtil.nullCheck(htgLog.get(htgLog.keySet().toArray()[0]).getFirstName()));
		logHtgE.setHeaderId(tch.getTimecardHeaderId());
		logHtgE.setLast4Ssn(CommonUtil.nullCheck(htgLog.get(htgLog.keySet().toArray()[0]).getLast4Ssn()));
		logHtgE.setLastName(CommonUtil.nullCheck(htgLog.get(htgLog.keySet().toArray()[0]).getLastName()));
		logHtgE.setMessage("calculatedCd ends with Exception "+ExceptionUtils.getStackTrace(e));
		logHtgE.setCreatedBy(Long.valueOf(htgLog.get(htgLog.keySet().toArray()[0]).getCreatedBy()));
		logHtgE.setStep(methodName+"-ends");
		logHtgE.setCreatedOn(new Date());
		htgLog.put(logHtgE.getStep(),logHtgE);
		throw e;
	}
	}
	
	private String workedBeforeAfterOK(CrewTimeCardHtgDetails htgDetails, HtgTimecardHeaderDto tch, HtgTimecardDayDto tcd, boolean isBefore, int dayIndex) {
		
		String result = "OK";
		
		Map<String, Object> params = new HashMap<String, Object>();
		
		HtgCdRule cdRule = htgDetails.getCdRules().get(tcd.getGridDate());
		params.put("projectEmployeeId", tch.getProjectEmployeeId());
		params.put("timecardHeaderId", tch.getTimecardHeaderId());
		params.put("currentDay", tcd.getGridDate());
		params.put("idleAcceptable", cdRule.getIsIdleBeforeOrAfter());
		
		Integer priorWorkDays = null;
		if (isBefore) {
			priorWorkDays = htgCalculationDao.getDaysWorkedBeforeHNW(params);
		} else {
			priorWorkDays = htgCalculationDao.getDaysWorkedAfterHNW(params);
		}
		
		if (priorWorkDays == null) {
			//No TC with any entered days found
			result = "NOTC";
		} else {
			if (isBefore) {
				if (priorWorkDays > cdRule.getMustWorkBefore()) {
					if (cdRule.getIsIdleBeforeOrAfter() == 1) {
						result = "No work/idle in prior " + (priorWorkDays - 1) + " days";
					} else {
						result = "No work in prior " + (priorWorkDays - 1) + " days";
					}
				}
			} else {
				if (cdRule.getIsIdleBeforeOrAfter() == 1) {
					result = "No work/idle in following " + (priorWorkDays - 1) + " days";
				} else {
					result = "No work in following " + (priorWorkDays - 1) + " days";
				}
			}
		}
		return result;
	}

	// Based on rule set up, check meal penalties
	private void applyMealPenaltyRule(HtgTimecardHeaderDto tch, HtgMpRule mpRule, HtgOtRule otRule, List<HtgDayPunchData> dayPunchDataList
			, HtgTimecardDayDto tcd, CrewTimeCardHtgDetails crewTimeCardHtgDetails) throws Exception {
		Date gDate = null;

		try {
			gDate = sdf.parse(tcd.getGridDate());
		} catch(Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		// Iterate each each punch data and check for meal penalties.
		
		
		BigDecimal runningTotal = BigDecimal.ZERO;
		BigDecimal hoursSincePriorMeal = BigDecimal.ZERO, temp = BigDecimal.ZERO ;
		int totalMeals = 0, mealsWithPenalties = 0, occuredMealPenalities=0;
		HtgMpRuleDetail mealDetail = mpRule.getMealDetailList().get(0);
		int mealDetailIndex = 0;
		int mealNumber = 0;
		int isSecondHalfMP = 0;
		int isWeekChanged=tch.getIsWeekChanged();
		int startOfWeekIndex=0;
		for(int i=0; i<tch.getTimecardDayList().size(); i++) {
			HtgTimecardDayDto dto = tch.getTimecardDayList().get(i);
			if(!"".equalsIgnoreCase(CommonUtil.nullCheck(dto.getWorkStatus())) && CommonUtil.nullCheck(dto.getWorkStatus()).length()>0 
					&& dto.getActaulHours().compareTo(BigDecimal.ZERO)>0) {
				startOfWeekIndex=i;
				break;
			}
		}
		if(isWeekChanged==0 && tch.getTimecardDayList().indexOf(tcd)>0 
				&& (tcd.getGridConsecutiveDay()-tch.getTimecardDayList().get(tch.getTimecardDayList().indexOf(tcd)-1).getGridConsecutiveDay()<0
					|| (tcd.getGridConsecutiveDay()==1 &&
							tch.getTimecardDayList().get(tch.getTimecardDayList().indexOf(tcd)-1).getGridConsecutiveDay()==0) )) {		
			totalWeeklyMPs=0;
			tch.setTotalWeeklyMPs(totalWeeklyMPs);
			isWeekChanged=1;
			tch.setIsWeekChanged(isWeekChanged);
		}else if(isWeekChanged==1 && tch.getTimecardDayList().indexOf(tcd)>0 
				&& (tcd.getGridConsecutiveDay()-tch.getTimecardDayList().get(tch.getTimecardDayList().indexOf(tcd)-1).getGridConsecutiveDay()<0
						|| (tcd.getGridConsecutiveDay()==1 &&
								tch.getTimecardDayList().get(tch.getTimecardDayList().indexOf(tcd)-1).getGridConsecutiveDay()==0) )) {		
				totalWeeklyMPs=0;
				tch.setTotalWeeklyMPs(totalWeeklyMPs);
				isWeekChanged=1;
				tch.setIsWeekChanged(isWeekChanged);
		}else{
			if(tch.getTimecardDayList().get(startOfWeekIndex).getGridConsecutiveDay()>1  && isWeekChanged==0 && tch.getTotalWeeklyMPs()==0) {
				Integer weeklyMps = htgCalculationDao.getWeeklyMpsforTC(tch.getTimecardHeaderId(),tch.getProjectEmployeeId());
				totalWeeklyMPs= weeklyMps == null ? 0 : weeklyMps;
				tch.setTotalWeeklyMPs(totalWeeklyMPs);
			}else {
				totalWeeklyMPs=tch.getTotalWeeklyMPs();
			}
		}
		
		
		if (tch.getTimecardType().equals("1DSAG") && tcd.getIsNdb() == 1 && tcd.getNdbTimeIn().compareTo(BigDecimal.ZERO) == 0 && tcd.getNdbTimeOut().compareTo(BigDecimal.ZERO) == 0) {
			tch.setIsSucces(1);
			tch.getMessageList().add(new MessageDto(0, "NDB DOES NOT HAVE START AND END TIMES AND HAS BEEN IGNORED ON " + sdfShort.format(gDate)));
		}
		
		/*if (tch.getIsClientUser() != null && tch.getIsClientUser() == 1 && tch.getTimecardType().equals("CREW") && tcd.getIsNdb() == 1 && tcd.getNdbTimeIn().compareTo(BigDecimal.ZERO) == 0 && tcd.getNdbTimeOut().compareTo(BigDecimal.ZERO) == 0) {
			tch.setIsSucces(1);
			tch.getMessageList().add(new MessageDto(0, "NDB In/Out times are not entered " ));
		}*/
		
		for (HtgDayPunchData punchData : dayPunchDataList) {
			isSecondHalfMP = punchData.getIsSecondHalfMP();
			if(!PUNCH_TYPE_MEAL.equalsIgnoreCase(punchData.getPunchType())){
				runningTotal = runningTotal.add(punchData.getEndTime().subtract(punchData.getStartTime()));
			}
			if (PUNCH_TYPE_WORK_MEAL.equalsIgnoreCase(punchData.getPunchType()) || PUNCH_TYPE_MEAL.equalsIgnoreCase(punchData.getPunchType())) {
				
				if (totalMeals == 0 || mpRule.getIsMeal2SameAsMeal1() == 1) {
					mealDetailIndex = 0;
				} else {
					mealDetailIndex = 1;
				}
				totalMeals++;
				
				mealDetail = mpRule.getMealDetailList().get(mealDetailIndex);
				
				// IF NDB Adjust meal hours 
				if (totalMeals == 1 && tcd.getIsNdb() == 1) {
					// If employee starts work after NDB - ignore					
					if (!(tcd.getNdbTimeIn().compareTo(BigDecimal.ZERO) > 0 
							&& tcd.getNdbTimeIn().compareTo(tcd.getTimeIn()) < 0 
							&& (tcd.getSagMakeUpWardToIn().compareTo(BigDecimal.ZERO) == 0 || tcd.getNdbTimeIn().compareTo(tcd.getSagMakeUpWardToIn()) < 0))) {
						
						if (tcd.getNdbTimeOut().compareTo(BigDecimal.ZERO) == 0
								|| mpRule.getNdbCutoffInterval().compareTo(BigDecimal.ZERO) == 0
								|| tcd.getNdbTimeOut().subtract(tcd.getTimeIn()).compareTo(mpRule.getNdbCutoffInterval()) < 0) {
							
							if (tcd.getNdbTimeIn().compareTo(BigDecimal.ZERO) > 0) {
								//When NDB "In Time" specified, then reduce time
								if (tcd.getSagMakeUpWardToIn().compareTo(BigDecimal.ZERO) != 0) {
									temp = tcd.getNdbTimeIn().subtract(tcd.getSagMakeUpWardToIn());
								}
								else {
									temp = tcd.getNdbTimeIn().subtract(tcd.getTimeIn());
								}
								if (!tch.getTimecardType().equals("1DSAG")) {    
									hoursSincePriorMeal = hoursSincePriorMeal.subtract(temp);
									if(isSecondHalfMP==0) {
										runningTotal = runningTotal.subtract(temp);
                                    }
								} 
							} else if (!tch.getTimecardType().equals("1DSAG")) { 
								hoursSincePriorMeal = BigDecimal.ZERO; 
							}
							if(tch.getTimecardType().equals("1DSAG") && tcd.getNdbTimeIn().compareTo(BigDecimal.ZERO) > 0 && tcd.getNdbTimeOut().compareTo(BigDecimal.ZERO) > 0
									&& (mpRule.getNdbCutoffInterval().compareTo(BigDecimal.ZERO) == 0 ||
											tcd.getNdbTimeOut().subtract(tcd.getTimeIn()).compareTo(mpRule.getNdbCutoffInterval()) < 0 ) ){
								
								hoursSincePriorMeal = hoursSincePriorMeal.subtract(tcd.getNdbTimeIn().subtract(tcd.getTimeIn()));
							}
						} else {
							tch.setIsSucces(1);
							tch.getMessageList().add(new MessageDto(0, "NDB does not occur within permitted interval (" + mpRule.getNdbCutoffInterval() + ") and has been ignored on " + sdfShort.format(gDate)));
						}
						
					}
					
					
					
				} 
				
			
				
				if (hoursSincePriorMeal.compareTo(mealDetail.getElapsedMaxHours()) > 0
						&& ((totalMeals == 1 && tcd.getIsWaiveMp1() == 0) || (totalMeals > 1 && tcd.getIsWaiveMp2() == 0))) {
					// Calculate MPs unless Waived
					
					boolean isApplyMp = true;
					
					if (!tch.getTimecardType().equals("1DSAG")) {
						if (totalMeals == 1) {
							if (mpRule.getGracePeriod() > 0
								&& tcd.getIsApplyGracePeriod1() == 1
								&& hoursSincePriorMeal.subtract(mealDetail.getElapsedMaxHours()).compareTo(new BigDecimal(mpRule.getGracePeriod()).divide(MINUTES_IN_HOUR, 4, RoundingMode.HALF_UP)) <= 0) {
								isApplyMp = false;
								tch.setIsSucces(1);
								tch.getMessageList().add(new MessageDto(0, "Meal " + totalMeals + " - Meal Penalties waived as within Grace Period on " + sdfShort.format(gDate)));
							}
						} else {
							if (mpRule.getIsGracePeriod2Diff() == 1) {
								//Subsequent Meals
								//Use Second Grace Period 
								if (mpRule.getGracePeriod2() > 0 
										&& tcd.getIsApplyGracePeriod2() == 1
										&& hoursSincePriorMeal.subtract(mealDetail.getElapsedMaxHours()).compareTo(new BigDecimal(mpRule.getGracePeriod2()).divide(MINUTES_IN_HOUR, 4, RoundingMode.HALF_UP)) <= 0) {
									isApplyMp = false;
									tch.setIsSucces(1);
									tch.getMessageList().add(new MessageDto(0, "Meal " + totalMeals + " - Meal Penalties waived as within Second Grace Period on " + sdfShort.format(gDate)));
								} 
							} else {
								if (mpRule.getGracePeriod() > 0 && tcd.getIsApplyGracePeriod2() == 1
									&& hoursSincePriorMeal.subtract(mealDetail.getElapsedMaxHours()).compareTo(new BigDecimal(mpRule.getGracePeriod()).divide(MINUTES_IN_HOUR, 4, RoundingMode.HALF_UP)) <= 0) {
									//Use First Grace Period as a second Grace Period has not been defined 
									isApplyMp = false;
									tch.setIsSucces(1);
									tch.getMessageList().add(new MessageDto(0, "Meal " + totalMeals + " - Meal Penalties waived as within Grace Period on " + sdfShort.format(gDate)));
								} 
							}
						}
					}
					
					if (crewTimeCardHtgDetails.getIsAllowWalkingMeal() == 1) {
						if (hoursSincePriorMeal.compareTo(mealDetail.getElapsedMaxHours()) > 0 && mpRule.getLastMealWalkingAllowed() == 1 
								&& ((totalMeals > 1 && tcd.getIsWalkingMeal1() == 1) 
										|| (totalMeals > 1 && tcd.getIsWalkingMeal2() == 1 && crewTimeCardHtgDetails.getIsCommercialCard() == 1) 
										|| (totalMeals > 1 && tcd.getIsWalkingMeal2() == 1))) { 
							if (mpRule.getLastMealWalkingGracePeriod().compareTo(BigDecimal.ZERO) > 0 
									&& hoursSincePriorMeal.subtract(mealDetail.getElapsedMaxHours()).compareTo(
											mpRule.getLastMealWalkingGracePeriod().divide(MINUTES_IN_HOUR, 4, RoundingMode.HALF_UP)) <= 0) {
								// Walking Meal in effect, meals must be paid
								tch.getMessageList().add(new MessageDto(0, "Walking Meal in effect on " + tcd.getGridDate()));
								hoursSincePriorMeal = BigDecimal.ZERO;
							} else if (mpRule.getLastMealWalkingGracePeriod().compareTo(BigDecimal.ZERO) > 0) {
								tch.getMessageList().add(new MessageDto(0, "Walking Meal " + totalMeals + " is ignored - outside of Walking grace period on " + tcd.getGridDate()));
							}
						}
					}
					
					if (isApplyMp) {
						// Calculate meal penalty
						occuredMealPenalities = mealDetailIndex==0 ? tcd.getMeal1Units() : tcd.getMeal2Units();
						mealsWithPenalties = calcMealPenalties(tch, mpRule, otRule, mealDetailIndex, tcd, hoursSincePriorMeal, mealsWithPenalties, mealNumber, runningTotal, tch.getIsPayPremiumOt(),isSecondHalfMP,crewTimeCardHtgDetails);
						totalWeeklyMPs = tch.getTotalWeeklyMPs()-occuredMealPenalities;
						/*if(mealDetailIndex==0){
							totalWeeklyMPs =+ tcd.getMeal1Units()-occuredMealPenalities;
						}else {
							totalWeeklyMPs =+ tcd.getMeal2Units()-occuredMealPenalities;
						}*/			
					}
				}
				hoursSincePriorMeal = BigDecimal.ZERO;
				mealNumber++;
				if(isSecondHalfMP==0){
					runningTotal=runningTotal.add(temp);
				}
			} else {
				// Calculate hours before meal
				// TODO: Check the functionality of meal cancelled;
				if (punchData.getIsMealCancelled() == 1) {
					hoursSincePriorMeal = BigDecimal.ZERO;
				} else if ((punchData.getIsActualWork() == 1 || (punchData.getIsTravel() == 1 && mpRule.getIsPortalToPortal() == 1))
						&& (punchData.getIsTravel() == 0 || mpRule.getIsPortalToPortal() == 1) && punchData.getIsLongMeal() == 0) {
					//Use Set Dismissal time for calculating MPs
					BigDecimal punchTime = punchData.getEndTime().subtract(punchData.getStartTime());
					if (punchData.getEndTime().compareTo(tcd.getTimeOut()) == 0 && tcd.getTimeSetDismissal().compareTo(BigDecimal.ZERO) > 0 
							&& tcd.getTimeSetDismissal().compareTo(tcd.getTimeOut()) > 0)  {
						hoursSincePriorMeal = hoursSincePriorMeal.add(punchData.getPunchTime().add(tcd.getTimeSetDismissal()).subtract(tcd.getTimeOut()));
					} else {
						hoursSincePriorMeal = hoursSincePriorMeal.add(punchTime);
					}
				}
					
			}
		}	
		// If employee has not taken any meals through the day.
		if (totalMeals == 0
				&& tcd.getIsWaiveMp1() == 0
				&& hoursSincePriorMeal.compareTo(mealDetail.getElapsedMaxHours()) > 0
				&& mealDetail.getElapsedMaxHours().compareTo(BigDecimal.ZERO) > 0) {
			
			//If employee starts work after NDB - ignore 
			if (!(tcd.getNdbTimeIn().compareTo(BigDecimal.ZERO) > 0 && tcd.getIsNdb() == 1 
						&& (tcd.getNdbTimeIn().compareTo(tcd.getTimeIn()) < 0 
						&& (tcd.getSagMakeUpWardToIn().compareTo(BigDecimal.ZERO) == 0 || tcd.getNdbTimeIn().compareTo(tcd.getSagMakeUpWardToIn()) < 0)))) {
				//If Non-Deductible Breakfast entered, adjust hours 
				if (tcd.getNdbTimeOut().compareTo(BigDecimal.ZERO) == 0
						|| mpRule.getNdbCutoffInterval().compareTo(BigDecimal.ZERO) == 0
						|| tcd.getNdbTimeOut().subtract(tcd.getTimeIn()).compareTo(mpRule.getNdbCutoffInterval()) < 0) {
					
					if (tcd.getIsNdb() == 1) {
						//When NDB "In Time" specified, then reduce time
						if (tcd.getNdbTimeIn().compareTo(BigDecimal.ZERO)  > 0) {
							if (tcd.getSagMakeUpWardToIn().compareTo(BigDecimal.ZERO) != 0) {
								temp = tcd.getNdbTimeIn().subtract(tcd.getSagMakeUpWardToIn());
							}
							else {
								temp = tcd.getNdbTimeIn().subtract(tcd.getTimeIn());
							}
							if (!tch.getTimecardType().equals("1DSAG")) { 
								hoursSincePriorMeal = hoursSincePriorMeal.subtract(temp);
							}
						} 
						else if (!tch.getTimecardType().equals("1DSAG")) { 
							hoursSincePriorMeal = BigDecimal.ZERO; 
						}
						
						if(tch.getTimecardType().equals("1DSAG") && tcd.getNdbTimeIn().compareTo(BigDecimal.ZERO) > 0 && tcd.getNdbTimeOut().compareTo(BigDecimal.ZERO) > 0
								&& tcd.getNdbTimeOut().subtract(tcd.getTimeIn()).compareTo(mpRule.getNdbCutoffInterval()) <= 0
								&& tcd.getNdbTimeIn().compareTo(tcd.getTimeIn()) > 0) {
							
							hoursSincePriorMeal = hoursSincePriorMeal.subtract(tcd.getNdbTimeIn().subtract(tcd.getTimeIn()));
						}
					} 
				} else  {
					tch.setIsSucces(1);
					tch.getMessageList().add(new MessageDto(0, "NDB does not occur within permitted interval (" + mpRule.getNdbCutoffInterval() + ") and has been ignored on " + sdfShort.format(gDate)));
				}
				
				temp = BigDecimal.ZERO;
				// If wrap period
				if (tcd.getIsWalkingMeal2() == 0 && (tcd.getIsApplyWrapPeriod() == 1 || tcd.getIsAutoApplyWrapGrace() == 1)
						&& mpRule.getGracePeriod() > 0) {
					temp = new BigDecimal(mpRule.getGracePeriod()).divide(MINUTES_IN_HOUR, 4, RoundingMode.HALF_UP);
					temp = temp.add(mealDetail.getElapsedMaxHours());
				} else {
					temp = mealDetail.getElapsedMaxHours();
				}
				
				if (temp.compareTo(BigDecimal.ZERO) == 0) {
					temp = mealDetail.getElapsedMaxHours();
				}
				
				// Check for walking meal 				
				if (crewTimeCardHtgDetails.getIsAllowWalkingMeal() == 1) {
					if (hoursSincePriorMeal.compareTo(temp) > 0 && mpRule.getLastMealWalkingAllowed() == 1 
							&& ((totalMeals > 1 && tcd.getIsWalkingMeal1() == 1) 
									|| (totalMeals > 1 && tcd.getIsWalkingMeal2() == 1 && crewTimeCardHtgDetails.getIsCommercialCard() == 1) 
									|| (totalMeals > 1 && tcd.getIsWalkingMeal2() == 1))) { 
						if (mpRule.getLastMealWalkingGracePeriod().compareTo(BigDecimal.ZERO) > 0 
								&& hoursSincePriorMeal.subtract(temp).compareTo(
										mpRule.getLastMealWalkingGracePeriod().divide(MINUTES_IN_HOUR, 4, RoundingMode.HALF_UP)) <= 0) {
							// Walking Meal in effect, meals must be paid
							tch.getMessageList().add(new MessageDto(0, "Walking Meal in effect on " + tcd.getGridDate()));
							hoursSincePriorMeal = BigDecimal.ZERO;
						} else if (mpRule.getLastMealWalkingGracePeriod().compareTo(BigDecimal.ZERO) > 0) {
							tch.getMessageList().add(new MessageDto(0, "Walking Meal " + totalMeals + " is ignored - outside of Walking grace period on " + tcd.getGridDate()));
						}
					}
				}
				
				if (hoursSincePriorMeal.compareTo(temp) < 0 && tcd.getIsApplyWrapPeriod() == 1) {
					tch.setIsSucces(1);
					tch.getMessageList().add(new MessageDto(0, "Meal Penalty waived as within Wrap Period on " + sdfShort.format(gDate)));
				} else {
					occuredMealPenalities = tcd.getMeal1Units();
					mealsWithPenalties = calcMealPenalties(tch, mpRule, otRule, 0, tcd, hoursSincePriorMeal, mealsWithPenalties, mealNumber, runningTotal, tch.getIsPayPremiumOt(),isSecondHalfMP,crewTimeCardHtgDetails);
					totalWeeklyMPs = tch.getTotalWeeklyMPs()-occuredMealPenalities;
				}
			} 
		} else if (totalMeals > 0) {
			mealDetailIndex = mpRule.getIsMeal2SameAsMeal1()==1 ? 0 : 1;
			mealDetail = mpRule.getMealDetailList().get(mealDetailIndex);
			
			if(tcd.getIsWaiveMp2() == 0
			   && hoursSincePriorMeal.compareTo(mealDetail.getElapsedMaxHours()) > 0
			   && mealDetail.getElapsedMaxHours().compareTo(BigDecimal.ZERO) > 0) {
				
				temp = BigDecimal.ZERO;
				if (tcd.getIsWalkingMeal2() == 0 && (tcd.getIsApplyWrapPeriod() == 1 || TC_TYPE_VENUE.equalsIgnoreCase(crewTimeCardHtgDetails.getTimecardType())) && mpRule.getWrapGracePeriod() > 0) {
					temp = new BigDecimal(mpRule.getWrapGracePeriod()).divide(MINUTES_IN_HOUR, 4, RoundingMode.HALF_UP);
					temp = temp.add(mealDetail.getElapsedMaxHours());
				} else {
					temp = temp.add(mealDetail.getElapsedMaxHours());
				}
				
				if (temp.compareTo(BigDecimal.ZERO) == 0) {
					temp = mealDetail.getElapsedMaxHours();
				}
				
				
				// Check for walking meal 			
				if (crewTimeCardHtgDetails.getIsAllowWalkingMeal() == 1) {
					if (hoursSincePriorMeal.compareTo(temp) > 0 && mpRule.getLastMealWalkingAllowed() == 1 
							&& ((totalMeals == 1 && tcd.getIsWalkingMeal1() == 1) 
									|| (totalMeals >= 1 && tcd.getIsWalkingMeal2() == 1 && crewTimeCardHtgDetails.getIsCommercialCard() == 1) 
									|| (totalMeals >= 1 && tcd.getIsWalkingMeal2() == 1))) { 
						if (mpRule.getLastMealWalkingGracePeriod().compareTo(BigDecimal.ZERO) > 0 
								&& hoursSincePriorMeal.subtract(temp).compareTo(
										mpRule.getLastMealWalkingGracePeriod().divide(MINUTES_IN_HOUR, 4, RoundingMode.HALF_UP)) <= 0) {
							// Walking Meal in effect, meals must be paid
							tch.getMessageList().add(new MessageDto(0, "Walking Meal in effect on " + tcd.getGridDate()));
							hoursSincePriorMeal = BigDecimal.ZERO;
						} else if (mpRule.getLastMealWalkingGracePeriod().compareTo(BigDecimal.ZERO) > 0) {
							tch.getMessageList().add(new MessageDto(0, "Walking Meal " + totalMeals + " is ignored - outside of Walking grace period on " + tcd.getGridDate()));
						}
					}
				}
				
				if (hoursSincePriorMeal.compareTo(temp) <= 0) {
					// TODO : Check for supress mp logic
					if (tcd.getIsApplyWrapPeriod() == 1) {
						// TODO - Warning message -  Meal Penalties waived as within Wrap Period on #12554
						tch.setIsSucces(1);
						tch.getMessageList().add(new MessageDto(0, "Meal "+ totalMeals +" - Meal Penalties waived as within Wrap Period on " + sdfShort.format(gDate)));
					}
					return;
				}
				
				// Check for French hours
				
				// TODO: Add French hour logic
				
				// TODO: Add walking meal functionality;
				
				if (mpRule.getIsMeal2SameAsMeal1() != 1) {
					mealDetailIndex = 1;
				}
				
				//totalWeeklyMPs = tcd.getMeal1Units()+tcd.getMeal2Units();
				occuredMealPenalities = totalWeeklyMPs;
				if (!tch.getTimecardType().equals("1DSAG")) {
				    isSecondHalfMP = 1;
				}
				mealsWithPenalties = calcMealPenalties(tch, mpRule, otRule, mealDetailIndex, tcd, hoursSincePriorMeal, mealsWithPenalties, mealNumber, runningTotal, tch.getIsPayPremiumOt(), isSecondHalfMP,crewTimeCardHtgDetails);
				totalWeeklyMPs = tch.getTotalWeeklyMPs();
				/*if(mealDetailIndex==0){
					totalWeeklyMPs =+ tcd.getMeal1Units()-occuredMealPenalities;
				}else {
					totalWeeklyMPs =+ tcd.getMeal2Units()-occuredMealPenalities;
				}*/
			}
		}
			
		crewTimeCardHtgDetails.setTotalWeeklyMPs(tch.getTotalWeeklyMPs());
	}
	
	// Calculates Meal penalties based on rule setup 
	public int calcMealPenalties(HtgTimecardHeaderDto tch,  HtgMpRule mpRule, HtgOtRule otRule, int mealDetailIndex, HtgTimecardDayDto tcd, BigDecimal hoursSincePriorMeal, int mealsWithPenalties, 
			int mealNumber, BigDecimal runningTime, int isPayPremiumOt, int isSecondHalfMP, CrewTimeCardHtgDetails crewTimeCardHtgDetails) {
		commonDao.saveAPILog("calcMealPenalties", "HtgServiceImpl : calcMealPenalties method starts with ", "tch:"+tch.getTimecardHeaderId()+" " , "");
		BigDecimal temp = BigDecimal.ZERO;
		HtgMpRuleDetail mealDetail=null;
		List<HtgMpRuleDetail> dailyRuleDetails = mpRule.getMealDetailList().stream()
				.filter(e -> e.getIsWeeklyMeal()==0).collect(Collectors.toList());
		Collections.sort(dailyRuleDetails, (r1, r2) ->  r1.getMealNumber()-r2.getMealNumber());
		
		List<HtgMpRuleDetail> weeklyRuleDetails = mpRule.getMealDetailList().stream()
											.filter(e -> e.getIsWeeklyMeal()==1).collect(Collectors.toList());
		Collections.sort(weeklyRuleDetails, (r1, r2) ->  r1.getMealNumber()-r2.getMealNumber());
		
		int isWeeklyMeal1DetailsSet=0, isWeeklyMeal2DetailsSet=0, isWeeklyMeal3DetailsSet=0;
		
		BigDecimal weeklyMps = new BigDecimal(totalWeeklyMPs+1);
		BigDecimal excess = BigDecimal.ZERO;
		BigDecimal currentTime = BigDecimal.ZERO;
		if(totalWeeklyMPs>0 && weeklyRuleDetails.size()>0 && weeklyMps.compareTo(weeklyRuleDetails.get(2).getElapsedMinMPs())>=0
				&& weeklyMps.compareTo(weeklyRuleDetails.get(2).getElapsedMaxMPs())<=0) {
			commonDao.saveAPILog("calcMealPenalties", "HtgServiceImpl : calcMealPenalties method with weekluRuleDetails 2 ", "tch:"+tch.getTimecardHeaderId()+" " , "");
			mealDetail = weeklyRuleDetails.get(2);
			excess = hoursSincePriorMeal.subtract(mealDetail.getElapsedMaxHours());
			currentTime = runningTime.subtract(excess);
			isWeeklyMeal3DetailsSet=1;
		}else if(totalWeeklyMPs>0 && weeklyRuleDetails.size()>0 && weeklyMps.compareTo(weeklyRuleDetails.get(1).getElapsedMinMPs())>=0
				&& weeklyMps.compareTo(weeklyRuleDetails.get(1).getElapsedMaxMPs())<=0){
			commonDao.saveAPILog("calcMealPenalties", "HtgServiceImpl : calcMealPenalties method with weekluRuleDetails 1 ", "tch:"+tch.getTimecardHeaderId()+" " , "");
			mealDetail = weeklyRuleDetails.get(1);
			excess = hoursSincePriorMeal.subtract(mealDetail.getElapsedMaxHours());
			currentTime = runningTime.subtract(excess);
			isWeeklyMeal2DetailsSet=1;
		}else if (totalWeeklyMPs>0 && weeklyRuleDetails.size()>0 && weeklyMps.compareTo(weeklyRuleDetails.get(0).getElapsedMinMPs())>=0
				&& weeklyMps.compareTo(weeklyRuleDetails.get(0).getElapsedMaxMPs())<=0) {
			commonDao.saveAPILog("calcMealPenalties", "HtgServiceImpl : calcMealPenalties method with weekluRuleDetails 0 ", "tch:"+tch.getTimecardHeaderId()+" " , "");
			mealDetail = weeklyRuleDetails.get(0);
			excess = hoursSincePriorMeal.subtract(mealDetail.getElapsedMaxHours());
			currentTime = runningTime.subtract(excess);
			isWeeklyMeal1DetailsSet=1;
		}else {
			commonDao.saveAPILog("calcMealPenalties", "HtgServiceImpl : calcMealPenalties method with weekluRuleDetails else block ", "tch:"+tch.getTimecardHeaderId()+" " , "");
			mealDetail = dailyRuleDetails.get(mealDetailIndex);
			excess = hoursSincePriorMeal.subtract(mealDetail.getElapsedMaxHours());
			currentTime = runningTime.subtract(excess);
		}
		
		// Calculate meal penalties based on MP rule.
		BigDecimal mpAmount = BigDecimal.ZERO;
		int meal1UsedInterals = 0, meal2UsedInterals = 0;
		int meal1Numbers = 0, meal2Numbers = 0;
		int elaspedMealPenalties=totalWeeklyMPs;
		
		// No MAX Hours and already reached maximum meal penalties
		if (mealDetail.getElapsedMaxHours().compareTo(BigDecimal.ZERO) <= 0 || (mpRule.getMaximumMealsWithPenalty() > 0 && mealsWithPenalties >= mpRule.getMaximumMealsWithPenalty())) {
			 return mealsWithPenalties;
		}
		
		List<HtgMpRuleDetailIntervals> intervalList = mealDetail.getIntervalList();
		
		BigDecimal interval = new BigDecimal(mpRule.getIntervalMinutes()).divide(MINUTES_IN_HOUR, 4, RoundingMode.HALF_UP);
		BigDecimal interval2 = new BigDecimal(mpRule.getIntervalMinutes2()).divide(MINUTES_IN_HOUR, 4, RoundingMode.HALF_UP);
	//	excess = hoursSincePriorMeal.subtract(mealDetail.getElapsedMaxHours());
	//	currentTime = runningTime.subtract(excess);
		BigDecimal invadedTime = excess;
		BigDecimal goldHours = BigDecimal.ZERO;
		BigDecimal currentMultiplier = BigDecimal.ZERO;
		BigDecimal goldTime = BigDecimal.ZERO;
		int k = 0;
		boolean isFirstInterval = true;
		
		if (tch.getTimecardType().equals("1DSAG")) {
			int minutes = 0, graceMinutes = 0, totalInvadedMinutes = 0;
			int invadedMinutes = DateUtil.convertTenthOfHourToMinutes(invadedTime);
			
			if (isSecondHalfMP == 1 && tcd.getIsApplyWrapPeriod() == 1) {
				graceMinutes = mpRule.getWrapGracePeriod();
			}
			else if (isSecondHalfMP == 0 && tcd.getIsApplyGracePeriod1() == 1) {
				graceMinutes = mpRule.getGracePeriod();
			}
			minutes = graceMinutes;
			totalInvadedMinutes = invadedMinutes - minutes;
			excess = DateUtil.convertTenthOfMinutesToHours(totalInvadedMinutes);
		}
		if (isSecondHalfMP==1 && crewTimeCardHtgDetails.getIsGoldTimeSupported() == 1
				&& otRule.getIsGoldOnElapsed() == 1
				&& otRule.getGoldTimeAfterHours().compareTo(BigDecimal.ZERO) > 0
				&& crewTimeCardHtgDetails.getTotalHours().compareTo(otRule.getGoldTimeAfterHours()) > 0) {
			goldHours = crewTimeCardHtgDetails.getTotalHours().subtract(otRule.getGoldTimeAfterHours());
			goldTime=goldHours;
		}
		while (excess.compareTo(BigDecimal.ZERO) > 0) {
			if(weeklyRuleDetails!=null && weeklyRuleDetails.size()>0) {
				if(weeklyRuleDetails.get(2).getElapsedMinHours().compareTo(BigDecimal.ZERO)>0 && elaspedMealPenalties>totalWeeklyMPs
						&& (new BigDecimal(elaspedMealPenalties+1).compareTo(weeklyRuleDetails.get(2).getElapsedMinMPs())>=0 
								&& new BigDecimal(elaspedMealPenalties).compareTo(weeklyRuleDetails.get(2).getElapsedMaxMPs())<=0)
						&& isWeeklyMeal3DetailsSet==0) {
					commonDao.saveAPILog("calcMealPenalties", "HtgServiceImpl : calcMealPenalties method with excess weekluRuleDetails 2 ", "tch:"+tch.getTimecardHeaderId()+" " , "");
					mealDetail = weeklyRuleDetails.get(2);
					intervalList = mealDetail.getIntervalList();
					excess = hoursSincePriorMeal.subtract(mealDetail.getElapsedMaxHours())
							.subtract(new BigDecimal(elaspedMealPenalties-totalWeeklyMPs).multiply(interval));
					currentTime = runningTime.subtract(excess);
					invadedTime = excess;
					meal1UsedInterals=0;
					k = 0;
					isWeeklyMeal3DetailsSet=1;
					
				}else if(weeklyRuleDetails.get(1).getElapsedMinHours().compareTo(BigDecimal.ZERO)>0 && elaspedMealPenalties>totalWeeklyMPs
						&& (new BigDecimal(elaspedMealPenalties+1).compareTo(weeklyRuleDetails.get(1).getElapsedMinMPs())>=0 
								&& new BigDecimal(elaspedMealPenalties).compareTo(weeklyRuleDetails.get(1).getElapsedMaxMPs())<=0)
						&& isWeeklyMeal2DetailsSet==0) {
					commonDao.saveAPILog("calcMealPenalties", "HtgServiceImpl : calcMealPenalties method with excess weekluRuleDetails 1 ", "tch:"+tch.getTimecardHeaderId()+" " , "");
					mealDetail = weeklyRuleDetails.get(1);
					intervalList = mealDetail.getIntervalList();
					excess = hoursSincePriorMeal.subtract(mealDetail.getElapsedMaxHours())
							.subtract(new BigDecimal(elaspedMealPenalties-totalWeeklyMPs).multiply(interval));
					currentTime = runningTime.subtract(excess);
					invadedTime = excess;
					meal2UsedInterals=0;
					k = 0;
					isWeeklyMeal2DetailsSet=1;
					
				}else if (weeklyRuleDetails.get(0).getElapsedMinHours().compareTo(BigDecimal.ZERO)>0 && elaspedMealPenalties>totalWeeklyMPs
						&& (new BigDecimal(elaspedMealPenalties+1).compareTo(weeklyRuleDetails.get(0).getElapsedMinMPs())>=0 
								&& new BigDecimal(elaspedMealPenalties).compareTo(weeklyRuleDetails.get(0).getElapsedMaxMPs())<=0)
						&& isWeeklyMeal1DetailsSet==0) {
					commonDao.saveAPILog("calcMealPenalties", "HtgServiceImpl : calcMealPenalties method with excess weekluRuleDetails 0 ", "tch:"+tch.getTimecardHeaderId()+" " , "");
					mealDetail = weeklyRuleDetails.get(0);
					intervalList = mealDetail.getIntervalList();
					excess = hoursSincePriorMeal.subtract(mealDetail.getElapsedMaxHours())
							.subtract(new BigDecimal(elaspedMealPenalties-totalWeeklyMPs).multiply(interval));
					currentTime = runningTime.subtract(excess);
					invadedTime = excess;
					meal1UsedInterals=0;
					k = 0;
					isWeeklyMeal1DetailsSet=1;
				}
			}

			// Check for maximum intervals of meals
			if (mealDetailIndex == 0 || mpRule.getIsMeal2SameAsMeal1() == 1) {
				if (meal1UsedInterals < mealDetail.getIntervalXMax() || mealDetail.getIntervalXMax() == 0) {
					meal1UsedInterals++;
				} else {
					break;
				}
			} else {
				if (meal2UsedInterals < mealDetail.getIntervalXMax() || mealDetail.getIntervalXMax() == 0) {
					meal2UsedInterals++;
				} else {
					break;
				}
			}
			
			if (mealNumber == 0) {
				meal1Numbers++;
				elaspedMealPenalties++;
			} else {
				meal2Numbers++;
				elaspedMealPenalties++;
			}
			commonDao.saveAPILog("calcMealPenalties", "HtgServiceImpl : calcMealPenalties method with intervalList " + intervalList, "tch:"+tch.getTimecardHeaderId()+" " , "");
			excess = excess.subtract(interval);
			String intervalCode = intervalList.get(k).getIntervalCode();
			commonDao.saveAPILog("calcMealPenalties", "HtgServiceImpl : calcMealPenalties method with mealDetail.getNumIntervals() " + mealDetail.getNumIntervals(), "tch:"+tch.getTimecardHeaderId()+" " , "");
			if (isFirstInterval) {
				isFirstInterval = false;
				
				if (interval2.compareTo(BigDecimal.ZERO) > 0) {
					interval = interval2;
				}
			}
			
			// For Flat penalty
			if ("F".equals(intervalCode)) {
				mpAmount = mpAmount.add(intervalList.get(k).getIntervalAmount());
			} else {
				BigDecimal rate = tcd.getHourlyPayRate();
				
				if (intervalCode.startsWith("PAY")) {
					// Pay1X, Pay2X, Pay3X, PAY15

					if (intervalCode.endsWith(STR_X)) {
						temp = rate.multiply(new BigDecimal(intervalCode.substring(3, intervalCode.indexOf(STR_X))));
					} else {
						// PAY 15
						BigDecimal multiplier = new BigDecimal(intervalCode.substring(3));

						if (multiplier.compareTo(BigDecimal.ZERO) > 0) {
							multiplier = multiplier.divide(BigDecimal.TEN, 1, RoundingMode.HALF_UP);
						}
						temp = rate.multiply(multiplier);

					}
				} else {
					// PR - Prevailing Rate - Find the OT grid rate for the hour worked.
					// Get multiplier at this time
					if(isSecondHalfMP==1
						&& crewTimeCardHtgDetails.getIsGoldTimeSupported() == 1
						&& otRule.getIsGoldOnElapsed() == 1
						&& otRule.getGoldTimeAfterHours().compareTo(BigDecimal.ZERO) > 0
						&& crewTimeCardHtgDetails.getTotalHours().compareTo(otRule.getGoldTimeAfterHours()) > 0) {
						if(goldTime.compareTo(BigDecimal.ZERO)>0){
							currentMultiplier = otRule.getOtRuleMultiplierDetailList().get(otRule.getOtRuleMultiplierDetailList().size()-1).getRuleMultiplier();
						}else{
							currentMultiplier = getCurrentMultiplier(currentTime, otRule, crewTimeCardHtgDetails);
						}
					}else {
						currentMultiplier = getCurrentMultiplier(currentTime, otRule, crewTimeCardHtgDetails);
					}
					// Check for OT Premium multiplier
					if(crewTimeCardHtgDetails.getOtPremiumMultiplierList()!=null && !crewTimeCardHtgDetails.getOtPremiumMultiplierList().isEmpty()) {
						for (HtgOtPremiumMultiplierDto htgOtPremiumMultiplierDto : crewTimeCardHtgDetails.getOtPremiumMultiplierList()) {
							if (currentMultiplier.compareTo(htgOtPremiumMultiplierDto.getMultiplier()) == 0) {
								if(tch.getGuaranteeHours().compareTo(currentTime)==-1 || tch.getGuaranteeHours().compareTo(currentTime)==0) {
									currentMultiplier = htgOtPremiumMultiplierDto.getOtPremiumMultiplier();
								}else if((tch.getGuaranteeHours().compareTo(currentTime)==1) && (tcd.getGridConsecutiveDay()==6 || tcd.getGridConsecutiveDay()==7)){
									currentMultiplier = htgOtPremiumMultiplierDto.getOtPremiumMultiplier();
								}
							}
						}
					}
					if (intervalCode.startsWith("PR")) {
						if (intervalCode.endsWith(STR_X)) {
							currentMultiplier  = currentMultiplier.divide(MULTIPLIER_100X, 6, RoundingMode.HALF_UP);
							temp = rate.multiply(new BigDecimal(intervalCode.substring(2, intervalCode.indexOf(STR_X))));
							temp = temp.multiply(currentMultiplier);
						} else if (intervalCode.endsWith("XP")) {
							if (tch.getGuaranteeHours().compareTo(BigDecimal.ZERO) == 0 || tch.getRateUnit().equals(RATE_UNIT_HOUR)) {
								// Assuming hourly rate
								temp = tch.getNegotiationRate();
								
								// Make it as premium pay if not selected.
								temp = temp.multiply(new BigDecimal("1.1"));
							} else {
								temp = tch.getNegotiationRate().divide(tch.getGuaranteeHours(), 6, RoundingMode.HALF_UP);
							}
							
							temp = temp.multiply(new BigDecimal("3"));
							
						} else {							
							// PR -- >1X
							currentMultiplier  = currentMultiplier.divide(MULTIPLIER_100X, 6, RoundingMode.HALF_UP);
							temp = rate.multiply(currentMultiplier);
						}
						
						// Prevailing Rate + Fixed Amount
						if (intervalCode.endsWith("+F")) {
							// Flat
							temp = temp.add(intervalList.get(k).getIntervalAmount());
						}
					}
					
				}
				
				if (intervalList.get(k).getIsPayHour() == 1) {
					//Pay is for a "Full" Hour/Amount per Interval
					mpAmount = mpAmount.add(temp);
				} else {
					//Pay is for the Interval Time, e.g. 30 minute interval = 1/2
					temp = temp.multiply(interval);
					mpAmount = mpAmount.add(temp);
				}
			}
		

			if(goldTime.compareTo(BigDecimal.ZERO)<=0){
				currentTime = currentTime.add(interval);
			}
			goldTime=goldTime.subtract(interval);
			//Once the Last Interval has been reached, continue to use it
			if ((k+1) < mealDetail.getNumIntervals()) {
				 k++;
			}
		}
		
		if (mpAmount.compareTo(BigDecimal.ZERO) > 0) {
			mealsWithPenalties++;
		}
		
		tcd.setMpAmount(tcd.getMpAmount().add(mpAmount));
		tcd.setMeal1Units(tcd.getMeal1Units() + meal1Numbers);
		tcd.setMeal2Units(tcd.getMeal2Units() + meal2Numbers);
		
		tch.setTotalWeeklyMPs(elaspedMealPenalties);
		return mealsWithPenalties;
	}
	
	private BigDecimal getCurrentMultiplier(BigDecimal currentRunningTime, HtgOtRule otRule) {
		
		if (otRule.getOtRuleMultiplierDetailList() != null && !otRule.getOtRuleMultiplierDetailList().isEmpty()) {
			for (OtRuleMultiplierDetailDto otMultipler : otRule.getOtRuleMultiplierDetailList()) {
				if (currentRunningTime.compareTo(otMultipler.getRuleHours()) < 0) {
					return otMultipler.getRuleMultiplier();
				}
			}
		}
		
		return BigDecimal.ZERO;
	}
	private BigDecimal getCurrentMultiplier(BigDecimal currentRunningTime, HtgOtRule otRule, CrewTimeCardHtgDetails crewTimeCardHtgDetails) {
		if (otRule.getOtRuleMultiplierDetailList() != null && !otRule.getOtRuleMultiplierDetailList().isEmpty()) {
			for (OtRuleMultiplierDetailDto otMultipler : otRule.getOtRuleMultiplierDetailList()) {
				if (currentRunningTime.compareTo(otMultipler.getRuleHours()) < 0) {
					if(crewTimeCardHtgDetails.getIsGoldTimeSupported() == 1
							&& otRule.getIsGoldOnElapsed() == 1
							&& otRule.getGoldTimeAfterHours().compareTo(BigDecimal.ZERO) > 0
							&& crewTimeCardHtgDetails.getTotalHours().compareTo(otRule.getGoldTimeAfterHours()) > 0 ) {
						if(currentRunningTime.compareTo(otRule.getGoldTimeAfterHours()) < 0) {
							return otMultipler.getRuleMultiplier();
						}else{
							return otRule.getOtRuleMultiplierDetailList().get(otRule.getOtRuleMultiplierDetailList().size()-1).getRuleMultiplier();
						}
					}else {
						return otMultipler.getRuleMultiplier();
					}
				}
			}
		}

		return BigDecimal.ZERO;
	}
	private void applyNightPremiumRule(HtgNpRule npRule, CrewTimeCardHtgDetails crewTimeCardHtgDetails, HtgTimecardDayDto tcd, List<HtgDayPunchData> punchList) {
		boolean nightRates = false;
		
		for (HtgNpRuleDetail npDetail : npRule.getNpRuleDetailList()) {
			if (npDetail.getCalledToWorkBegin().compareTo(BigDecimal.ZERO) == 0
					&& (npDetail.getCalledToWorkEnd().compareTo(BigDecimal.ZERO) == 0 || npDetail.getCalledToWorkEnd().compareTo(NINTY_NINE) == 0)) {
				// No Meal penalties for this configuration
				break;
			}
			//This is a "Night Rate" Rule, i.e. it uses both "Called to Work" and "Time Worked" 
			nightRates = true;
			
			if (crewTimeCardHtgDetails.getWorkStartTime().compareTo(npDetail.getCalledToWorkBegin()) >= 0
					&& crewTimeCardHtgDetails.getWorkStartTime().compareTo(npDetail.getCalledToWorkEnd()) < 0) {
				calcNightPremium(npDetail, crewTimeCardHtgDetails, tcd, punchList);
			}
				
		}
		
		if (!nightRates) {
			for (HtgNpRuleDetail npDetail : npRule.getNpRuleDetailList()) {
				if (npDetail.getWorkDayStartBegin().compareTo(BigDecimal.ZERO) == 0 && npDetail.getWorkDayStartEnd().compareTo(BigDecimal.ZERO) == 0) {
					// No Meal penalties for this configuration
					break;
				}
				//This is a "Night Premium" Rule, i.e. it only uses "Time Worked" 
				calcNightPremium(npDetail, crewTimeCardHtgDetails, tcd, punchList);
					
			}
		}
		// TODO : Add functionality of #2026 in calling method
	}
	
	private void calcNightPremium(HtgNpRuleDetail npDetail, CrewTimeCardHtgDetails crewTimeCardHtgDetails, HtgTimecardDayDto tcd, List<HtgDayPunchData> punchList) {
		// Check hours worked
		
		List<HtgDayPunchData> calculatedPunchList = new ArrayList<HtgDayPunchData>();
		for (HtgDayPunchData punchData : punchList) {
			if ((PUNCH_TYPE_WORK.equalsIgnoreCase(punchData.getPunchType()) || PUNCH_TYPE_WORK_MEAL.equals(punchData.getPunchType()))
					&& punchData.getPunchTime().compareTo(BigDecimal.ZERO) != 0) {
				//Check Rate and OT Indicators
				
				if (!((npDetail.getMaximumHourlyRate().compareTo(BigDecimal.ZERO) > 0 && npDetail.getMaximumHourlyRate().compareTo(tcd.getHourlyPayRate()) < 0)
						|| (npDetail.getIsPayOn1xOnly() == 1 && punchData.getMultiplier().compareTo(MULTIPLIER_100X) > 0)
						|| (npDetail.getIsPayWorkedOnly() == 1 && punchData.getIsActualWork() == 0)
						|| (npDetail.getIsPayOnGoldTime() == 1 && punchData.getIsOnGoldTime() == 1))) {
					// Check whether punch time is within NP rule detail
					
					if ((punchData.getStartTime().compareTo(npDetail.getWorkDayStartBegin()) <= 0 && punchData.getEndTime().compareTo(npDetail.getWorkDayStartBegin()) > 0)
							|| (punchData.getStartTime().compareTo(npDetail.getWorkDayStartBegin()) >= 0 && punchData.getStartTime().compareTo(npDetail.getWorkDayStartEnd()) < 0)) {
						BigDecimal start = BigDecimal.ZERO;
						BigDecimal end = BigDecimal.ZERO;
						BigDecimal percentage = npDetail.getPremiumPercentage().add(MULTIPLIER_100X);
						BigDecimal temp = BigDecimal.ZERO;
						BigDecimal diff = BigDecimal.ZERO;
						
						if (punchData.getStartTime().compareTo(npDetail.getWorkDayStartBegin()) >= 0) {
							start = punchData.getStartTime();
						} else {
							start = npDetail.getWorkDayStartBegin();
						}
						
						if (punchData.getEndTime().compareTo(npDetail.getWorkDayStartEnd()) >= 0) {
							end = npDetail.getWorkDayStartEnd();
						} else {
							end = punchData.getEndTime();
						}
						
						temp = end.subtract(start);
						
						if (temp.compareTo(BigDecimal.ZERO) > 0) {
							if (npDetail.getIsPayAt1xOnly() == 0) {
								temp = temp.multiply(punchData.getMultiplier());
								temp = temp.divide(MULTIPLIER_100X, 4, RoundingMode.HALF_UP);
							}
						}
						
						if (punchData.getIsGuaranteedWork() == 1) {
							temp = temp.multiply((tcd.getHourlyPayRate().add(crewTimeCardHtgDetails.getHourlyBumpRate())));
						} else {
							temp = temp.multiply(tcd.getHourlyPayRate());
						}
						
						diff = temp.multiply(percentage).divide(MULTIPLIER_100X, 4, RoundingMode.HALF_UP);
						diff = diff.subtract(temp);
						tcd.setNpAmount(tcd.getNpAmount().add(diff));
						
						if (punchData.getMultiplier().compareTo(MULTIPLIER_100X) == 0) {
							tcd.setNp1xAmount(tcd.getNp1xAmount().add(diff));
						}
						
						if (diff.compareTo(BigDecimal.ZERO) > 0) {
							calculatedPunchList.add(punchData);
						}
					}
				}
			}
		}
		if (calculatedPunchList != null && !calculatedPunchList.isEmpty()) {
			tcd.getNpDetails().put(npDetail.getNightPremiumDetailId(), calculatedPunchList);
		}
	}
	
	private void applyRoundingsToPunchTime(HtgTimecardDayDto timecardDay, CrewTimeCardHtgDetails crewTimeCardHtgDetails, HtgOtRule otRule) {

		// Check for rounding and calculate punch times 
		
		BigDecimal tempIn  = timecardDay.getTimeIn();
		BigDecimal tempOut = timecardDay.getTimeOut();
		
		if (TC_STATUS_WORK.equals(timecardDay.getWorkStatus())) {
			BigDecimal unpaidTravel = otRule.getDailyUnPaidTravel();
			
			if (timecardDay.getUnPaidTravelHoursTo().compareTo(BigDecimal.ZERO) > 0) {
				if (otRule.getDailyUnPaidTravel().compareTo(BigDecimal.ZERO) == 0) {
					// TODO: Error message - Hotel to Set Time not allowed (OT Rule set to zero) on # 13089 
				} else if (timecardDay.getUnPaidTravelHoursTo().compareTo(unpaidTravel) > 0) {
					// TODO: Warning message-  Hotel to Set Time has been reduced on 
					tempIn = tempIn.add(unpaidTravel);
					unpaidTravel = BigDecimal.ZERO;
				} else {
					tempIn = tempIn.add(timecardDay.getUnPaidTravelHoursTo());
					unpaidTravel = unpaidTravel.subtract(timecardDay.getUnPaidTravelHoursTo());
				}
			}
			
			if (timecardDay.getUnPaidTravelHoursFrom().compareTo(BigDecimal.ZERO) > 0) {
				if (otRule.getDailyUnPaidTravel().compareTo(BigDecimal.ZERO) == 0) {
					// TODO: Error message - Hotel to Set Time not allowed (OT Rule set to zero) on # 13118 
				} else if (timecardDay.getUnPaidTravelHoursFrom().compareTo(unpaidTravel) > 0) {
					// TODO: Warning message-  Hotel to Set Time has been reduced on 
					tempOut = tempOut.subtract(unpaidTravel);
				} else {
					tempOut = tempIn.add(timecardDay.getUnPaidTravelHoursFrom());
				}
			}
		}
		
		if (timecardDay.getUnPaidTravelHoursTo().add(timecardDay.getUnPaidTravelHoursFrom()).compareTo(otRule.getDailyUnPaidTravel()) > 0) {
			timecardDay.setActualUnPaidTravelHours(otRule.getDailyUnPaidTravel());
		}
		else {
			timecardDay.setActualUnPaidTravelHours(timecardDay.getUnPaidTravelHoursTo().add(timecardDay.getUnPaidTravelHoursFrom()));
		}
		
		if (crewTimeCardHtgDetails.getTimeRoundingPunchMinutes() > 0 
				&& (TC_STATUS_HOA.equalsIgnoreCase(timecardDay.getWorkStatus()) || TC_STATUS_WORK.equalsIgnoreCase(timecardDay.getWorkStatus()))) {
			// Round hours entered
			
			if (timecardDay.getTimeIn().compareTo(BigDecimal.ZERO) > 0) {
				timecardDay.setTimeIn(roundHoursByPunchTime(timecardDay.getTimeIn(), crewTimeCardHtgDetails.getTimeRoundingPunchMinutes()));
			}
			
			if (timecardDay.getTimeOut().compareTo(BigDecimal.ZERO) > 0) {
				timecardDay.setTimeOut(roundHoursByPunchTime(timecardDay.getTimeOut(), crewTimeCardHtgDetails.getTimeRoundingPunchMinutes()));
			}
			
			if (timecardDay.getTravelFromArrive().compareTo(BigDecimal.ZERO) > 0) {
				timecardDay.setTravelFromArrive(roundHoursByPunchTime(timecardDay.getTravelFromArrive(), crewTimeCardHtgDetails.getTimeRoundingPunchMinutes()));
			}
			
			if (timecardDay.getTravelFromLeave().compareTo(BigDecimal.ZERO) > 0) {
				timecardDay.setTravelFromLeave(roundHoursByPunchTime(timecardDay.getTravelFromLeave(), crewTimeCardHtgDetails.getTimeRoundingPunchMinutes()));
			}
			
			if (timecardDay.getTravelToArrive().compareTo(BigDecimal.ZERO) > 0) {
				timecardDay.setTravelToArrive(roundHoursByPunchTime(timecardDay.getTravelToArrive(), crewTimeCardHtgDetails.getTimeRoundingPunchMinutes()));
			}
			
			if (timecardDay.getTravelToLeave().compareTo(BigDecimal.ZERO) > 0) {
				timecardDay.setTravelToLeave(roundHoursByPunchTime(timecardDay.getTravelToLeave(), crewTimeCardHtgDetails.getTimeRoundingPunchMinutes()));
			}
			
			if (timecardDay.getSagMakeUpWardFromIn().compareTo(BigDecimal.ZERO) > 0) {
				timecardDay.setSagMakeUpWardFromIn(roundHoursByPunchTime(timecardDay.getSagMakeUpWardFromIn(), crewTimeCardHtgDetails.getTimeRoundingPunchMinutes()));
			}
			
			if (timecardDay.getSagMakeUpWardFromOut().compareTo(BigDecimal.ZERO) > 0) {
				timecardDay.setSagMakeUpWardFromOut(roundHoursByPunchTime(timecardDay.getSagMakeUpWardFromOut(), crewTimeCardHtgDetails.getTimeRoundingPunchMinutes()));
			}
			
			if (timecardDay.getSagMakeUpWardToIn().compareTo(BigDecimal.ZERO) > 0) {
				timecardDay.setSagMakeUpWardToIn(roundHoursByPunchTime(timecardDay.getSagMakeUpWardToIn(), crewTimeCardHtgDetails.getTimeRoundingPunchMinutes()));
			}
			
			if (timecardDay.getSagMakeUpWardToOut().compareTo(BigDecimal.ZERO) > 0) {
				timecardDay.setSagMakeUpWardToOut(roundHoursByPunchTime(timecardDay.getSagMakeUpWardToOut(), crewTimeCardHtgDetails.getTimeRoundingPunchMinutes()));
			}
			
			if (timecardDay.getNdbTimeIn().compareTo(BigDecimal.ZERO) > 0) {
				timecardDay.setNdbTimeIn(roundHoursByPunchTime(timecardDay.getNdbTimeIn(), crewTimeCardHtgDetails.getTimeRoundingPunchMinutes()));
			}
			
			if (timecardDay.getNdbTimeOut().compareTo(BigDecimal.ZERO) > 0) {
				timecardDay.setNdbTimeOut(roundHoursByPunchTime(timecardDay.getNdbTimeOut(), crewTimeCardHtgDetails.getTimeRoundingPunchMinutes()));
			}
			
			if (timecardDay.getMeal1TimeIn().compareTo(BigDecimal.ZERO) > 0) {
				timecardDay.setMeal1TimeIn(roundHoursByPunchTime(timecardDay.getMeal1TimeIn(), crewTimeCardHtgDetails.getTimeRoundingPunchMinutes()));
			}
			
			if (timecardDay.getMeal1TimeOut().compareTo(BigDecimal.ZERO) > 0) {
				timecardDay.setMeal1TimeOut(roundHoursByPunchTime(timecardDay.getMeal1TimeOut(), crewTimeCardHtgDetails.getTimeRoundingPunchMinutes()));
			}
			
			if (timecardDay.getMeal2TimeIn().compareTo(BigDecimal.ZERO) > 0) {
				timecardDay.setMeal2TimeIn(roundHoursByPunchTime(timecardDay.getMeal2TimeIn(), crewTimeCardHtgDetails.getTimeRoundingPunchMinutes()));
			}
			
			if (timecardDay.getMeal2TimeOut().compareTo(BigDecimal.ZERO) > 0) {
				timecardDay.setMeal2TimeOut(roundHoursByPunchTime(timecardDay.getMeal2TimeOut(), crewTimeCardHtgDetails.getTimeRoundingPunchMinutes()));
			}
		} else {
			// use actual hours entered;
		}
		
		// TODO: Verify SAG time cards
		if (timecardDay.getTravelToArrive().compareTo(BigDecimal.ZERO) > 0 
				&& timecardDay.getSagMakeUpWardToIn().compareTo(BigDecimal.ZERO) > 0) {
			
		}
		// TODO: If travel gaps, warning message #13389
	
	}
	
	// Calculate punch time, type of punch and total worked hours 
	private List<HtgDayPunchData> calculatePunchTime(HtgTimecardHeaderDto tch, HtgTimecardDayDto tcd, CrewTimeCardHtgDetails crewTimeCardHtgDetails, HtgOtRule otRule, HtgMpRule mpRule, HtgCodRule codRule) throws IllegalAccessException, InvocationTargetException {
		List<HtgDayPunchData> dayPunchDataList = new ArrayList<HtgDayPunchData>();
		BigDecimal temp = BigDecimal.ZERO;
		BigDecimal runningWorkTime = BigDecimal.ZERO;
		BigDecimal runningTotalTime = BigDecimal.ZERO;
		BigDecimal unpaidTravel = otRule.getDailyUnPaidTravel();
		String punchType = PUNCH_TYPE_WORK;
		
		// Iterate each punch time for the day
		
		HtgDayPunchData punchData = new HtgDayPunchData();
		
		if (TC_STATUS_TRAVEL.equalsIgnoreCase(tcd.getWorkStatus())) { 
			punchData.setIsTravel(1);
			//punchType=TC_STATUS_TRAVEL;
		} else if (TC_STATUS_HOL.equalsIgnoreCase(tcd.getWorkStatus()) 
					|| TC_STATUS_HOL_NO_PAY.equalsIgnoreCase(tcd.getWorkStatus())
					|| TC_STATUS_HOL_PAY.equalsIgnoreCase(tcd.getWorkStatus())) {
			punchType = TC_STATUS_HOL;
		} else if (TC_STATUS_HOA.equalsIgnoreCase(tcd.getWorkStatus())) {
			punchType = TC_STATUS_HOA;
		}
		
		BigDecimal tempIn  = tcd.getTimeIn();
		BigDecimal tempOut = tcd.getTimeOut();
		
		

		
		tcd.setElapsedHours(tcd.getTimeOut().subtract(tcd.getTimeIn()));
		boolean timeGaps = false;
		
		// In Time
		if (tcd.getSagMakeUpWardToIn().compareTo(BigDecimal.ZERO) > 0) {
			if (tcd.getSagMakeUpWardToIn().compareTo(tempIn) < 0) {
				// Don't leave gaps - add to Work time 
				tempIn = tcd.getSagMakeUpWardToIn();
				timeGaps = true;
			}
			
			if (tcd.getTravelToArrive().compareTo(BigDecimal.ZERO) > 0 && tcd.getTravelToArrive().compareTo(tcd.getSagMakeUpWardToOut()) > 0) {
				// Don't leave gaps - add to Work time 
				timeGaps = true;
				tcd.setSagMakeUpWardToOut(tcd.getTravelToArrive());
			}
		} else {
			if (tcd.getTravelToArrive().compareTo(BigDecimal.ZERO) > 0 && tcd.getTravelToArrive().compareTo(tempIn) > 0) {
				// Don't leave gaps - add to Work time 
				tempIn = tcd.getTravelToArrive();
				timeGaps = true;
			}
		}
		
		// Out time
		if (tcd.getSagMakeUpWardFromOut().compareTo(BigDecimal.ZERO) > 0) {
			if (tcd.getSagMakeUpWardFromOut().compareTo(tempOut) < 0) {
				// Don't leave gaps - add to Work time 
				tempOut = tcd.getSagMakeUpWardFromOut();
				timeGaps = true;
			}
			
			if (tcd.getTravelFromLeave().compareTo(BigDecimal.ZERO) > 0 && tcd.getTravelFromLeave().compareTo(tcd.getSagMakeUpWardFromIn()) > 0) {
				// Don't leave gaps - add to Work time 
				tcd.setSagMakeUpWardToIn(tcd.getTravelToLeave());
				timeGaps = true;
			}
		} else {
			if (tcd.getTravelFromLeave().compareTo(BigDecimal.ZERO) > 0 && tcd.getTravelFromLeave().compareTo(tempOut) > 0) {
				// Don't leave gaps - add to Work time 
				tempOut = tcd.getTravelFromLeave();
				timeGaps = true;
			}
		}
		
		if (timeGaps) {
			tch.getMessageList().add(new MessageDto(0, "There are gaps in time punches on " + tcd.getGridDate()));
		}
					
		// Check for unpaid travel
		if (tempIn.compareTo(BigDecimal.ZERO) > 0 || tempOut.compareTo(BigDecimal.ZERO) > 0 || TC_STATUS_WORK.equalsIgnoreCase(tcd.getWorkStatus())) {
			
			// Un paid travel hours 
			if (tcd.getUnPaidTravelHoursTo().compareTo(BigDecimal.ZERO) > 0) {
				if (otRule.getDailyUnPaidTravel().compareTo(BigDecimal.ZERO) == 0) {
					MessageDto errorMessage = new MessageDto(1, "Hotel to Set Time not allowed (OT Rule set to zero) on " + tcd.getGridDate());
					tch.getMessageList().add(errorMessage);
				} else {
					if (tcd.getUnPaidTravelHoursTo().compareTo(unpaidTravel) > 0) {
						tempIn = tempIn.add(unpaidTravel);
						unpaidTravel = BigDecimal.ZERO;
						MessageDto errorMessage = new MessageDto(0, "Hotel to Set Time has been reduced on " + tcd.getGridDate());
						tch.getMessageList().add(errorMessage);
					} else {
						tempIn = tempIn.add(tcd.getUnPaidTravelHoursTo());
						unpaidTravel = unpaidTravel.subtract(tcd.getUnPaidTravelHoursTo());
					}
				}
			}
			
			if (tcd.getUnPaidTravelHoursFrom().compareTo(BigDecimal.ZERO) > 0) {
				if (otRule.getDailyUnPaidTravel().compareTo(BigDecimal.ZERO) == 0) {
					MessageDto errorMessage = new MessageDto(1, "Set to Hotel Time not allowed (OT Rule set to zero) on " + tcd.getGridDate());
					tch.getMessageList().add(errorMessage);
				} else {
					if (tcd.getUnPaidTravelHoursFrom().compareTo(unpaidTravel) > 0) {
						tempOut = tempOut.subtract(unpaidTravel);
						MessageDto errorMessage = new MessageDto(0, "Set to Hotel Time has been reduced on " + tcd.getGridDate());
						tch.getMessageList().add(errorMessage);
					} else {
						tempOut = tempOut.subtract(tcd.getUnPaidTravelHoursFrom());
					}
				}
			}
		}
		
		crewTimeCardHtgDetails.setWorkStartTime(tempIn);
		
		// If no meals or no travel or no make up, consider punch time as out time - in time
		if (tcd.getMeal1TimeIn().compareTo(BigDecimal.ZERO) == 0 && tcd.getMeal2TimeIn().compareTo(BigDecimal.ZERO) == 0 
				&& tcd.getTravelFromArrive().compareTo(BigDecimal.ZERO) == 0 && tcd.getTravelFromLeave().compareTo(BigDecimal.ZERO) == 0
				&& tcd.getTravelToArrive().compareTo(BigDecimal.ZERO) == 0 && tcd.getTravelToLeave().compareTo(BigDecimal.ZERO) == 0
				&& tcd.getSagMakeUpWardFromIn().compareTo(BigDecimal.ZERO) == 0 && tcd.getSagMakeUpWardFromOut().compareTo(BigDecimal.ZERO) == 0
				&& tcd.getSagMakeUpWardToIn().compareTo(BigDecimal.ZERO) == 0 && tcd.getSagMakeUpWardToOut().compareTo(BigDecimal.ZERO) == 0) {
			punchData.setIsActualWork(1);	
			punchData.setIsGuaranteedWork(1);
			punchData.setStartTime(tempIn);
			punchData.setEndTime(tempOut);
			punchData.setPunchType(punchType);
			punchData.setPunchTime(tempOut.subtract(tempIn));
			dayPunchDataList.add(punchData);
			
			runningTotalTime = runningTotalTime.add(punchData.getPunchTime());
			runningWorkTime = runningWorkTime.add(punchData.getPunchTime());
			
			crewTimeCardHtgDetails.setTotalHours(punchData.getPunchTime());
			crewTimeCardHtgDetails.setWorkedHours(punchData.getPunchTime());
			crewTimeCardHtgDetails.setTotalWeeklyHours(crewTimeCardHtgDetails.getTotalWeeklyHours().add(punchData.getPunchTime()));
			// return dayPunchDataList;
		} else {
			// Travel start details
			if (tcd.getTravelToArrive().compareTo(BigDecimal.ZERO) > 0 || tcd.getTravelToLeave().compareTo(BigDecimal.ZERO) > 0) {
				if (tcd.getSagMakeUpWardToIn().compareTo(BigDecimal.ZERO) > 0) {
					temp = tcd.getSagMakeUpWardToIn();
				} else {
					temp = tempIn;
				}
				
				punchData.setPunchTime(temp.subtract(tcd.getTravelToLeave()));
				punchData.setPunchType(punchType);
				punchData.setStartTime(tcd.getTravelToLeave());
				punchData.setEndTime(temp);
				
				punchData.setIsTravel(0);
				
				if (otRule.getIsIncludeTravelInWorkTotal() == 1 || !tch.getRateUnit().equals(RATE_UNIT_WEEK)) {
					punchData.setIsActualWork(1);	
					punchData.setIsGuaranteedWork(1);
					runningWorkTime = runningWorkTime.add(punchData.getPunchTime());
				} else {
					punchData.setIsActualWork(0);	
					punchData.setIsGuaranteedWork(0);
				}
				
				
				if (unpaidTravel.compareTo(BigDecimal.ZERO) > 0) {
					// Reduce Travel, by any Daily Unpaid Travel allowance
					if (unpaidTravel.compareTo(punchData.getPunchTime()) >= 0) {
						temp = punchData.getPunchTime();
						unpaidTravel = unpaidTravel.subtract(punchData.getPunchTime());
					} else {
						temp = unpaidTravel;
						unpaidTravel = BigDecimal.ZERO;
					}
					
					punchData.setPunchTime(punchData.getPunchTime().subtract(temp));
					if (otRule.getIsIncludeTravelInWorkTotal() == 1 || !tch.getRateUnit().equals(RATE_UNIT_WEEK)) {
						runningWorkTime = runningWorkTime.subtract(temp);
					}
				}
				
				runningTotalTime = runningTotalTime.add(punchData.getPunchTime());
				
				dayPunchDataList.add(punchData);
				
				punchData = new HtgDayPunchData();
				punchData.setIsActualWork(1);	
				punchData.setIsGuaranteedWork(1);
			}
			
			// Make up
			if (tcd.getSagMakeUpWardToIn().compareTo(BigDecimal.ZERO) > 0 || tcd.getSagMakeUpWardToOut().compareTo(BigDecimal.ZERO) > 0) {
				
				punchData.setStartTime(tcd.getSagMakeUpWardToIn());
				punchData.setEndTime(tempIn);
				punchData.setPunchTime(tempIn.subtract(tcd.getSagMakeUpWardToIn()));
				punchData.setPunchType(punchType);
				
				punchData.setIsActualWork(1);	
				punchData.setIsGuaranteedWork(1);
				
				runningTotalTime = runningTotalTime.add(punchData.getPunchTime());
				runningWorkTime = runningWorkTime.add(punchData.getPunchTime());
				dayPunchDataList.add(punchData);
				
				punchData = new HtgDayPunchData();
				punchData.setIsActualWork(1);	
				punchData.setIsGuaranteedWork(1);
			}
			
			
			// If Meal 1 is available
			if (tcd.getMeal1TimeIn().compareTo(BigDecimal.ZERO) > 0) {

				punchData.setIsActualWork(1);	
				punchData.setIsGuaranteedWork(1);
				punchData.setStartTime(tempIn);
				punchData.setEndTime(tcd.getMeal1TimeOut());
				punchData.setPunchTime(tcd.getMeal1TimeOut().subtract(tempIn));
				punchData.setPunchType(punchType);
				
				runningTotalTime = runningTotalTime.add(punchData.getPunchTime());
				runningWorkTime = runningWorkTime.add(punchData.getPunchTime());
				dayPunchDataList.add(punchData);
				
				punchData = new HtgDayPunchData();
				punchData.setPunchTime(tcd.getMeal1TimeIn().subtract(tcd.getMeal1TimeOut()));
				punchData.setStartTime(tcd.getMeal1TimeOut());
				punchData.setEndTime(tcd.getMeal1TimeIn());
				runningTotalTime = runningTotalTime.add(punchData.getPunchTime());
				BigDecimal elapsedMinHours = BigDecimal.ZERO;
				
				// Get meal 1 elapsed min hours
				if (mpRule.getMealDetailList() != null && !mpRule.getMealDetailList().isEmpty()) {
					elapsedMinHours = mpRule.getMealDetailList().get(0).getElapsedMinHours();
				}
			
				
				if ((tcd.getMeal1TimeOut().subtract(tempIn)).compareTo(elapsedMinHours) >= 0) {
					if (mpRule.getMealsNd() == 0  && (!TC_TYPE_VENUE.equalsIgnoreCase(crewTimeCardHtgDetails.getTimecardType()) || tcd.getIsVenueMealPaid() == 0))  {
						punchData.setPunchType(PUNCH_TYPE_MEAL);
						punchData.setIsActualWork(0);	
						punchData.setIsGuaranteedWork(0);	
					} else {
						punchData.setPunchType(PUNCH_TYPE_WORK_MEAL);
						punchData.setIsActualWork(1);	
						punchData.setIsGuaranteedWork(1);
						runningWorkTime = runningWorkTime.add(punchData.getPunchTime());
					}
					// Get meal 2 meal elapsed min hours
					if (mpRule.getIsMeal2SameAsMeal1() == 0 && mpRule.getMealDetailList() != null && !mpRule.getMealDetailList().isEmpty() && mpRule.getMealDetailList().size() > 1) {
						elapsedMinHours = mpRule.getMealDetailList().get(1).getElapsedMinHours();
					}
				} else {
					tcd.setIsMeal1Ignored(1);
					tch.getMessageList().add(new MessageDto(0, "Meal 1 occured before sufficient elapsed time and has been ignored on " + tcd.getGridDate()));
					punchData.setIsActualWork(1);	
					punchData.setIsGuaranteedWork(1);
					punchData.setPunchType(punchType);
					runningWorkTime = runningWorkTime.add(punchData.getPunchTime());
				}
				
				dayPunchDataList.add(punchData);
				
				punchData = new HtgDayPunchData();
				if (TC_STATUS_TRAVEL.equalsIgnoreCase(tcd.getWorkStatus())) { 
					punchData.setIsTravel(1);
					//punchType=TC_STATUS_TRAVEL;
				}
				
				BigDecimal mealInTime = tcd.getMeal1TimeIn(); 
				// If there is a meal 2
				if (tcd.getMeal2TimeOut().compareTo(BigDecimal.ZERO) > 0) {
					punchData.setPunchTime(tcd.getMeal2TimeOut().subtract(tcd.getMeal1TimeIn()));
					punchData.setPunchType(punchType);
					punchData.setStartTime(tcd.getMeal1TimeIn());
					punchData.setEndTime(tcd.getMeal2TimeOut());
					punchData.setIsActualWork(1);	
					punchData.setIsGuaranteedWork(1);
					punchData.setIsSecondMeal(1);
					runningTotalTime = runningTotalTime.add(punchData.getPunchTime());
					runningWorkTime = runningWorkTime.add(punchData.getPunchTime());
					dayPunchDataList.add(punchData);
					
					punchData = new HtgDayPunchData();
					if (TC_STATUS_TRAVEL.equalsIgnoreCase(tcd.getWorkStatus())) { 
						punchData.setIsTravel(1);
						//punchType=TC_STATUS_TRAVEL;
					}
					punchData.setPunchTime(tcd.getMeal2TimeIn().subtract(tcd.getMeal2TimeOut()));
					punchData.setStartTime(tcd.getMeal2TimeOut());
					punchData.setEndTime(tcd.getMeal2TimeIn());
					dayPunchDataList.add(punchData);
					runningTotalTime = runningTotalTime.add(punchData.getPunchTime());
					
					if ((tcd.getMeal2TimeOut().subtract(tcd.getMeal1TimeIn())).compareTo(elapsedMinHours) >= 0) {
						if (mpRule.getMealsNd() == 0 && tcd.getIsVenueMealPaid() == 0) {
							punchData.setPunchType(PUNCH_TYPE_MEAL);
							punchData.setIsActualWork(0);	
							punchData.setIsGuaranteedWork(0);	
						} else {
							punchData.setPunchType(PUNCH_TYPE_WORK_MEAL);
							punchData.setIsActualWork(1);	
							punchData.setIsGuaranteedWork(1);
							runningWorkTime = runningWorkTime.add(punchData.getPunchTime());
						}
					} else {
						tch.getMessageList().add( new MessageDto(0, "Meal 2 occured before sufficient elapsed time and has been ignored on " + tcd.getGridDate()));
						tcd.setIsMeal2Ignored(1);
						punchData.setPunchType(punchType);
						punchData.setIsActualWork(1);	
						punchData.setIsGuaranteedWork(1);
						runningWorkTime = runningWorkTime.add(punchData.getPunchTime());
					}
					
					
					punchData = new HtgDayPunchData();
					if (TC_STATUS_TRAVEL.equalsIgnoreCase(tcd.getWorkStatus())) { 
						punchData.setIsTravel(1);
						//punchType=TC_STATUS_TRAVEL;
					}
					mealInTime = tcd.getMeal2TimeIn(); 
				}
				
				punchData.setStartTime(mealInTime);
				punchData.setEndTime(tempOut);
				punchData.setPunchTime(tempOut.subtract(mealInTime));
				punchData.setPunchType(punchType);
				punchData.setIsSecondHalfMP(1);
				punchData.setIsActualWork(1);	
				punchData.setIsGuaranteedWork(1);
				runningTotalTime = runningTotalTime.add(punchData.getPunchTime());
				runningWorkTime = runningWorkTime.add(punchData.getPunchTime());
				dayPunchDataList.add(punchData);
				
				crewTimeCardHtgDetails.setTotalHours(runningTotalTime);
				crewTimeCardHtgDetails.setWorkedHours(runningWorkTime);
				crewTimeCardHtgDetails.setTotalWeeklyHours(runningWorkTime);
				// return dayPunchDataList;
				tcd.setTimeIn(tempIn);
				tcd.setTimeOut(tempOut);
			} else {
				// If no meals and SAG Time card
				
				punchData.setIsActualWork(1);	
				punchData.setIsGuaranteedWork(1);
				punchData.setStartTime(tempIn);
				punchData.setEndTime(tempOut);
				punchData.setPunchType(punchType);
				punchData.setPunchTime(tempOut.subtract(tempIn));
				dayPunchDataList.add(punchData);
				
				runningTotalTime = runningTotalTime.add(punchData.getPunchTime());
				runningWorkTime = runningWorkTime.add(punchData.getPunchTime());
			}
			
			
			// Make up out time.
			if (tcd.getSagMakeUpWardFromOut().compareTo(BigDecimal.ZERO) > 0) {
				
				punchData = new HtgDayPunchData();
				
				punchData.setIsActualWork(1);	
				punchData.setIsGuaranteedWork(1);
				punchData.setStartTime(tempOut);
				punchData.setEndTime(tcd.getSagMakeUpWardFromOut());
				punchData.setPunchType(punchType);
				dayPunchDataList.add(punchData);
				
				runningTotalTime = runningTotalTime.add(punchData.getPunchTime());
				runningWorkTime = runningWorkTime.add(punchData.getPunchTime());
			}
			
			// Travel end time
			
			if (tcd.getTravelFromArrive().compareTo(BigDecimal.ZERO) > 0) {
				
				punchData = new HtgDayPunchData();
				
				punchData.setIsActualWork(1);	
				punchData.setIsGuaranteedWork(1);
				
				if (tcd.getSagMakeUpWardFromOut().compareTo(BigDecimal.ZERO) > 0) {
					temp = tcd.getSagMakeUpWardFromOut();
				} else {
					temp = tempOut;
				}
				
				punchData.setStartTime(temp);
				punchData.setEndTime(tcd.getTravelFromArrive());
				punchData.setPunchType(punchType);
				punchData.setPunchTime(tcd.getTravelFromArrive().subtract(temp));
				
				if (tch.getTimecardType().equalsIgnoreCase("CREW2")) {
					punchData.setIsTravel(0);
					punchData.setIsIaTseTravel(1);
				} else {
					punchData.setIsTravel(1);
					punchData.setIsIaTseTravel(0);
				}
				
				if (otRule.getIsIncludeTravelInWorkTotal() == 1 || !tch.getRateUnit().equals(RATE_UNIT_WEEK)) {
					punchData.setIsActualWork(1);	
					punchData.setIsGuaranteedWork(1);
					runningWorkTime = runningWorkTime.add(punchData.getPunchTime());
				} else {
					punchData.setIsActualWork(0);	
					punchData.setIsGuaranteedWork(0);
				}
				
				
				if (unpaidTravel.compareTo(BigDecimal.ZERO) > 0) {
					// Reduce Travel, by any Daily Unpaid Travel allowance
					if (unpaidTravel.compareTo(punchData.getPunchTime()) >= 0) {
						temp = punchData.getPunchTime();
						unpaidTravel = unpaidTravel.subtract(punchData.getPunchTime());
					} else {
						temp = unpaidTravel;
						unpaidTravel = BigDecimal.ZERO;
					}
					
					punchData.setPunchTime(punchData.getPunchTime().subtract(temp));
					
					if (otRule.getIsIncludeTravelInWorkTotal() == 1 || !tch.getRateUnit().equals(RATE_UNIT_WEEK)) {
						runningWorkTime = runningWorkTime.subtract(temp);
					}
				}
				
				dayPunchDataList.add(punchData);
				
				runningTotalTime = runningTotalTime.add(punchData.getPunchTime());
				runningWorkTime = runningWorkTime.add(punchData.getPunchTime());
			}
		}
		
		// check for COD Rule, adjust punch time accordingly
		int firstOutGridChange = 1;
		int firstInGridChange = 1;
		
		//Current Day - check for "Change Out"  
		if (codRule != null && StringUtils.isNotBlank(codRule.getProcessOption())) {
			
			if (codRule.getCodCurrent() >= 0 && StringUtils.isNotBlank(codRule.getElapsedHoursCondition()) 
					&& !STR_NONE.equalsIgnoreCase(codRule.getProcessOption()) 
					&& !"DoubleMults".equals(codRule.getProcessOption())  //Handled separately
					&& !"PayAddlDay".equals(codRule.getProcessOption())   //Handled separately
					&& !"Day7_Curr".equals(codRule.getProcessOption())    //Handled separately
					&& codRule.getIsChangeOut() == 1
					&& codRule.getOutTimeOfDay().compareTo(tempOut) < 0
					&& (StringUtils.isBlank(codRule.getElapsedHoursCondition()) 
							|| ("MX".equalsIgnoreCase(codRule.getElapsedHoursCondition()) && (codRule.getElapsedHours().compareTo(BigDecimal.ZERO) == 0 
																|| codRule.getElapsedHours().compareTo(codRule.getOutTimeOfDay().subtract(tempIn)) > 0))
							|| ("MN".equalsIgnoreCase(codRule.getElapsedHoursCondition()) && (codRule.getElapsedHours().compareTo(BigDecimal.ZERO) == 0 
													|| codRule.getElapsedHours().compareTo(codRule.getOutTimeOfDay().subtract(tempIn)) <= 0)))) {
				
				codRule.setCodCurrent(0);
				codRule.setProcessOption2(STR_NONE);
				
				for (int i = 0; i < dayPunchDataList.size(); i++) {
					HtgDayPunchData pd = dayPunchDataList.get(i);
					
					// If End time is crossing the COD rule set up, split into separate punches.
					if (pd.getEndTime().compareTo(codRule.getOutTimeOfDay()) > 0) {
						crewTimeCardHtgDetails.setIsCodChange(1);
						if (pd.getStartTime().compareTo(codRule.getOutTimeOfDay()) < 0) {
							
							BigDecimal diff = pd.getEndTime().subtract(codRule.getOutTimeOfDay());
							
							HtgDayPunchData punchData2 = new HtgDayPunchData();
							BeanUtils.copyProperties(punchData2, pd);
							pd.setEndTime(pd.getEndTime().subtract(diff));
							pd.setPunchTime(pd.getPunchTime().subtract(diff));
							punchData2.setStartTime(pd.getEndTime());
							punchData2.setPunchTime(diff);
							punchData2.setIsCodGridChange(firstInGridChange);
							dayPunchDataList.add(++i, punchData2);
							firstInGridChange = 0;
						} else {
							if (pd.getIsCodGridChange() == 0) {
								pd.setIsCodGridChange(firstInGridChange);
							}
							
							firstInGridChange = 0;
						}
						
						crewTimeCardHtgDetails.setIsCodChange(1);
					}
				}
				
				//Next Day - check for "Change Out" only 
				HtgCodRule codNextDayRule = crewTimeCardHtgDetails.getCodNextDayRules().get(tcd.getGridDate());
				if (codNextDayRule != null && codNextDayRule.getIsChangeOut() == 1 && StringUtils.isNotBlank(codNextDayRule.getElapsedHoursCondition()) 
						&& !STR_NONE.equalsIgnoreCase(codNextDayRule.getProcessOption()) 
						&& !"DoubleMults".equals(codNextDayRule.getProcessOption()) 	//Handled separately
						&& !"PayAddlDay".equals(codNextDayRule.getProcessOption())  	//Handled separately
						&& !"Day7_Curr".equals(codNextDayRule.getProcessOption())   	//Handled separately
						&& codNextDayRule.getOutTimeOfDay().add(new BigDecimal("24.0")).compareTo(tempOut) < 0
						&& (("MX".equalsIgnoreCase(codNextDayRule.getElapsedHoursCondition()) && (codNextDayRule.getElapsedHours().compareTo(BigDecimal.ZERO) == 0 
																|| codNextDayRule.getElapsedHours().compareTo(codNextDayRule.getOutTimeOfDay().subtract(tempIn)) > 0))
							|| ("MN".equalsIgnoreCase(codNextDayRule.getElapsedHoursCondition()) && (codNextDayRule.getElapsedHours().compareTo(BigDecimal.ZERO) == 0 
															|| codNextDayRule.getElapsedHours().compareTo(codNextDayRule.getOutTimeOfDay().subtract(tempIn)) <= 0)))) {
					
					
					//This should be very rare, employee would have to start work on say a Monday, 
					// work all through Tuesday and into Wednesday
					codNextDayRule.setProcessOption2(codNextDayRule.getProcessOption());
					
					// Split punch times
					
					for (int i = 0; i < dayPunchDataList.size(); i++) {
						HtgDayPunchData pd = dayPunchDataList.get(i);
						
						// If End time is crossing the COD rule set up, split into separate punches.
						if (pd.getEndTime().compareTo(codNextDayRule.getOutTimeOfDay()) > 0) {
							crewTimeCardHtgDetails.setIsCodChange(1);
							if (pd.getStartTime().compareTo(codNextDayRule.getOutTimeOfDay().add(HOURS_24)) < 0 
									&& pd.getEndTime().compareTo(codNextDayRule.getOutTimeOfDay().add(HOURS_24)) > 0) {
								
								BigDecimal diff = pd.getEndTime().subtract(codNextDayRule.getOutTimeOfDay());
								
								HtgDayPunchData punchData2 = new HtgDayPunchData();
								BeanUtils.copyProperties(punchData2, pd);
								pd.setPunchTime(pd.getPunchTime().subtract(diff));
								pd.setEndTime(pd.getEndTime().subtract(diff));
								punchData2.setStartTime(pd.getEndTime());
								punchData2.setPunchTime(diff);
								punchData2.setIsCodGridChange(firstOutGridChange);
								dayPunchDataList.add(++i, punchData2);
								firstOutGridChange = 0;
							} else {
								if (pd.getIsCodGridChange() == 0) {
									pd.setIsCodGridChange(firstOutGridChange);
								}
								
								firstOutGridChange = 0;
							}
							
							crewTimeCardHtgDetails.setIsCodChange(1);
						}
					}
				}
			} 
			
			if (crewTimeCardHtgDetails.getIsCodChange() == 0)  {
				tcd.setCodRuleName("COD Override");
			} else {
				tcd.setCodRuleName(codRule.getRuleName());
			}
			
		} else {
			
			HtgCodRule codNextDayRule = crewTimeCardHtgDetails.getCodNextDayRules().get(tcd.getGridDate());
			//Following Day - check for "Change Into" and "Change Out" 
			if (codNextDayRule != null && StringUtils.isNotBlank(codNextDayRule.getProcessOption()) && codNextDayRule.getIsChangeInto() == 1 && codNextDayRule.getInTimeOfDay().compareTo(tempOut) < 0) {
				codNextDayRule.setCodCurrent(1);
				
				if (StringUtils.isBlank(codNextDayRule.getProcessOption2())) {
					
					if (codNextDayRule.getProcessOption().startsWith("PayMin")) {
						codNextDayRule.setProcessOption2(codNextDayRule.getProcessOption());
					} else {
						codNextDayRule.setProcessOption2(DEFAULT);
					}
				} 
				
				// Split punch times
				for (int i = 0; i < dayPunchDataList.size(); i++) {
					HtgDayPunchData pd = dayPunchDataList.get(i);
					
					// If End time is crossing the COD rule set up, split into separate punches.
					if (pd.getEndTime().compareTo(codNextDayRule.getInTimeOfDay()) > 0) {
						
						crewTimeCardHtgDetails.setIsCodChange(1);
						if (pd.getStartTime().compareTo(codNextDayRule.getInTimeOfDay()) < 0) {
							
							BigDecimal diff = pd.getEndTime().subtract(codNextDayRule.getInTimeOfDay());
							
							
							HtgDayPunchData punchData2 = new HtgDayPunchData();
							BeanUtils.copyProperties(punchData2, pd);
							pd.setPunchTime(pd.getPunchTime().subtract(diff));
							pd.setEndTime(pd.getEndTime().subtract(diff));
							punchData2.setStartTime(punchData2.getStartTime().add(diff));
							punchData2.setIsCodGridChange(1);
							punchData2.setPunchTime(diff);
							dayPunchDataList.add(++i, punchData2);
							firstInGridChange = 0;
						} else {
							pd.setIsCodGridChange(1);
						}
						
						crewTimeCardHtgDetails.setIsCodChange(1);
					}
				}
				
				if (crewTimeCardHtgDetails.getIsCodChange() == 0)  {
					tcd.setCodRuleName("COD Override");
				} else {
					tcd.setCodRuleName(codNextDayRule.getRuleName());
				}
			}
			
		}
		
		return dayPunchDataList;
	}
	
	
	private List<HtgDayPunchData> applyOtRule(CrewTimeCardHtgDetails crewTimeCardHtgDetails, HtgTimecardDayDto tcd, HtgOtRule otRule, HtgMpRule mpRule, HtgCodRule codRule, HtgCdRule cdRule,  List<HtgDayPunchData> punchList,Map<String,TcHtgLog> htgLog) {
		String methodName=new Throwable().getStackTrace()[0].getMethodName();
		TcHtgLog logHtg=new TcHtgLog();
		try {
		logHtg.setBatchId(htgLog.get(htgLog.keySet().toArray()[0]).getBatchId());
		//logHtg.setFirstName(CommonUtil.nullCheck(htgLog.get(htgLog.keySet().toArray()[0]).getFirstName()));
		htgLog.forEach((logK,logV ) -> {
		if (CommonUtil.nullCheck(logV.getHeaderId())!=0 ) 
		    	logHtg.setHeaderId(logV.getHeaderId());
		if(!"".equals(CommonUtil.nullCheck(logV.getFirstName())))
			logHtg.setFirstName(logV.getFirstName());
		if(!"".equals(CommonUtil.nullCheck(logV.getLastName())))
			logHtg.setLastName(logV.getLastName());
		if(!"".equals(CommonUtil.nullCheck(logV.getLast4Ssn())))
			logHtg.setLast4Ssn(logV.getLast4Ssn());
		});
		//logHtg.setHeaderId(htgLog.get(htgLog.keySet().toArray()[0]).getHeaderId());
		//logHtg.setLast4Ssn(CommonUtil.nullCheck(htgLog.get(htgLog.keySet().toArray()[0]).getLast4Ssn()));
		//logHtg.setLastName(CommonUtil.nullCheck(htgLog.get(htgLog.keySet().toArray()[0]).getLastName()));
		logHtg.setMessage("applyOtRule starts");
		logHtg.setCreatedBy(Long.valueOf(htgLog.get(htgLog.keySet().toArray()[0]).getCreatedBy()));
		logHtg.setStep(methodName+"-starts");
		logHtg.setCreatedOn(new Date());
		htgLog.put(logHtg.getStep(),logHtg);
		
		List<HtgDayPunchData> correctPunchList = new ArrayList<HtgDayPunchData>();
		List<HtgDayPunchData> goldTimePunches = new ArrayList<HtgDayPunchData>();
		OtRuleMultiplierDetailDto otRuleMultiplier = null;
		BigDecimal hoursWorked = BigDecimal.ZERO;
		
		List<OtRuleMultiplierDetailDto> otRuleDetailMultipliers = otRule.getOtRuleMultiplierDetailList();
		// Check for Gold time
		
		if (crewTimeCardHtgDetails.getIsGoldTimeSupported() == 1
				&& otRule.getIsGoldOnElapsed() == 1
				&& otRule.getGoldTimeAfterHours().compareTo(BigDecimal.ZERO) > 0
				&& crewTimeCardHtgDetails.getTotalHours().compareTo(otRule.getGoldTimeAfterHours()) > 0) {
			BigDecimal goldHours = crewTimeCardHtgDetails.getTotalHours().subtract(otRule.getGoldTimeAfterHours());
			BigDecimal roundedGoldHours = goldHours; 
			
			if (otRule.getIsGoldTimeRound1stHour() == 1) {
				roundedGoldHours = roundedGoldHours.setScale(0, RoundingMode.UP);
			}
			// For gold time - take last multiplier from the list 
			otRuleMultiplier = otRuleDetailMultipliers.get(otRuleDetailMultipliers.size() - 1);
			otRule.setCurrentIndicator(otRuleDetailMultipliers.size() - 1);
			// Gold time calculation started
			for (int j = punchList.size() - 1; j >= 0 && goldHours.compareTo(BigDecimal.ZERO) > 0; j--) {
				HtgDayPunchData htgDayPunchData = punchList.get(j);
				
				HtgDayPunchData punchData = new HtgDayPunchData();
				punchData.setPunchType(htgDayPunchData.getPunchType());
				punchData.setStartTime(htgDayPunchData.getStartTime());
				punchData.setEndTime(htgDayPunchData.getEndTime());
				punchData.setIsActualWork(htgDayPunchData.getIsActualWork());
				punchData.setIsGuaranteedWork(htgDayPunchData.getIsGuaranteedWork());
				punchData.setIsMealCancelled(htgDayPunchData.getIsMealCancelled());
				punchData.setIsTravel(htgDayPunchData.getIsTravel());
				punchData.setIsOnGoldTime(1);
				punchData.setIsCalculated(1);
				punchData.setIsWorkOnGoldTime(0);
				punchData.setMultiplier(otRuleMultiplier.getRuleMultiplier());
				
				goldTimePunches.add(punchData);
				// TODO: check functionality of COD rule
				if (codRule != null && htgDayPunchData.getIsCodGridChange() == 1 && false) {
					boolean resetBands = false;
					
					if (codRule.getProcessOption().startsWith("PayMin") && htgDayPunchData.getStartTime().compareTo(codRule.getOutTimeOfDay()) == 0) {
						BigDecimal mult = new BigDecimal(codRule.getProcessOption().substring(6)).multiply(MULTIPLIER_100X);
					}
					
					htgDayPunchData.setIsCalculated(1);
				} else {
					// If actual work or substract meal in gold time == 0.
					if (htgDayPunchData.getIsActualWork() == 1 || mpRule.getIsSubtractMealInGoldTime() == 1) {
						punchData.setIsWorkOnGoldTime(1);
						if (htgDayPunchData.getPunchTime().compareTo(goldHours) <= 0)  {
							hoursWorked = hoursWorked.add(htgDayPunchData.getPunchTime());
							goldHours = goldHours.subtract(htgDayPunchData.getPunchTime());
							roundedGoldHours = roundedGoldHours.subtract(htgDayPunchData.getPunchTime());
							htgDayPunchData.setIsCalculated(1);
							punchData.setPunchTime(htgDayPunchData.getPunchTime());
						} else {
							// Partial hours
							hoursWorked = hoursWorked.add(goldHours);
							punchData.setPunchTime(roundedGoldHours);
							punchData.setStartTime(htgDayPunchData.getEndTime().subtract(roundedGoldHours));
							
							htgDayPunchData.setEndTime(htgDayPunchData.getEndTime().subtract(goldHours));
							htgDayPunchData.setPunchTime(htgDayPunchData.getPunchTime().subtract(goldHours));
							roundedGoldHours = roundedGoldHours.subtract(goldHours);
							goldHours = BigDecimal.ZERO;
							
							break;
						}
					} else {
						// Meal
						htgDayPunchData.setIsCalculated(1);
					}
				}
			}
		}
		
		
		// Calculate normal hours after gold time
		
		int i = 0;
		boolean isCodBandAssigned = false;
		otRuleMultiplier = otRuleDetailMultipliers.get(i);
		hoursWorked = BigDecimal.ZERO;
		// Iterate each time card punch and apply OT rule. 
		for (int j = 0; j < punchList.size(); j++) {
			HtgDayPunchData htgDayPunchData = punchList.get(j);		
			// Always load OT current gird
			otRuleMultiplier = otRuleDetailMultipliers.get(i);
			
			otRule.setCurrentIndicator(i);
			
			while (htgDayPunchData.getIsCalculated() == 0) {
				
				HtgDayPunchData punchData = new HtgDayPunchData();
				
				punchData.setPunchType(htgDayPunchData.getPunchType());
				punchData.setStartTime(htgDayPunchData.getStartTime());
				punchData.setEndTime(htgDayPunchData.getEndTime());
				punchData.setIsActualWork(htgDayPunchData.getIsActualWork());
				punchData.setIsGuaranteedWork(htgDayPunchData.getIsGuaranteedWork());
				punchData.setIsMealCancelled(htgDayPunchData.getIsMealCancelled());
				punchData.setIsTravel(htgDayPunchData.getIsTravel());
				punchData.setIsOnGoldTime(0);
				punchData.setIsCalculated(1);
				punchData.setMultiplier(otRuleMultiplier.getRuleMultiplier());
				punchData.setIsSecondHalfMP(htgDayPunchData.getIsSecondHalfMP());
				
				if (punchData.getIsTravel() == 1) {
					if (otRule.getTravelMinMultiplier().compareTo(BigDecimal.ZERO) > 0 && punchData.getMultiplier().compareTo(otRule.getTravelMinMultiplier()) < 0) {
						punchData.setMultiplier(otRule.getTravelMinMultiplier());
					}
					
					if (otRule.getTravelMaxMultiplier().compareTo(BigDecimal.ZERO) > 0 && punchData.getMultiplier().compareTo(otRule.getTravelMaxMultiplier()) > 0) {
						punchData.setMultiplier(otRule.getTravelMaxMultiplier());
					}
				}
				correctPunchList.add(punchData);

				if (htgDayPunchData.getIsCodGridChange() == 1 && crewTimeCardHtgDetails.getIsCodChange() == 1) {
					
					HtgCodRule codNextDayRule = crewTimeCardHtgDetails.getCodNextDayRules().get(tcd.getGridDate());
					// COD change rule 
					if (codRule != null && StringUtils.isNotBlank(codRule.getProcessOption())) {
						if (codRule.getProcessOption().startsWith("PayMin") 
								|| "NoPayButGuar".equalsIgnoreCase(codRule.getProcessOption())
								|| "DoubleMults".equalsIgnoreCase(codRule.getProcessOption())) {

							tcd.setCodRuleName(codRule.getRuleName());
							tcd.setCodRuleId(codRule.getChangeOfDayRuleId());
							// Assuming NoPayButGuar
							BigDecimal mult = BigDecimal.ZERO;
							
							if (codRule.getProcessOption().startsWith("PayMin")) {
								mult = new BigDecimal(codRule.getProcessOption().substring(6)).multiply(MULTIPLIER_100X);
							} else if (codRule.getProcessOption().startsWith("DoubleMults")) {
								mult = punchData.getMultiplier().multiply(new BigDecimal(2));
							}
							
							if (htgDayPunchData.getIsActualWork() == 1 || otRule.getIsOtOnElapsed() == 1) {
								// Check whether worked hours + punch time fit into the OT Grid row.,
								if (hoursWorked.add(htgDayPunchData.getPunchTime()).compareTo(otRuleMultiplier.getRuleHours()) <= 0) {
									// hours worked is less than OT grid rule hours, assign OT multiplier to punch hours
									hoursWorked = hoursWorked.add(htgDayPunchData.getPunchTime());
									punchData.setPunchTime(htgDayPunchData.getPunchTime());
									
									// Mark punch data as completed
									htgDayPunchData.setIsCalculated(1);
									if (codRule.getProcessOption().startsWith("NoPayButGuar")) {
										punchData.setMultiplier(BigDecimal.ZERO);
									} else if (mult.compareTo(punchData.getMultiplier()) > 0) {
										punchData.setMultiplier(mult);
									}
									break;
								} else if (hoursWorked.compareTo(otRuleMultiplier.getRuleHours()) < 0) {
									// if partial hours worked is less than OT grid rule hours, assign OT multiplier to punch hours
									BigDecimal temp = otRuleMultiplier.getRuleHours().subtract(hoursWorked);
									punchData.setPunchTime(temp);						
									punchData.setEndTime(punchData.getStartTime().add(temp));
									
									// Remove partial allocated hours from punch data and continue to iterate through next OT rule grid.
									htgDayPunchData.setPunchTime(htgDayPunchData.getPunchTime().subtract(temp));
									htgDayPunchData.setStartTime(htgDayPunchData.getStartTime().add(temp));
									hoursWorked = hoursWorked.add(temp);
									
									// Load next OT rule grid details
									otRuleMultiplier = otRuleDetailMultipliers.get(++i);
									otRule.setCurrentIndicator(i);
								}  else if (hoursWorked.compareTo(otRuleMultiplier.getRuleHours()) >= 0) {
									// Load next OT rule grid details
									otRuleMultiplier = otRuleDetailMultipliers.get(++i);
									otRule.setCurrentIndicator(i);
									correctPunchList.remove(punchData);
								}
							} else {
								// Meal
								htgDayPunchData.setIsCalculated(1);
							}
							
							if (codRule.getProcessOption().startsWith("NoPayButGuar")) {
								punchData.setMultiplier(BigDecimal.ZERO);
							} else if (mult.compareTo(punchData.getMultiplier()) > 0) {
								punchData.setMultiplier(mult);
							}
						
						} else if (DAY6.equalsIgnoreCase(codRule.getProcessOption()) 
									|| DAY7.equalsIgnoreCase(codRule.getProcessOption()) 
									|| DEFAULT.equalsIgnoreCase(codRule.getProcessOption()) 
									|| "Holiday".equalsIgnoreCase(codRule.getProcessOption())) {

							// iterate with new COD- OT multiplier
							if (!isCodBandAssigned) {
								isCodBandAssigned = true;
								i = 0;
								hoursWorked = BigDecimal.ZERO;
							}
							
							otRuleDetailMultipliers = codRule.getOtRuleMultiplierDetailList();
							otRuleMultiplier = otRuleDetailMultipliers.get(i);
							punchData.setMultiplier(otRuleMultiplier.getRuleMultiplier());
							
							// If not actual work, don't allocate through OT rule
							if (htgDayPunchData.getIsActualWork() == 1 || otRule.getIsOtOnElapsed() == 1) {
								// Check whether worked hours + punch time fit into the OT Grid row.,
								if (hoursWorked.add(htgDayPunchData.getPunchTime()).compareTo(otRuleMultiplier.getRuleHours()) <= 0) {
									// hours worked is less than OT grid rule hours, assign OT multiplier to punch hours
									hoursWorked = hoursWorked.add(htgDayPunchData.getPunchTime());
									punchData.setPunchTime(htgDayPunchData.getPunchTime());
									
									// Mark punch data as completed
									htgDayPunchData.setIsCalculated(1);
									break;
								} else if (hoursWorked.compareTo(otRuleMultiplier.getRuleHours()) < 0) {
									// if partial hours worked is less than OT grid rule hours, assign OT multiplier to punch hours
									BigDecimal temp = otRuleMultiplier.getRuleHours().subtract(hoursWorked);
									punchData.setPunchTime(temp);						
									punchData.setEndTime(punchData.getStartTime().add(temp));
									
									// Remove partial allocated hours from punch data and continue to iterate through next OT rule grid.
									htgDayPunchData.setPunchTime(htgDayPunchData.getPunchTime().subtract(temp));
									htgDayPunchData.setStartTime(htgDayPunchData.getStartTime().add(temp));
									hoursWorked = hoursWorked.add(temp);
									
									// Load next OT rule grid details
									otRuleMultiplier = otRuleDetailMultipliers.get(++i);
									otRule.setCurrentIndicator(i);
								}  else if (hoursWorked.compareTo(otRuleMultiplier.getRuleHours()) >= 0) {
									// Load next OT rule grid details
									otRuleMultiplier = otRuleDetailMultipliers.get(++i);
									otRule.setCurrentIndicator(i);
									correctPunchList.remove(punchData);
								}
							} else {
								// Meal
								htgDayPunchData.setIsCalculated(1);
							}
						
						}
					} 
					
					// Next day rule
					if (codNextDayRule != null && StringUtils.isNotBlank(codNextDayRule.getProcessOption())) {

						if (codNextDayRule.getProcessOption().startsWith("PayMin") 
								|| "NoPayButGuar".equalsIgnoreCase(codNextDayRule.getProcessOption())
								|| "DoubleMults".equalsIgnoreCase(codNextDayRule.getProcessOption())) {

							tcd.setCodRuleName(codNextDayRule.getRuleName());
							tcd.setCodRuleId(codNextDayRule.getChangeOfDayRuleId());
							// Assuming NoPayButGuar
							BigDecimal mult = BigDecimal.ZERO;
							
							if (codNextDayRule.getProcessOption().startsWith("PayMin")) {
								mult = new BigDecimal(codNextDayRule.getProcessOption().substring(6)).multiply(MULTIPLIER_100X);
							} else if (codNextDayRule.getProcessOption().startsWith("DoubleMults")) {
								mult = punchData.getMultiplier().multiply(new BigDecimal(2));
							}
							
							if (htgDayPunchData.getIsActualWork() == 1 || otRule.getIsOtOnElapsed() == 1) {
								// Check whether worked hours + punch time fit into the OT Grid row.,
								if (hoursWorked.add(htgDayPunchData.getPunchTime()).compareTo(otRuleMultiplier.getRuleHours()) <= 0) {
									// hours worked is less than OT grid rule hours, assign OT multiplier to punch hours
									hoursWorked = hoursWorked.add(htgDayPunchData.getPunchTime());
									punchData.setPunchTime(htgDayPunchData.getPunchTime());
									punchData.setMultiplier(otRuleMultiplier.getRuleMultiplier());
									
									// Mark punch data as completed
									htgDayPunchData.setIsCalculated(1);
									
									if (codNextDayRule.getProcessOption().startsWith("NoPayButGuar")) {
										punchData.setMultiplier(BigDecimal.ZERO);
									} else if (mult.compareTo(punchData.getMultiplier()) > 0) {
										punchData.setMultiplier(mult);
									}
									break;
								} else if (hoursWorked.compareTo(otRuleMultiplier.getRuleHours()) < 0) {
									// if partial hours worked is less than OT grid rule hours, assign OT multiplier to punch hours
									BigDecimal temp = otRuleMultiplier.getRuleHours().subtract(hoursWorked);
									punchData.setPunchTime(temp);						
									punchData.setEndTime(punchData.getStartTime().add(temp));
									
									// Remove partial allocated hours from punch data and continue to iterate through next OT rule grid.
									htgDayPunchData.setPunchTime(htgDayPunchData.getPunchTime().subtract(temp));
									htgDayPunchData.setStartTime(htgDayPunchData.getStartTime().add(temp));
									hoursWorked = hoursWorked.add(temp);
									
									// Load next OT rule grid details
									otRuleMultiplier = otRuleDetailMultipliers.get(++i);
									otRule.setCurrentIndicator(i);
								}  else if (hoursWorked.compareTo(otRuleMultiplier.getRuleHours()) >= 0) {
									// Load next OT rule grid details
									otRuleMultiplier = otRuleDetailMultipliers.get(++i);
									otRule.setCurrentIndicator(i);
									correctPunchList.remove(punchData);
								}
							} else {
								// Meal
								htgDayPunchData.setIsCalculated(1);
							}
							
							if (codNextDayRule.getProcessOption().startsWith("NoPayButGuar")) {
								punchData.setMultiplier(BigDecimal.ZERO);
							} else if (mult.compareTo(punchData.getMultiplier()) > 0) {
								punchData.setMultiplier(mult);
							}
						
						} else if (DAY6.equalsIgnoreCase(codNextDayRule.getProcessOption())
								|| DAY7.equalsIgnoreCase(codNextDayRule.getProcessOption())
								|| DEFAULT.equalsIgnoreCase(codRule == null ? "" : codRule.getProcessOption()) 
								|| "Holiday".equalsIgnoreCase(codNextDayRule.getProcessOption())) {
							// iterate with new COD- OT multiplier
							if (!isCodBandAssigned) {
								isCodBandAssigned = true;
								i = 0;
								hoursWorked = BigDecimal.ZERO;
							}
							
							otRuleDetailMultipliers = codNextDayRule.getOtRuleMultiplierDetailList();
							otRuleMultiplier = otRuleDetailMultipliers.get(i);
							
							// If not actual work, don't allocate through OT rule
							if (htgDayPunchData.getIsActualWork() == 1 || otRule.getIsOtOnElapsed() == 1) {
								// Check whether worked hours + punch time fit into the OT Grid row.,
								if (hoursWorked.add(htgDayPunchData.getPunchTime()).compareTo(otRuleMultiplier.getRuleHours()) <= 0) {
									// hours worked is less than OT grid rule hours, assign OT multiplier to punch hours
									hoursWorked = hoursWorked.add(htgDayPunchData.getPunchTime());
									punchData.setPunchTime(htgDayPunchData.getPunchTime());
									punchData.setMultiplier(otRuleMultiplier.getRuleMultiplier());
									
									// Mark punch data as completed
									htgDayPunchData.setIsCalculated(1);
									break;
								} else if (hoursWorked.compareTo(otRuleMultiplier.getRuleHours()) < 0) {
									// if partial hours worked is less than OT grid rule hours, assign OT multiplier to punch hours
									BigDecimal temp = otRuleMultiplier.getRuleHours().subtract(hoursWorked);
									punchData.setPunchTime(temp);						
									punchData.setEndTime(punchData.getStartTime().add(temp));
									punchData.setMultiplier(otRuleMultiplier.getRuleMultiplier());
									
									// Remove partial allocated hours from punch data and continue to iterate through next OT rule grid.
									htgDayPunchData.setPunchTime(htgDayPunchData.getPunchTime().subtract(temp));
									htgDayPunchData.setStartTime(htgDayPunchData.getStartTime().add(temp));
									hoursWorked = hoursWorked.add(temp);

									// Load next OT rule grid details
									otRuleMultiplier = otRuleDetailMultipliers.get(++i);
									otRule.setCurrentIndicator(i);
								}  else if (hoursWorked.compareTo(otRuleMultiplier.getRuleHours()) >= 0) {
									// Load next OT rule grid details
									otRuleMultiplier = otRuleDetailMultipliers.get(++i);
									otRule.setCurrentIndicator(i);
									correctPunchList.remove(punchData);
								}
							} else {
								// Meal
								htgDayPunchData.setIsCalculated(1);
							}
						}
					
					}
					
				} else {
					// If not actual work, don't allocate through OT rule
					if (htgDayPunchData.getIsActualWork() == 1 || otRule.getIsOtOnElapsed() == 1) {
					/*	if(j== punchList.size()-1 && tcd.getSickOrVacation()!=null && "SB".equalsIgnoreCase(tcd.getSickOrVacation()) && tcd.getSickOrVacationHours()!=null && !PUNCH_TYPE_MEAL.equalsIgnoreCase(htgDayPunchData.getPunchType())) {
							BigDecimal punchTime = htgDayPunchData.getEndTime().subtract(htgDayPunchData.getStartTime());
							//	htgDayPunchData.setEndTime(htgDayPunchData.getEndTime().add(tcd.getSickOrVacationHours()));
								htgDayPunchData.setPunchTime(punchTime.add(tcd.getSickOrVacationHours()));
						}*/
						// Check whether worked hours + punch time fit into the OT Grid row.,
						if (hoursWorked.add(htgDayPunchData.getPunchTime()).compareTo(otRuleMultiplier.getRuleHours()) <= 0) {
							// hours worked is less than OT grid rule hours, assign OT multiplier to punch hours
							hoursWorked = hoursWorked.add(htgDayPunchData.getPunchTime());
							punchData.setPunchTime(htgDayPunchData.getPunchTime());
							
							// Mark punch data as completed
							htgDayPunchData.setIsCalculated(1);
							if(tcd.getTravelHours().compareTo(BigDecimal.ZERO)>0 && tcd.getTimeOut().compareTo(htgDayPunchData.getEndTime())==0) {
								HtgDayPunchData DTpunchData;
								int travelIndicator=otRule.getCurrentIndicator();
								BigDecimal regWorkedHrs=otRuleDetailMultipliers.get(0).getRuleHours();
								BigDecimal elapsedTravelHrs=BigDecimal.ZERO;
								
								if(hoursWorked.add(tcd.getTravelHours()).compareTo(otRuleMultiplier.getRuleHours())<=0 ) {
									DTpunchData = new HtgDayPunchData();
									DTpunchData.setMultiplier(otRuleMultiplier.getRuleMultiplier());
									DTpunchData.setPunchType(TC_STATUS_TRAVEL);
									DTpunchData.setIsActualWork(htgDayPunchData.getIsActualWork());
									DTpunchData.setIsGuaranteedWork(htgDayPunchData.getIsGuaranteedWork());
									DTpunchData.setIsTravel(1);
									DTpunchData.setIsOnGoldTime(0);
									DTpunchData.setIsCalculated(1);
									DTpunchData.setPunchTime(tcd.getTravelHours());
									correctPunchList.add(DTpunchData);
								}else {
									//otRule.getCurrentIndicator()
									for(int k=0;k<otRuleDetailMultipliers.size()-1; k++) {
										if(hoursWorked.add(tcd.getTravelHours()).compareTo(otRuleDetailMultipliers.get(0).getRuleHours())>0) {
												//&& (k==0 || 
													//	((k+1)>0 && hoursWorked.add(tcd.getTravelHours().subtract(elapsedTravelHrs)).compareTo(otRuleDetailMultipliers.get(k+1).getRuleHours())<=0))) {
											travelIndicator=k+1;
											BigDecimal tvPunchTime = hoursWorked.add(tcd.getTravelHours().subtract(elapsedTravelHrs))
													.compareTo(otRuleDetailMultipliers.get(travelIndicator).getRuleHours())>0
													? ( tcd.getTravelHours().subtract(elapsedTravelHrs).compareTo(otRuleDetailMultipliers.get(travelIndicator).getRuleHours().subtract(hoursWorked))>0 
															? otRuleDetailMultipliers.get(travelIndicator).getRuleHours().subtract(hoursWorked)
															: tcd.getTravelHours().subtract(elapsedTravelHrs)
													): tcd.getTravelHours().subtract(elapsedTravelHrs);
											if(hoursWorked.compareTo(otRuleDetailMultipliers.get(travelIndicator).getRuleHours())==0
													|| tvPunchTime.compareTo(BigDecimal.ZERO)<0) {
												continue;
											}
											
											DTpunchData = new HtgDayPunchData();
											DTpunchData.setMultiplier(otRuleDetailMultipliers.get(travelIndicator).getRuleMultiplier());
											DTpunchData.setPunchType(TC_STATUS_TRAVEL);
											DTpunchData.setIsActualWork(htgDayPunchData.getIsActualWork());
											DTpunchData.setIsGuaranteedWork(htgDayPunchData.getIsGuaranteedWork());
											DTpunchData.setIsTravel(1);
											DTpunchData.setIsOnGoldTime(0);
											DTpunchData.setIsCalculated(1);
											DTpunchData.setPunchTime(tvPunchTime);
											correctPunchList.add(DTpunchData);
											elapsedTravelHrs=elapsedTravelHrs.add(DTpunchData.getPunchTime());
											if(tcd.getTravelHours().subtract(elapsedTravelHrs).compareTo(BigDecimal.ZERO)==0) {
												break;
											}
										}
									}
									//DTpunchData.setMultiplier(otRuleDetailMultipliers.get(travelIndicator).getRuleMultiplier());
								}	
							}
							break;
						} else if (hoursWorked.compareTo(otRuleMultiplier.getRuleHours()) < 0) {
							// if partial hours worked is less than OT grid rule hours, assign OT multiplier to punch hours
							BigDecimal temp = otRuleMultiplier.getRuleHours().subtract(hoursWorked);
							punchData.setPunchTime(temp);						
							punchData.setEndTime(punchData.getStartTime().add(temp));
							
							// Remove partial allocated hours from punch data and continue to iterate through next OT rule grid.
							htgDayPunchData.setPunchTime(htgDayPunchData.getPunchTime().subtract(temp));
							htgDayPunchData.setStartTime(htgDayPunchData.getStartTime().add(temp));
							hoursWorked = hoursWorked.add(temp);
							
							// Load next OT rule grid details
							otRuleMultiplier = otRuleDetailMultipliers.get(++i);
							otRule.setCurrentIndicator(i);
						}  else if (hoursWorked.compareTo(otRuleMultiplier.getRuleHours()) >= 0) {
							// Load next OT rule grid details
							otRuleMultiplier = otRuleDetailMultipliers.get(++i);
							otRule.setCurrentIndicator(i);
							correctPunchList.remove(punchData);
						}
					} else {
						if (hoursWorked.add(htgDayPunchData.getPunchTime()).compareTo(otRuleMultiplier.getRuleHours()) <= 0) {
							break;
						} else if (hoursWorked.compareTo(otRuleMultiplier.getRuleHours()) < 0) {
							//System.out.println("Allocated partial Meal hours " + otRuleMultiplier.getRuleHours().subtract(hoursWorked) + " in " + otRuleMultiplier.getRuleMultiplier() + STR_X);
							// do nothing
						}
						htgDayPunchData.setPunchTime(BigDecimal.ZERO);
						htgDayPunchData.setIsCalculated(1);
					}
				}
			}
		}
		
		// If there are punches at gold time. Add it to the end of other punches
		if (!goldTimePunches.isEmpty()) {
			for (i = goldTimePunches.size() - 1; i >= 0; i--) {
				correctPunchList.add(goldTimePunches.get(i));
			}
			
		}
		// All real data.
		for (HtgDayPunchData htgDayPunchData2 : correctPunchList) {
			htgDayPunchData2.setIsCalculated(0);
		}
		
		return correctPunchList;
	}catch(Exception e) {
		TcHtgLog logHtgE=new TcHtgLog();
		logHtgE.setBatchId(htgLog.get(htgLog.keySet().toArray()[0]).getBatchId());
		logHtgE.setFirstName(CommonUtil.nullCheck(htgLog.get(htgLog.keySet().toArray()[0]).getFirstName()));
		logHtgE.setHeaderId(htgLog.get(htgLog.keySet().toArray()[0]).getHeaderId());
		logHtgE.setLast4Ssn(CommonUtil.nullCheck(htgLog.get(htgLog.keySet().toArray()[0]).getLast4Ssn()));
		logHtgE.setLastName(CommonUtil.nullCheck(htgLog.get(htgLog.keySet().toArray()[0]).getLastName()));
		logHtgE.setMessage("applyOtRule ends with Exception "+ExceptionUtils.getStackTrace(e));
		logHtgE.setCreatedBy(Long.valueOf(htgLog.get(htgLog.keySet().toArray()[0]).getCreatedBy()));
		logHtgE.setStep(methodName+"-ends");
		logHtgE.setCreatedOn(new Date());
		htgLog.put(logHtgE.getStep(),logHtgE);
		throw e;
		
	}
	}
	
	private List<HtgDayPunchData> checkForWeeklyOt(CrewTimeCardHtgDetails htgDetails, HtgTimecardDayDto tcd, HtgOtRule otRule, HtgMpRule mpRule, HtgCodRule codRule, List<HtgDayPunchData> punchList) {
		List<HtgDayPunchData> correctPunchList = new ArrayList<HtgDayPunchData>();
		
		// Iterate each time card punch and apply OT rule. 
		for (HtgDayPunchData htgDayPunchData : punchList) {
			HtgDayPunchData punchData = new HtgDayPunchData();
			try {
				BeanUtils.copyProperties(punchData, htgDayPunchData);
			} catch (Exception e) {
				// No need to handle. It will never happen
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			}
			
			correctPunchList.add(punchData);
			
			if ("1x".equals(otRule.getWeekTotalCalcMethod()) && htgDayPunchData.getMultiplier().compareTo(MULTIPLIER_100X) == 0) {
				if (htgDetails.getPrevious1xWeekHours().compareTo(otRule.getWeekOtAfter()) >= 0) {
					//  check whether previous total hours already crossed weekly OT
					htgDetails.setPrevious1xWeekHours(htgDetails.getPrevious1xWeekHours().add(htgDayPunchData.getPunchTime()));
					punchData.setIsWeeklyOt(1);
					punchData.setMultiplier(MULTIPLIER_150X);
					htgDayPunchData.setIsCalculated(1);
					continue;
				} else if (htgDayPunchData.getPunchTime().add(htgDetails.getPrevious1xWeekHours()).compareTo(otRule.getWeekOtAfter()) <= 0) {
					// check current punch data + previous hours is less than the weekly OT
					htgDetails.setPrevious1xWeekHours(htgDetails.getPrevious1xWeekHours().add(htgDayPunchData.getPunchTime()));
					htgDayPunchData.setIsCalculated(1);
					continue;
				} else {
					// If partially greater than weekly OT, then divide the punch data.
					HtgDayPunchData newPunchData = new HtgDayPunchData();
					
					try {
						BeanUtils.copyProperties(newPunchData, htgDayPunchData);
					} catch (Exception e) {
						// No need to handle. It will never happen
						logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
					}
					
					BigDecimal temp = htgDayPunchData.getPunchTime().add(htgDetails.getPrevious1xWeekHours()).subtract(otRule.getWeekOtAfter());
					
					punchData.setPunchTime(htgDayPunchData.getPunchTime().subtract(temp));						
					punchData.setEndTime(punchData.getEndTime().add(temp));
					htgDetails.setPrevious1xWeekHours(htgDetails.getPrevious1xWeekHours().add(punchData.getPunchTime()));
					
					// Remove partial allocated hours from punch data and continue to iterate.
					newPunchData.setMultiplier(MULTIPLIER_150X);
					newPunchData.setIsWeeklyOt(1);
					newPunchData.setPunchTime(temp);
					newPunchData.setStartTime(punchData.getEndTime());
					newPunchData.setStartTime(htgDayPunchData.getEndTime());
					
					htgDetails.setPrevious1xWeekHours(htgDetails.getPrevious1xWeekHours().add(temp));
					
					htgDayPunchData.setIsCalculated(1);
					
					correctPunchList.add(newPunchData);
				}
				
			} else if ("1xWrk".equals(otRule.getWeekTotalCalcMethod()) && TC_STATUS_WORK.equalsIgnoreCase(tcd.getWorkStatus()) && htgDayPunchData.getMultiplier().compareTo(MULTIPLIER_100X) == 0) {
				
				if (htgDetails.getPrevious1xWeekWorkHours().compareTo(otRule.getWeekOtAfter()) >= 0) {
					//  check whether previous total hours already crossed weekly OT
					htgDetails.setPrevious1xWeekWorkHours(htgDetails.getPrevious1xWeekWorkHours().add(htgDayPunchData.getPunchTime()));
					punchData.setIsWeeklyOt(1);
					punchData.setMultiplier(MULTIPLIER_150X);
					htgDayPunchData.setIsCalculated(1);
					continue;
				} else if (htgDayPunchData.getPunchTime().add(htgDetails.getPrevious1xWeekWorkHours()).compareTo(otRule.getWeekOtAfter()) <= 0) {
					// check current punch data + previous hours is less than the weekly OT
					if (htgDayPunchData.getIsActualWork() == 1) {
						htgDetails.setPrevious1xWeekWorkHours(htgDetails.getPrevious1xWeekWorkHours().add(htgDayPunchData.getPunchTime()));
						htgDayPunchData.setIsCalculated(1);
					}
					continue;
				} else {
					// If partially greater than weekly OT, then divide the punch data.
					HtgDayPunchData newPunchData = new HtgDayPunchData();
					
					try {
						BeanUtils.copyProperties(newPunchData, htgDayPunchData);
					} catch (Exception e) {
						// No need to handle. It will never happen
						logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
					}
					
					BigDecimal temp = htgDayPunchData.getPunchTime().add(htgDetails.getPrevious1xWeekWorkHours()).subtract(otRule.getWeekOtAfter());
					
					punchData.setPunchTime(htgDayPunchData.getPunchTime().subtract(temp));						
					punchData.setEndTime(punchData.getEndTime().add(temp));
					htgDetails.setPrevious1xWeekWorkHours(htgDetails.getPrevious1xWeekWorkHours().add(punchData.getPunchTime()));
					
					// Remove partial allocated hours from punch data and continue to iterate.
					newPunchData.setMultiplier(MULTIPLIER_150X);
					newPunchData.setIsWeeklyOt(1);
					newPunchData.setPunchTime(temp);
					newPunchData.setStartTime(punchData.getEndTime());
					newPunchData.setStartTime(htgDayPunchData.getEndTime());
					
					htgDetails.setPrevious1xWeekWorkHours(htgDetails.getPrevious1xWeekWorkHours().add(temp));
					
					htgDayPunchData.setIsCalculated(1);
					
					correctPunchList.add(newPunchData);
				}
				
			} else if ("ALL".equals(otRule.getWeekTotalCalcMethod()) && htgDayPunchData.getMultiplier().compareTo(MULTIPLIER_200X) < 0) {
				// Include All pay code
				if (htgDetails.getPreviousWeekHours().compareTo(otRule.getWeekOtAfter()) >= 0) {
					//  check whether previous total hours already crossed weekly OT
					htgDetails.setPreviousWeekHours(htgDetails.getPreviousWeekHours().add(htgDayPunchData.getPunchTime()));
					punchData.setMultiplier(MULTIPLIER_150X);
					punchData.setIsWeeklyOt(1);
					htgDayPunchData.setIsCalculated(1);
					continue;
				} else if (htgDayPunchData.getPunchTime().add(htgDetails.getPreviousWeekHours()).compareTo(otRule.getWeekOtAfter()) <= 0) {
					// check current punch data + previous hours is less than the weekly OT
					htgDetails.setPreviousWeekHours(htgDetails.getPreviousWeekHours().add(htgDayPunchData.getPunchTime()));
					htgDayPunchData.setIsCalculated(1);
					continue;
				} else {
					// If partially greater than weekly OT, then divide the punch data.
					HtgDayPunchData newPunchData = new HtgDayPunchData();
					
					try {
						BeanUtils.copyProperties(newPunchData, htgDayPunchData);
					} catch (Exception e) {
						// No need to handle. It will never happen
						logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
					}
					
					BigDecimal temp = htgDayPunchData.getPunchTime().add(htgDetails.getPreviousWeekHours()).subtract(otRule.getWeekOtAfter());
					
					punchData.setPunchTime(htgDayPunchData.getPunchTime().subtract(temp));						
					punchData.setEndTime(punchData.getEndTime().add(temp));
					htgDetails.setPreviousWeekHours(htgDetails.getPreviousWeekHours().add(punchData.getPunchTime()));
					
					// Remove partial allocated hours from punch data and continue to iterate.
					newPunchData.setMultiplier(MULTIPLIER_150X);
					newPunchData.setIsWeeklyOt(1);
					newPunchData.setPunchTime(temp);
					newPunchData.setStartTime(punchData.getEndTime());
					newPunchData.setStartTime(htgDayPunchData.getEndTime());
					
					htgDetails.setPreviousWeekHours(htgDetails.getPreviousWeekHours().add(temp));
					
					htgDayPunchData.setIsCalculated(1);
					
					correctPunchList.add(newPunchData);
				}
				
			} else if ("ALLWk".equals(otRule.getWeekTotalCalcMethod()) && TC_STATUS_WORK.equalsIgnoreCase(tcd.getWorkStatus()) && htgDayPunchData.getMultiplier().compareTo(MULTIPLIER_200X) < 0) {

				// Include All pay code
				if (htgDetails.getPreviousWeekWorkHours().compareTo(otRule.getWeekOtAfter()) >= 0) {
					//  check whether previous total hours already crossed weekly OT
					htgDetails.setPreviousWeekWorkHours(htgDetails.getPreviousWeekWorkHours().add(htgDayPunchData.getPunchTime()));
					punchData.setMultiplier(MULTIPLIER_150X);
					punchData.setIsWeeklyOt(1);
					htgDayPunchData.setIsCalculated(1);
					continue;
				} else if (htgDayPunchData.getPunchTime().add(htgDetails.getPreviousWeekWorkHours()).compareTo(otRule.getWeekOtAfter()) <= 0) {
					// check current punch data + previous hours is less than the weekly OT
					if (htgDayPunchData.getIsActualWork() == 1) {
						htgDetails.setPreviousWeekWorkHours(htgDetails.getPreviousWeekWorkHours().add(htgDayPunchData.getPunchTime()));
						htgDayPunchData.setIsCalculated(1);
					}
					continue;
				} else {
					// If partially greater than weekly OT, then divide the punch data.
					HtgDayPunchData newPunchData = new HtgDayPunchData();
					
					try {
						BeanUtils.copyProperties(newPunchData, htgDayPunchData);
					} catch (Exception e) {
						// No need to handle. It will never happen
						logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
					}
					
					BigDecimal temp = htgDayPunchData.getPunchTime().add(htgDetails.getPreviousWeekWorkHours()).subtract(otRule.getWeekOtAfter());
					
					punchData.setPunchTime(htgDayPunchData.getPunchTime().subtract(temp));						
					punchData.setEndTime(punchData.getEndTime().add(temp));
					htgDetails.setPreviousWeekWorkHours(htgDetails.getPreviousWeekWorkHours().add(punchData.getPunchTime()));
					
					// Remove partial allocated hours from punch data and continue to iterate.
					newPunchData.setMultiplier(MULTIPLIER_150X);
					newPunchData.setIsWeeklyOt(1);
					newPunchData.setPunchTime(temp);
					newPunchData.setStartTime(punchData.getEndTime());
					newPunchData.setStartTime(htgDayPunchData.getEndTime());
					
					htgDetails.setPreviousWeekWorkHours(htgDetails.getPreviousWeekWorkHours().add(temp));
					
					htgDayPunchData.setIsCalculated(1);
					
					correctPunchList.add(newPunchData);
				}
			} else if ("DST7D".equals(otRule.getWeekTotalCalcMethod())) {
				// TODO - Need to check
			} else if ("SAG7D".equals(otRule.getWeekTotalCalcMethod())) {
				// TODO - Need to check
			}
			
			
			
		}
		
		return correctPunchList;
	}
	
	private BigDecimal roundHoursByPunchTime(BigDecimal hours,
			Integer roundingPunchTime) {
		if (roundingPunchTime < 1000  || roundingPunchTime == 1545) {
			return roundHoursByPunchTimeUp(hours, roundingPunchTime);
		} 
		return hours;
	}

	// TODO: Verify again for better logic
	private BigDecimal roundHoursByPunchTimeUp(BigDecimal hours, Integer roundingPunchTime) {
		int intHours = hours.intValue();
		BigDecimal decimal = hours.subtract(new BigDecimal(intHours));

		if (roundingPunchTime == 120) {
			// Round to next 2 hours
			if (decimal.compareTo(BigDecimal.ZERO) != 0) {
				hours = new BigDecimal(intHours + 2);
			} else {
				if (intHours % 2 != 0) {
					hours = new BigDecimal(intHours + 1);
				}
			}
		} else if (roundingPunchTime == 60) {
			// Round to next 1 hours
			if (decimal.compareTo(BigDecimal.ZERO) != 0) {
				hours = new BigDecimal(intHours + 1);
			}
		} else if (roundingPunchTime == 30) {
			// Round to nearest 30 Minute Interval
			if ((decimal.compareTo(BigDecimal.ZERO) != 0)
					&& (decimal.compareTo(new BigDecimal("0.50")) != 0)) {

				if ((decimal.compareTo(BigDecimal.ZERO) > 0)
						&& (decimal.compareTo(new BigDecimal("0.50")) < 0)) {

					decimal = new BigDecimal("0.50");

				} else {

					decimal = BigDecimal.ONE;

				}

				hours = new BigDecimal(intHours).add(decimal);

			}
		} else if (roundingPunchTime == 15) {
			// Round to nearest 15 Minute Interval
			if ((decimal.compareTo(BigDecimal.ZERO) != 0)
					&& (decimal.compareTo(new BigDecimal("0.25")) != 0)
					&& (decimal.compareTo(new BigDecimal("0.50")) != 0)
					&& (decimal.compareTo(new BigDecimal("0.75")) != 0)) {

				if ((decimal.compareTo(BigDecimal.ZERO) > 0)
						&& (decimal.compareTo(new BigDecimal("0.25")) < 0)) {

					decimal = new BigDecimal("0.25");

				} else {

					if ((decimal.compareTo(new BigDecimal("0.25")) > 0)
							&& (decimal.compareTo(new BigDecimal("0.50")) < 0)) {

						decimal = new BigDecimal("0.50");

					} else {

						if ((decimal.compareTo(new BigDecimal("0.50")) > 0)
								&& (decimal.compareTo(new BigDecimal("0.75")) < 0)) {

							decimal = new BigDecimal("0.75");

						} else {

							decimal = BigDecimal.ONE;

						}

					}

				}

				hours = new BigDecimal(intHours).add(decimal);

			}
		} else if (roundingPunchTime == 12) {
			// Round to nearest 12 Minute Interval
			if ((decimal.compareTo(BigDecimal.ZERO) != 0)
					&& (decimal.compareTo(new BigDecimal("0.20")) != 0)
					&& (decimal.compareTo(new BigDecimal("0.40")) != 0)
					&& (decimal.compareTo(new BigDecimal("0.60")) != 0)
					&& (decimal.compareTo(new BigDecimal("0.80")) != 0)) {

				if ((decimal.compareTo(BigDecimal.ZERO) > 0)
						&& (decimal.compareTo(new BigDecimal("0.20")) < 0)) {

					decimal = new BigDecimal("0.20");

				} else {

					if ((decimal.compareTo(new BigDecimal("0.20")) > 0)
							&& (decimal.compareTo(new BigDecimal("0.40")) < 0)) {

						decimal = new BigDecimal("0.40");

					} else {

						if ((decimal.compareTo(new BigDecimal("0.40")) > 0)
								&& (decimal.compareTo(new BigDecimal("0.60")) < 0)) {

							decimal = new BigDecimal("0.60");

						} else {

							if ((decimal.compareTo(new BigDecimal("0.60")) > 0)
									&& (decimal
											.compareTo(new BigDecimal("0.80")) < 0)) {

								decimal = new BigDecimal("0.80");

							} else {

								decimal = BigDecimal.ONE;

							}

						}

					}

				}
				hours = new BigDecimal(intHours).add(decimal);
			}
		}
		
		if (roundingPunchTime == 10) {
			// Round to nearest 10 Minute Interval
			if ((decimal.compareTo(BigDecimal.ZERO) != 0)
					&& (decimal.compareTo(new BigDecimal("0.1667")) != 0)
					&& (decimal.compareTo(new BigDecimal("0.3344")) != 0)
					&& (decimal.compareTo(new BigDecimal("0.50")) != 0)
					&& (decimal.compareTo(new BigDecimal("0.6667")) != 0)
					&& (decimal.compareTo(new BigDecimal("0.8334")) != 0)) {

				if ((decimal.compareTo(BigDecimal.ZERO) > 0)
						&& (decimal.compareTo(new BigDecimal("0.1667")) < 0)) {
					decimal = new BigDecimal("0.1667");
				} else if ((decimal.compareTo(new BigDecimal("0.1667")) > 0)
						&& (decimal.compareTo(new BigDecimal("0.3344")) < 0)) {
					decimal = new BigDecimal("0.3344");
				} else if ((decimal.compareTo(new BigDecimal("0.3344")) > 0)
						&& (decimal.compareTo(new BigDecimal("0.50")) < 0)) {
					decimal = new BigDecimal("0.50");
				} else if ((decimal.compareTo(new BigDecimal("0.50")) > 0)
						&& (decimal.compareTo(new BigDecimal(
								"0.6667")) < 0)) {
					decimal = new BigDecimal("0.6667");
				} else if ((decimal
						.compareTo(new BigDecimal("0.6667")) > 0)
						&& (decimal.compareTo(new BigDecimal(
								"0.8334")) < 0)) {
					decimal = new BigDecimal("0.8334");
				} else {
					decimal = BigDecimal.ONE;
				}
				hours = new BigDecimal(intHours).add(decimal);
			}
		} else if (roundingPunchTime == 6) {
			// Round to nearest 6 Minute Interval
			// If 0.0 - 0.10 ==> 0.10
			if (decimal.compareTo(decimal.setScale(1, RoundingMode.HALF_UP)) != 0) {
				decimal = decimal.setScale(1, RoundingMode.HALF_UP);
				hours = new BigDecimal(intHours).add(decimal);
			}
		} else if (roundingPunchTime == 1545) {
			// Round to nearest 15 or 45 Minute Interval
			if ((decimal.compareTo(new BigDecimal("0.25")) != 0)
					&& (decimal.compareTo(new BigDecimal("0.75")) != 0)) {

				if ((decimal.compareTo(new BigDecimal("0.75")) > 0)
						|| (decimal.compareTo(new BigDecimal("0.25")) < 0)) {

					decimal = new BigDecimal("0.25");

				} else {

					decimal = new BigDecimal("0.75");

				}

				hours = new BigDecimal(intHours).add(decimal);

			}

		}
		return hours;
	}
	
	// Init rates 
	public void initRates(HtgTimecardHeaderDto tch, HtgTimecardDayDto timecardDay, CrewTimeCardHtgDetails htgDetails, HtgOtRule otRule, HtgCdRule cdRule, int dayIndex) throws Exception { 
		hoursPerDay = BigDecimal.ZERO;
		hours = BigDecimal.ZERO;
		Date gDate = null;
		try {
			gDate = sdf.parse(timecardDay.getGridDate());
		} catch(Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
        
		if (timecardDay.getGuaranteeHours().compareTo(BigDecimal.ZERO) != 0) {
			hours = timecardDay.getGuaranteeHours();
		} else {
			hours = tch.getGuaranteeHours();
		}
		
		// Need to get Guaranteed hours per day
		if (tch.getRateUnit().equalsIgnoreCase(RATE_UNIT_WEEK)) {
			
			if (hours.compareTo(HOURS_24) > 0) {
				
				if (tch.getGuaranteeDays() != 0) {
					hours = hours.divide(new BigDecimal(tch.getGuaranteeDays()), 4, RoundingMode.HALF_UP);
				} else {
					//Assume 5 day week
					hours = hours.divide(NUMBER_5, 4, RoundingMode.HALF_UP);
				}
			} else if (hours.compareTo(BigDecimal.ZERO) == 0) {
				//Assume 8 hours per day
				hours = NUMBER_8;
			}
		}
		
		if ((tch.getRateUnit().equalsIgnoreCase(RATE_UNIT_WEEK) && tch.getGuaranteeDays() >= timecardDay.getGridConsecutiveDay())
				|| (StringUtils.isBlank(otRule.getWorkTotalDaysToCount()) 
						|| "ALL".equalsIgnoreCase(otRule.getWorkTotalDaysToCount()) 
						|| timecardDay.getGridConsecutiveDay() <= 5 
						|| (timecardDay.getGridConsecutiveDay() <= 6 && STR_DAY1_TO_6.equalsIgnoreCase(otRule.getWorkTotalDaysToCount())))) {
			
			if (tch.getRateUnit().equalsIgnoreCase(RATE_UNIT_WEEK) 
					&& htgDetails.getIsOnCallIndicator() == 0 
					&& timecardDay.getIsHoliday() == 1 
					&& PUNCH_TYPE_WORK.equalsIgnoreCase(timecardDay.getWorkStatus())) {
				htgDetails.setDailyGuaranteeHours(BigDecimal.ZERO);
			} else {
				htgDetails.setDailyGuaranteeHours(hours);
			}
		} else {
			if (tch.getRateUnit().equalsIgnoreCase(RATE_UNIT_WEEK)) {
				// Don't use guaranteed hours outside of regular week
				htgDetails.setDailyGuaranteeHours(BigDecimal.ZERO);
			} else {
				htgDetails.setDailyGuaranteeHours(hours);
			}
		}
		
		if (htgDetails.getDailyGuaranteeHours().compareTo(BigDecimal.ZERO) > 0) {
			hoursPerDay = htgDetails.getDailyGuaranteeHours();
		}
		
		
		if (timecardDay.getMinimumCallHours().compareTo(BigDecimal.ZERO) > 0) {
			htgDetails.setDailyMinCall(timecardDay.getMinimumCallHours());
		} else if (tch.getMinCallHours().compareTo(BigDecimal.ZERO) > 0) {
			htgDetails.setDailyMinCall(tch.getMinCallHours());
		} else if (htgDetails.getIsCommercialCard() == 0) {
			if (!tch.getRateUnit().equalsIgnoreCase(RATE_UNIT_HOUR) && htgDetails.getDailyGuaranteeHours().compareTo(BigDecimal.ZERO) == 0) {
				htgDetails.setDailyMinCall(NUMBER_8);
				tch.setIsSucces(1);
				tch.getMessageList().add(new MessageDto(0, "Minimum Call not designated for this Schedule. Program applied 8 hour Minimum Call on " + sdfShort.format(gDate)));
			} else {
				htgDetails.setDailyMinCall(BigDecimal.ZERO);
			}
		}
		
		timecardDay.setCdRuleName(cdRule.getRuleName());
		
		if (hoursPerDay.compareTo(BigDecimal.ZERO) == 0) {
			hoursPerDay = htgDetails.getDailyMinCall();
		}
	}
	void checkForStandByHours(CrewTimeCardHtgDetails htgDetails, HtgTimecardDayDto timecardDay, List<HtgDayPunchData> modifiedPunchList) {
		BigDecimal paidHours = BigDecimal.ZERO;
		for (HtgDayPunchData punchData : modifiedPunchList) {
			if (PUNCH_TYPE_WORK.equalsIgnoreCase(punchData.getPunchType()) || PUNCH_TYPE_WORK_MEAL.equalsIgnoreCase(punchData.getPunchType())) {
				paidHours = paidHours.add(punchData.getPunchTime());
			}
		}
		HtgDayPunchData lastPunchData = modifiedPunchList.get(modifiedPunchList.size() - 1);
		HtgDayPunchData htgDayPunchData = new HtgDayPunchData();
		htgDayPunchData.setStartTime(lastPunchData.getEndTime());
		htgDayPunchData.setEndTime(lastPunchData.getEndTime().add(timecardDay.getSickOrVacationHours().subtract(paidHours)));
		htgDayPunchData.setIsWeeklyOt(lastPunchData.getIsWeeklyOt());
		htgDayPunchData.setPunchTime(timecardDay.getSickOrVacationHours());
		htgDayPunchData.setPunchType(PUNCH_TYPE_WORK);
		htgDayPunchData.setIsGuaranteedWork(1);
		htgDayPunchData.setIsTravel(TC_STATUS_TRAVEL.equalsIgnoreCase(timecardDay.getWorkStatus()) ? 1 : 0);
		if (htgDetails != null && htgDetails.getOtRules() !=  null && !htgDetails.getOtRules().isEmpty()) {
			HtgOtRule otRule = htgDetails.getOtRules().get(timecardDay.getGridDate());
			if (otRule != null) {
				int i = otRule.getCurrentIndicator();
				List<OtRuleMultiplierDetailDto> otRuleDetailMultipliers = otRule.getOtRuleMultiplierDetailList();
				OtRuleMultiplierDetailDto otRuleMultiplier = otRuleDetailMultipliers.get(i);
				BigDecimal hoursWorked = paidHours;
				BigDecimal standByHours = timecardDay.getSickOrVacationHours();
				while (standByHours.compareTo(new BigDecimal("0.00")) != 0) {
					HtgDayPunchData punchData = new HtgDayPunchData();

					punchData.setPunchType(htgDayPunchData.getPunchType());
					punchData.setStartTime(htgDayPunchData.getStartTime());
					punchData.setEndTime(htgDayPunchData.getEndTime());
					punchData.setIsActualWork(htgDayPunchData.getIsActualWork());
					punchData.setIsGuaranteedWork(htgDayPunchData.getIsGuaranteedWork());
					punchData.setIsWeeklyOt(htgDayPunchData.getIsWeeklyOt());
					punchData.setIsTravel(htgDayPunchData.getIsTravel());
					punchData.setIsOnGoldTime(0);
					punchData.setIsCalculated(1);
					punchData.setMultiplier(otRuleMultiplier.getRuleMultiplier());
					punchData.setStandBy(1);
					modifiedPunchList.add(punchData);

					// If not actual work, don't allocate through OT rule
					// Check whether worked hours + punch time fit into the OT Grid row.,
					if (hoursWorked.add(htgDayPunchData.getPunchTime()).compareTo(otRuleMultiplier.getRuleHours()) <= 0) {
						// hours worked is less than OT grid rule hours, assign OT multiplier to punch hours
						hoursWorked = hoursWorked.add(htgDayPunchData.getPunchTime());
						punchData.setPunchTime(htgDayPunchData.getPunchTime());

						// Mark punch data as completed
						htgDayPunchData.setPunchTime(BigDecimal.ZERO);
						standByHours = standByHours.subtract(punchData.getPunchTime());
						break;
					} else if (hoursWorked.compareTo(otRuleMultiplier.getRuleHours()) < 0) {
						// if partial hours worked is less than OT grid rule hours, assign OT multiplier to punch hours
						BigDecimal temp = otRuleMultiplier.getRuleHours().subtract(hoursWorked);
						punchData.setPunchTime(temp);
						punchData.setEndTime(punchData.getStartTime().add(temp));
						standByHours = standByHours.subtract(temp);
						// Remove partial allocated hours from punch data and continue to iterate through next OT rule grid.
						htgDayPunchData.setPunchTime(htgDayPunchData.getPunchTime().subtract(temp));
						htgDayPunchData.setStartTime(htgDayPunchData.getStartTime().add(temp));
						hoursWorked = hoursWorked.add(temp);

						// Load next OT rule grid details
						otRuleMultiplier = otRuleDetailMultipliers.get(++i);
						otRule.setCurrentIndicator(i);
					} else if (hoursWorked.compareTo(otRuleMultiplier.getRuleHours()) >= 0) {
						otRuleMultiplier = otRuleDetailMultipliers.get(++i);
						otRule.setCurrentIndicator(i);
					}
				}
			}
		}
	}	
}
