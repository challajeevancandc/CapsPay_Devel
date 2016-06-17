package com.capspay.service.timecard.impl;

import static com.capspay.utils.ApplicationConstants.ZERO;
import static com.capspay.utils.HtgConstants.HOURS_24;
import static com.capspay.utils.HtgConstants.PAY_TYPE_REG_CODE;
import static com.capspay.utils.HtgConstants.RATE_UNIT_DAY;
import static com.capspay.utils.HtgConstants.RATE_UNIT_WEEK;
import static com.capspay.utils.HtgConstants.TC_STATUS_HOA;
import static com.capspay.utils.HtgConstants.TC_STATUS_WORK;

import java.lang.reflect.InvocationTargetException;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.apache.commons.beanutils.BeanUtils;
import org.apache.commons.beanutils.BeanUtilsBean;
import org.apache.commons.lang.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.timecard.HtgCalculationDao;
import com.capspay.dto.common.MessageDto;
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
import com.capspay.dto.htg.HtgTimecardDayDto;
import com.capspay.dto.htg.HtgTimecardHeaderDto;
import com.capspay.dto.rules.OtRuleMultiplierDetailDto;
import com.capspay.dto.timecard.CrewTimeCardHtgDetails;
import com.capspay.dto.timecard.CrewTimecardDayDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.TimecardGrossDto;
import com.capspay.service.htg.HtgService;
import com.capspay.service.timecard.TimecardComputeService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.DateUtil;
import com.capspay.utils.HtgConstants;

@Transactional(readOnly = true)
@Service
public class TimecardComputeServiceImpl implements TimecardComputeService {

	private BigDecimal multiplier = ZERO;
	private BigDecimal additionalMultiplier = ZERO;
	private BigDecimal rate = ZERO;
	private BigDecimal subtractMultiplier = ZERO;
	private BigDecimal increment = ZERO;
	private CrewTimecardHeaderDto originalTch;

	BigDecimal additionalGross = ZERO;

	// For RV
	String ruleDurationDaily = "";
	String rulePaymentDaily = "";

	@Autowired
	private HtgCalculationDao htgCalculationDao;

	@Autowired
	private HtgService htgService;

	@Override
	public void processExemptTimecard(CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails) {

		// iterate each time card day

		List<CrewTimecardDayDto> timecardDayList = tch.getTimecardDayList();
		SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
		SimpleDateFormat sdfDow = new SimpleDateFormat("EEE");
		
		int totalWorkDays = 0;
		int monToFridayCount = 0;
		for (CrewTimecardDayDto timecardDay : timecardDayList) {
			try {
				
				//timecardDay.setPriorityDay(workDay.getDay() != 0 ? workDay.getDay() : 7);
				
				if (StringUtils.isNotBlank(timecardDay.getWorkStatus()) && timecardDay.getDeleted() == 0) {
					totalWorkDays++;
					Date gridDate = sdf.parse(timecardDay.getGridDate());
					String dow = sdfDow.format(gridDate);
							
					if (!("SUN".equalsIgnoreCase(dow) || "SAT".equalsIgnoreCase(dow))) {
						monToFridayCount++;
					}
				}
			} catch (ParseException e) {
				e.printStackTrace();
			}
		}

		int guaranteeDays = tch.getGuaranteeDays();
		boolean allowSundayGross = true;
		boolean allowSaturdayGross = true;

		if (RATE_UNIT_WEEK.equals(tch.getRateUnit())) {
			if (totalWorkDays > guaranteeDays) {
				if (guaranteeDays <= 5) {
					allowSaturdayGross = false;
					allowSundayGross = false;
				} else if (guaranteeDays == 6) {
					allowSundayGross = false;
				}
			}

		}
		for (CrewTimecardDayDto timecardDay : timecardDayList) {
			String workStatus = timecardDay.getWorkStatus();
			if (StringUtils.isBlank(workStatus) && timecardDay.getDeleted() == 1) {
				continue;
			}

			String dow = "";
			Calendar cal = Calendar.getInstance();
			try {
				Date gridDate = sdf.parse(timecardDay.getGridDate());
				dow = sdfDow.format(gridDate);
			} catch (Exception e) {
				// Never happen
			}
			
			if (RATE_UNIT_WEEK.equals(tch.getRateUnit()) && ((totalWorkDays == 7 && ("SUN".equalsIgnoreCase(dow) || "SAT".equalsIgnoreCase(dow)))
					|| (totalWorkDays == 6 && "SAT".equalsIgnoreCase(dow))
					|| (totalWorkDays == 6 && monToFridayCount == 5 && "SUN".equalsIgnoreCase(dow)))) {
				System.out.println(dow);
				continue;
			}
			
			System.out.println(dow + "---" +timecardDay.getGridDate());
			
			/*if(RATE_UNIT_WEEK.equals(tch.getRateUnit())){
				if(processedDays > guaranteeDays){
					continue;
				}
			}*/

			BigDecimal hourlyRate = ZERO;
			BigDecimal workedHours = ZERO;
			BigDecimal dailyRate = ZERO;
			BigDecimal guaranteeHours = timecardDay.getGuaranteeHours() != null && timecardDay.getGuaranteeHours().compareTo(ZERO) > 0 ? timecardDay.getGuaranteeHours() : tch.getGuaranteeHours();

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
			// timecardGross.setPayType(PAY_TYPE_REG);
			timecardGross.setMultiplier(100);
			// Find hourly rate & worked hours
			if (RATE_UNIT_DAY.equals(tch.getRateUnit())) {
				guaranteeHours = guaranteeHours.compareTo(ZERO) > 0 ? guaranteeHours : new BigDecimal(8);
				workedHours = guaranteeHours;
				hourlyRate = timecardDay.getPayRate() != null && timecardDay.getPayRate().compareTo(ZERO) > 0 ? timecardDay.getPayRate().divide(workedHours, 6, RoundingMode.HALF_UP) : tch.getNegotiationRate().divide(workedHours, 6, RoundingMode.HALF_UP);
				dailyRate = timecardDay.getPayRate() != null && timecardDay.getPayRate().compareTo(ZERO) > 0 ? timecardDay.getPayRate() : tch.getNegotiationRate();
				timecardGross.setCalcPayRate(dailyRate);
				timecardGross.setHours(new BigDecimal(1));
				timecardGross.setGross(dailyRate);
			} else if (RATE_UNIT_WEEK.equals(tch.getRateUnit())) {
				guaranteeHours = guaranteeHours.compareTo(ZERO) > 0 ? guaranteeHours : new BigDecimal(tch.getGuaranteeDays() * 8);
				workedHours = guaranteeHours.divide(new BigDecimal(tch.getGuaranteeDays()), 6, RoundingMode.HALF_UP);

				hourlyRate = timecardDay.getPayRate() != null && timecardDay.getPayRate().compareTo(ZERO) > 0 ? timecardDay.getPayRate().divide(guaranteeHours, 6, RoundingMode.HALF_UP) : tch.getNegotiationRate().divide(guaranteeHours, 6, RoundingMode.HALF_UP);
				dailyRate = timecardDay.getPayRate() != null && timecardDay.getPayRate().compareTo(ZERO) > 0 ? timecardDay.getPayRate().divide(new BigDecimal(tch.getGuaranteeDays()), 6, RoundingMode.HALF_UP) : tch.getNegotiationRate().divide(new BigDecimal(tch.getGuaranteeDays()), 6, RoundingMode.HALF_UP);
				timecardGross.setCalcPayRate(dailyRate);
				timecardGross.setHours(new BigDecimal(1));
				timecardGross.setGross(dailyRate);

			} else {
				// Assuming hourly rate
				hourlyRate = timecardDay.getPayRate() != null && timecardDay.getPayRate().compareTo(ZERO) > 0 ? timecardDay.getPayRate() : tch.getNegotiationRate();
				workedHours = guaranteeHours;
				timecardGross.setCalcPayRate(hourlyRate);
				timecardGross.setHours(workedHours);
				timecardGross.setGross(hourlyRate.multiply(workedHours));
			}

			timecardGross.setHourlyPayRate(hourlyRate);
			timecardGross.setIsFromCalculation(1);
			timecardGross.setPensionHours(ZERO);
			timecardGross.setContractUnionScheduleOccupationId(timecardDay.getContractUnionScheduleOccupationId());
			timecardGross.setTcFringePayoutId(null);
			timecardGross.setTimecardDayHnwPayoutId(null);
			timecardGross.setDeleted(0);
			timecardGross.setUpdateCount(0);
			timecardGross.setHourlyScaleRate(ZERO);
			timecardGross.setBenefitHourlyScaleRate(ZERO);
			timecardGross.setSickTimeHours(ZERO);
			timecardGross.setIsOverrideSickTimeHours(0);
			timecardGross.setIsHideRate(0);
			timecardGross.setDayNumber(1);
			timecardDay.setGridConsecutiveDay(1);

			ArrayList<TimecardGrossDto> timeCardGrossList = new ArrayList<TimecardGrossDto>();
			timeCardGrossList.add(timecardGross);
			timecardDay.setTimecardGrossList(timeCardGrossList);
		}
	}

	@Override
	public void processNonExemptTimecard(CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails) throws ParseException, IllegalAccessException, InvocationTargetException {

		int firstDayOfTimecard = 1;
		int dayNumber = 1;
		int consecutiveDayNumber = 1;
		boolean prevWeekExist = false;
		int firstDataEntryDay = -1;

		originalTch = new CrewTimecardHeaderDto();
		BeanUtils.copyProperties(originalTch, tch);

		BigDecimal weeklyBumpGross = ZERO;

		System.out.println("2");
		List<CrewTimecardDayDto> timecardDayList = tch.getTimecardDayList();

		// Fetch week time card data
		// find first day with data
		for (CrewTimecardDayDto tcd : timecardDayList) {
			firstDataEntryDay++;
			if (StringUtils.isNotBlank(tcd.getWorkStatus())) {
				htgDetails.setFirstDayToCount(firstDataEntryDay);
				break;
			}
		}

		// Every week is fresh week. no need to verify previous data. Reset day
		// number and consecutive day number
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
		if (!isProdStartWeekApplied && tch.getDayOverride() == 0) {
			determineStartOfWeek(tch, htgDetails, firstDataEntryDay);
		} else if (tch.getDayOverride() != 0) {
			tcd.setGridConsecutiveDay(tch.getDayOverride());
			tcd.setGridDayNumber(tch.getDayOverride());
		}

		dayNumber = tcd.getGridDayNumber();
		consecutiveDayNumber = tcd.getGridConsecutiveDay();

		// Iterate all day data
		// Determine day numbering
		int numIdleDays = 0;
		htgDetails.setIsPreviousDayIdle(0);
		
		boolean isResetDays = false;
		for (int i = firstDataEntryDay; i < 7; i++) {

			tcd = timecardDayList.get(i);
			tcd.setGridIndex(i);
			c.setTime(DateUtil.parseDate(tcd.getGridDate()));

			if (dayNumber > 7 || (producerStartOfWeekDayNumber != null && producerStartOfWeekDayNumber == c.get(Calendar.DAY_OF_WEEK))) {
				dayNumber = 1;
				consecutiveDayNumber = 1;
			}

			HtgCdRule cdRule = getCdRule(tch, htgDetails, tcd, i, consecutiveDayNumber + 1, dayNumber + 1, firstDataEntryDay);
			htgDetails.getCdRules().put(tcd.getGridDate(), cdRule);

			tcd.setPensionHours(cdRule.getPensionHours());
			if (StringUtils.isNotBlank(tcd.getWorkStatus()) && "Work".equalsIgnoreCase(tcd.getWorkStatus())) {

				// If work always increase the consecutive day and work day numbers
				
				if (!isResetDays) {
					if (cdRule.getIsWork() == 1) {
						consecutiveDayNumber++;
						dayNumber++;
					} else if (firstDataEntryDay != i) {
						if (cdRule.getIsCountsToConsec() == 1) {
							consecutiveDayNumber++;
						}

						if (cdRule.getIsCountsToWorkWeek() == 1) {
							dayNumber++;
						}
					}

					if (dayNumber > 7) {
						dayNumber = 1;
						consecutiveDayNumber = 1;
					}
				}
				
				tcd.setGridDayNumber(dayNumber);
				tcd.setGridConsecutiveDay(consecutiveDayNumber);
				htgDetails.setIsPreviousDayIdle(0);
				numIdleDays = 0;
				isResetDays = false;
				htgDetails.setConsecutiveIdleDays(0);
			} else {
				// If there is no work status, check for CD rule whether to
				// count towards work, consecutive or idle days
				// getConsecutiveDayRuleDetails(tch, htgDetails,
				// firstDataEntryDay, consecutiveDayNumber, dayNumber, i);

				// If not work check whether CD rule exists
				if (cdRule.getIsWork() == 1) {
					consecutiveDayNumber++;
					dayNumber++;
				} else if (cdRule != null && cdRule.getCdRuleId() > 0 
						&& !("DOWN".equalsIgnoreCase(tcd.getWorkStatus()) || "Idle".equalsIgnoreCase(tcd.getWorkStatus()))) {
					if (cdRule.getIsCountsToConsec() == 1 && !isResetDays) {
						consecutiveDayNumber++;
					}

					if (cdRule.getIsCountsToWorkWeek() == 1 && !isResetDays) {
						dayNumber++;
					}
					
					if (dayNumber > 7) {
						if (StringUtils.isBlank(tcd.getWorkStatus()) || "DOWN".equalsIgnoreCase(tcd.getWorkStatus()) || "Idle".equalsIgnoreCase(tcd.getWorkStatus())) {
							dayNumber = 0;
							consecutiveDayNumber = 0;
							if (cdRule.getIsCountsToConsec() == 1) {
								consecutiveDayNumber++;
							}

							if (cdRule.getIsCountsToWorkWeek() == 1) {
								dayNumber++;
							}
							
						} else {
							dayNumber = 1;
							consecutiveDayNumber = 1;
						}
						
					}
					
					if (StringUtils.isBlank(tcd.getWorkStatus()) || "Idle".equalsIgnoreCase(tcd.getWorkStatus())) {
						numIdleDays++;
						htgDetails.setIsPreviousDayIdle(1);
						
						if (cdRule.getIsCountsToConsecIdle() == 1) {
							htgDetails.setConsecutiveIdleDays(htgDetails.getConsecutiveIdleDays() + 1);
						}
					}
	
					if (htgDetails.getConsecutiveIdleDays() >= 2 && cdRule.getIsAnyIdleDayBreakWeek() == 1) {
						numIdleDays = 1;
						consecutiveDayNumber = 1;
						dayNumber = 1;
						isResetDays = true;
						htgDetails.setConsecutiveIdleDays(1);
					}

					tcd.setGridConsecutiveDay(consecutiveDayNumber);
					tcd.setGridDayNumber(dayNumber);
				} else {
					// If work always increase the consecutive day and work day numbers
					if (firstDataEntryDay != i) {
						if (cdRule.getIsCountsToConsec() == 1 && !isResetDays) {
							consecutiveDayNumber++;
						}
	
						if (cdRule.getIsCountsToWorkWeek() == 1 && !isResetDays) {
							dayNumber++;
						}
	
						if (cdRule.getIsCountsToConsecIdle() == 1) {
							htgDetails.setConsecutiveIdleDays(htgDetails.getConsecutiveIdleDays() + 1);
						}
	
						if (dayNumber > 7) {
							dayNumber = 1;
							consecutiveDayNumber = 1;
							isResetDays = true;
							htgDetails.setConsecutiveIdleDays(0);
						}

						tcd.setGridConsecutiveDay(consecutiveDayNumber);
						tcd.setGridDayNumber(dayNumber);
						// If Down/Idle and contract has set up to break work week for
						// any Idle days or CD rule has set up to break week for 2 idle
						// days
						if (("DOWN".equalsIgnoreCase(tcd.getWorkStatus()) || "Idle".equalsIgnoreCase(tcd.getWorkStatus())) 
								&& (htgDetails.getIsOneIdleDayBreakWeek() == 1 || (htgDetails.getConsecutiveIdleDays() >= 2 && htgDetails.getIsPreviousDayIdle() == 1 && cdRule.getIsAnyIdleDayBreakWeek() == 1))) {
							consecutiveDayNumber = 1;
							dayNumber = 1;
							isResetDays = true;
						}
					}
	
					if (StringUtils.isBlank(tcd.getWorkStatus()) || "Idle".equalsIgnoreCase(tcd.getWorkStatus())) {
						numIdleDays++;
						htgDetails.setIsPreviousDayIdle(1);
					}
	
					if (htgDetails.getConsecutiveIdleDays() >= 2 && cdRule.getIsAnyIdleDayBreakWeek() == 1) {
						numIdleDays = 1;
						consecutiveDayNumber = 1;
						dayNumber = 1;
						isResetDays = true;
						htgDetails.setConsecutiveIdleDays(1);
					}
				}
			}

			// tcd.setGridDayOfWeek(tcd.getGridConsecutiveDay());
			if ("WORK".equalsIgnoreCase(tcd.getWorkStatus()) || "HOA".equalsIgnoreCase(tcd.getWorkStatus())) {
				htgDetails.setNumberOfDaysWorked(htgDetails.getNumberOfDaysWorked() + 1);
			}
		}
		
		// Check for scale rate validation

		if (tch.getIsSucces() == 0) {
			return;
		}
		
		System.out.println("3");
		// Iterate each day and get rule associated
		for (int i = 0; i < 7; i++) {
			tcd = timecardDayList.get(i);
			
			HtgCdRule cdRule = htgDetails.getCdRules().get(tcd.getGridDate());
			// TODO: Please revisit # 6734 - 6861
			// Non-Blank Work Status or Hours entered
			if (StringUtils.isNotBlank(tcd.getWorkStatus()) || tcd.getTimeIn().compareTo(ZERO) > 0 || tcd.getTimeOut().compareTo(ZERO) > 0) {
				// Get previous time card gross id;
			}

			// Only process if some form of time to calculate, e.g. Work,
			// Holiday, Travel, Idle, or entered hours (work)
			if (StringUtils.isNotBlank(tcd.getWorkStatus()) || tcd.getTimeIn().compareTo(ZERO) > 0 || tcd.getTimeOut().compareTo(ZERO) > 0 || (tcd.getIsHoliday() == 1 && cdRule != null && "NONE".equalsIgnoreCase(cdRule.getPayCode()))) {

				// Load minimum Call set up
				getMinCallHours(tch, htgDetails, tcd);

				// Load MP rule
				htgDetails.getMpRules().put(tcd.getGridDate(), loadMpRuleDetails(tch, htgDetails, tcd));

				// Load NP rule
				if (("WORK".equalsIgnoreCase(tcd.getWorkStatus()) || "HOA".equalsIgnoreCase(tcd.getWorkStatus())) && (tcd.getTimeIn().compareTo(ZERO) > 0 || tcd.getTimeOut().compareTo(ZERO) > 0)) {
					htgDetails.getNpRules().put(tcd.getGridDate(), loadNpRuleDetails(tch, htgDetails, tcd));
				}

				// Load RV Rule
				// htgDetails.getRvRules().put(crewTimecardDayDto.getGridDate(),
				// loadRvRuleDetails(tch, htgDetails, crewTimecardDayDto));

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
				HtgOtRule otRule = loadOtRule(tch, htgDetails, tcd);
				
				if (tch.getIsSucces() == 0) {
					return;
				}
				
				if (otRule == null) {
					tch.setIsSucces(0);
					tch.getMessageList().add(new MessageDto(1, "Overtime rule is not set up. Please contact system support"));
				}
				htgDetails.getOtRules().put(tcd.getGridDate(), otRule);
				
				// Load OT rule for CD set up
				
				if (cdRule != null 
						&& !cdRule.getRuleName().equals("Work Default - GUAR / Neg / Pension - PAID")
						&& (cdRule.getPayCode().equals("GUAR")
							|| cdRule.getPayCode().equals("MCALL")
							|| cdRule.getPayCode().equals("MCALD")
							|| cdRule.getPayCode().equals("FLATG")
							|| cdRule.getPayCode().equals("HALF")
							|| cdRule.getPayCode().equals("WORKG"))) {
				
					HtgOtRule tempOtRule = htgCalculationDao.getOtRuleByRuleForDay1to5(otRule.getOtRuleHeaderId());
					tempOtRule.setOtRuleMultiplierDetailList(htgCalculationDao.getOtRuleMultiplierForDay1to5(otRule.getOtRuleHeaderId()));
					htgDetails.getOtRuleByCd().put(tcd.getGridDate(), tempOtRule);
				}
			}

			if ("W".equals(tch.getRateUnit())) {
				// Bumps for Weekly pay has to be "averaged" across week
				for (CrewTimecardDayDto crewTimecardDayDto : timecardDayList) {
					weeklyBumpGross = weeklyBumpGross.add(crewTimecardDayDto.getBump());
				}
			}
		}

		System.out.println("4");
		BigDecimal hours = tch.getGuaranteeHours();

		if (hours.compareTo(ZERO) == 0) {
			// Assume 40 hours per week
			hours = new BigDecimal("40");
		}

		if (weeklyBumpGross.compareTo(ZERO) != 0) {
			htgDetails.setHourlyBumpRate(weeklyBumpGross.divide(hours, 6, RoundingMode.HALF_UP));
		} else {
			htgDetails.setHourlyBumpRate(ZERO);
		}

		// Need to Pro-rate Weekly Guarantee and "1.5X After" hours
		// TODO: 7154
		
		startHtgService(tch, htgDetails);

		if (htgDetails.getIsOnCallIndicator() == 0 || htgDetails.getIsOnCallPaySameAsNonExempt() == 1 || htgDetails.getIsOnCallPayRv() == 1) {
			// Check for Rest violation rule
			for (int i = 0; i < 7; i++) {
				tcd = tch.getTimecardDayList().get(i);
				
				tcd.setTotalGross(tcd.getTotalGross().setScale(2, RoundingMode.HALF_UP));

				tcd.setRvHours(ZERO);
				if (tcd.getTimeOut().compareTo(ZERO) != 0 && (TC_STATUS_HOA.equalsIgnoreCase(tcd.getWorkStatus()) || TC_STATUS_WORK.equalsIgnoreCase(tcd.getWorkStatus())) && tcd.getForceAlreadyProcessed() == 0) {
					checkForRestViolations(htgDetails, tch, tcd, i);
				}

				// Insert RV gross to TCG
				if (tcd.getRvCalculatedGross().compareTo(ZERO) != 0) {
					TimecardGrossDto tcg = new TimecardGrossDto();
					tcg.setPayTypeCode("RESTV");
					tcg.setPensionHours(ZERO);

					tcg.setGross(tcd.getRvCalculatedGross());

					if (tcd.getRvCalculatedHours().compareTo(ZERO) != 0) {
						tcg.setHours(tcd.getRvCalculatedHours());
						tcg.setCalcPayRate(tcd.getRvCalculatedGross().divide(tcd.getRvCalculatedHours(), 6, RoundingMode.HALF_UP));
					} else {
						tcg.setHours(BigDecimal.ONE);
						tcg.setCalcPayRate(tcd.getRvCalculatedGross());
					}

					tcg.setHourlyPayRate(tcg.getCalcPayRate());
					tcg.setMultiplier(100);
					tcg.setMp1Units(0);
					tcg.setMp2Units(0);
					tcg.setIsActualWork(0);
					tcg.setActualWorkHours(ZERO);

					tcd.getTimecardGrossList().add(tcg);
				}
			}
		}

		
		// distribute gross by client mapping
		
		// update weekly total
		
		// check rounding
		
		// Check for overlapping time cards.
	}
	
	// Check for scale rate validation
	private void validateScaleRate(CrewTimeCardHtgDetails crewTimeCardHtgDetails, HtgTimecardHeaderDto tch, CrewTimecardHeaderDto originalTch) {
		SimpleDateFormat sdfShort = new SimpleDateFormat("MM/dd");
		
		// Check for Day level occupations and validation
		for (HtgTimecardDayDto tcd : tch.getTimecardDayList()) {
			
			BigDecimal scaleRate = tch.getHourlyScaleRate();
			BigDecimal hourlyPayRate = tch.getHourlyPayRate();
			
			if (tcd.getHourlyScaleRate().compareTo(BigDecimal.ZERO) > 0) {
				scaleRate = tch.getHourlyScaleRate();
			}
			
			if (tcd.getHourlyPayRate().compareTo(BigDecimal.ZERO) > 0) {
				hourlyPayRate = tch.getHourlyPayRate();
			}
			Date gDate = null;
			try {
				gDate = DateUtil.parseDate(tcd.getGridDate());
			} catch(Exception e) {
				e.printStackTrace();
			}
			
			HtgCdRule cdRule = crewTimeCardHtgDetails.getCdRules().get(tcd.getGridDate());
			
			if ((hourlyPayRate.compareTo(scaleRate) < 0) 
					  && (originalTch.getIsAllowPayBelowScale() == 0)
					  && (((tcd.getWorkStatus().equalsIgnoreCase("WORK")) 
						  || (tcd.getWorkStatus().equalsIgnoreCase("HOA")))		//Work or HOA
						  || (((originalTch.getClientType().equalsIgnoreCase("COMMERCIAL")) || (originalTch.getClientType().equalsIgnoreCase("FEATURE")))	//Commercial/Feature and Travel or Idle/Paid Idle, Holiday/Paid Holiday
							&& ((tcd.getWorkStatus().equalsIgnoreCase("TRVD"))
		  				      || ((tcd.getWorkStatus().equalsIgnoreCase("IDLE")) && (!cdRule.getPayCode().equalsIgnoreCase("NONE"))) 														
							  || ((tcd.getWorkStatus().startsWith("HOL")) && (!cdRule.getPayCode().equalsIgnoreCase("NONE"))))))) {
				originalTch.setIsSucces(0);
				tch.getMessageList().add(new MessageDto(0, "Hourly Negotiated Rate (" + hourlyPayRate.toString() + ") cannot be less than Scale Rate (" + scaleRate + ") on " + sdfShort.format(gDate)));
//				return crewTimeCardHtgDetails;
			}
			
			if (!tch.getRateUnit().equalsIgnoreCase("H")) {
				String scaleRateUnit = "";
				if (tch.getScaleRateUnit() == null) {
					scaleRateUnit = tch.getRateUnit();
				} else {
					scaleRateUnit = tch.getScaleRateUnit(); 
				}
				//If Daily or Week Rate Unit, also check this scale rate
				if (tch.getRateUnit().equals(scaleRateUnit)) {
					BigDecimal negRate = tch.getNegotiationRate();
					if (tch.getNegotiationRate().compareTo(BigDecimal.ZERO) > 0) {
						negRate = tch.getNegotiationRate();
					}
					BigDecimal scaleRate2 = tch.getHourlyScaleRate();
					
					if ((originalTch.getClientType().equalsIgnoreCase("COMMERCIAL"))
							&& (tcd.getIsHalfDay() == 0)) {
						if (tch.getRateUnit().equalsIgnoreCase("D")) {
							negRate = negRate.divide(tch.getGuaranteeHours(), 6, RoundingMode.HALF_UP);
							scaleRate2 = scaleRate2.divide(tch.getGuaranteeHours(), 6, RoundingMode.HALF_UP);
						} else {
							negRate = negRate.divide(new BigDecimal(tch.getGuaranteeDays()), 6, RoundingMode.HALF_UP);
							negRate = negRate.divide(new BigDecimal("2"), 6, RoundingMode.HALF_UP);
							scaleRate2 = scaleRate2.divide(new BigDecimal(tch.getGuaranteeDays()), 6, RoundingMode.HALF_UP);
							scaleRate2 = scaleRate2.divide(new BigDecimal("2"), 6, RoundingMode.HALF_UP);
						}
					}
					
					if ((negRate.compareTo(scaleRate2) < 0)
							&& (originalTch.getIsAllowPayBelowScale() == 0)
							&& (((tcd.getWorkStatus().equalsIgnoreCase("WORK")) 
									  || (tcd.getWorkStatus().equalsIgnoreCase("HOA")))		//Work or HOA
									  || (((originalTch.getClientType().equalsIgnoreCase("COMMERCIAL")) || (originalTch.getClientType().equalsIgnoreCase("FEATURE")))	//Commercial/Feature and Travel or Idle/Paid Idle, Holiday/Paid Holiday
										&& ((tcd.getWorkStatus().equalsIgnoreCase("TRVD"))
					  				      || ((tcd.getWorkStatus().equalsIgnoreCase("IDLE")) && (!cdRule.getPayCode().equalsIgnoreCase("NONE"))) 														
										  || (tcd.getWorkStatus().startsWith("HOL") && (!cdRule.getPayCode().equalsIgnoreCase("NONE"))))))) {
						String rateUnit = "Daily";
						
						if (tch.getRateUnit().equalsIgnoreCase("W")) {
							rateUnit = "Weekly";
						}
						originalTch.setIsSucces(0);
						tch.getMessageList().add( new MessageDto(0, rateUnit + " Negotiated Rate (" + negRate.toString() + ") cannot be less than Scale Rate (" + scaleRate2 + ") on " + sdfShort.format(gDate)));
//						return crewTimeCardHtgDetails;
					}
				}
			}
		}
	}
	
	private HtgTimecardHeaderDto startHtgService(CrewTimecardHeaderDto originalTch, CrewTimeCardHtgDetails htgDetails) {
		HtgTimecardHeaderDto tch  = new HtgTimecardHeaderDto();
		try {
			
			// copy original time card details to htg time cards for calculation
			
			tch.setTimecardHeaderId(originalTch.getTimecardHeaderId());
			tch.setContractUnionScheduleOccupationId(originalTch.getContractUnionScheduleOccupationId());
			tch.setRateUnit(originalTch.getRateUnit());
			tch.setGuaranteeDays(originalTch.getGuaranteeDays());
			tch.setGuaranteeHours(originalTch.getGuaranteeHours());
			tch.setMinCallHours(originalTch.getMinCallHours());
			tch.setTimecardType(originalTch.getTimecardType());
			tch.setScaleRate(originalTch.getScaleRate());
			tch.setScaleOtRate(originalTch.getScaleOtRate());
			tch.setIsPayPremiumOt(originalTch.getIsPayPremiumOt());
			tch.setProjectEmployeeId(originalTch.getProjectEmployeeId());
			tch.setHourlyOTRate(originalTch.getHourlyOTRate());
			tch.setPayRate(originalTch.getPayRate());
			tch.setNegotiationRate(originalTch.getNegotiationRate());
			tch.setScaleRateUnit(originalTch.getScaleRateUnit());
			
			for (CrewTimecardDayDto crewTimecardDayDto : originalTch.getTimecardDayList()) {
				HtgTimecardDayDto htgTcd = new HtgTimecardDayDto();
				BeanUtilsBean.getInstance().getConvertUtils().register(false, false, 0);
				BeanUtils.copyProperties(htgTcd, crewTimecardDayDto);
				
				tch.getTimecardDayList().add(htgTcd);
			}
			
			tch.setHourlyPayRate(ZERO);
			
			tch.setIsSucces(1);
			
			List<HtgTimecardDayDto> timecardDayList = tch.getTimecardDayList();
					
			// Start of Weekly Calculation - "For" Loop
			for (int i = 0; i < 7; i++) {
				
				System.out.println("6");
				
				HtgTimecardDayDto tcd = timecardDayList.get(i);
				String gridDate = tcd.getGridDate();
				HtgCdRule cdRule = htgDetails.getCdRules().get(gridDate);

				if ((StringUtils.isNotBlank(tcd.getWorkStatus()) || tcd.getTimeIn().compareTo(ZERO) > 0 || tcd.getTimeOut().compareTo(ZERO) > 0 || tcd.getIsHoliday() == 1) 
						&& cdRule != null && StringUtils.isNotBlank(cdRule.getPayCode())) {
					
					if (!"NONE".equalsIgnoreCase(cdRule.getPayCode())) {
						HtgOtRule otRule = htgDetails.getOtRules().get(gridDate);

						// check for partial work week
						if (htgDetails.getIsAllowPartialWeek() == 1 && "CREW2".equalsIgnoreCase(tch.getTimecardType()) && "W".equals(tch.getRateUnit())) {
							// Temporarily alter Weekly Rate
							if (otRule.getShortWeekProrationPercent().compareTo(ZERO) > 0) {
								// Not entered as a percentage
								otRule.setShortWeekProrationPercent(otRule.getShortWeekProrationPercent().divide(new BigDecimal("100"), 4, RoundingMode.HALF_UP));
							}

							if (tcd.getPayRate().compareTo(ZERO) != 0) {
								tcd.setPayRate(tcd.getPayRate().add(tcd.getPayRate().multiply(otRule.getShortWeekProrationPercent())));
								tcd.setHourlyPayRate(tcd.getHourlyPayRate().add(tcd.getHourlyPayRate().multiply(otRule.getShortWeekProrationPercent())));
								tch.setHourlyPayRate(tch.getHourlyPayRate().add(tch.getHourlyPayRate().multiply(otRule.getShortWeekProrationPercent())));
							} else {
								tch.setNegotiationRate(tch.getNegotiationRate().add(tch.getNegotiationRate().multiply(otRule.getShortWeekProrationPercent())));
								tch.setHourlyPayRate(tch.getHourlyPayRate().add(tch.getHourlyPayRate().multiply(otRule.getShortWeekProrationPercent())));
							}
						}

						if (!"VENUE".equalsIgnoreCase(tch.getTimecardType()) && (!"7DSAG".equalsIgnoreCase(tch.getTimecardType()) || (otRule.getWeekOtAfter().compareTo(ZERO) != 0 && otRule.getWeekOtAfter().compareTo(new BigDecimal("99")) != 0 && otRule.getWeekOtAfter().compareTo(new BigDecimal("999")) != 0))) {
							// Reset hourly accumulators when week re-starts i.e.
							// Day 1
							if (tcd.getGridConsecutiveDay() == 1 && i > 0 && (timecardDayList.get(i - 1).getGridConsecutiveDay() != 1 || tcd.getGridConsecutiveDay() < timecardDayList.get(i - 1).getGridConsecutiveDay())) {
								htgDetails.setTotalOneXHours(ZERO);
								htgDetails.setTotalActualHours(ZERO);
							}
						}

						htgDetails.setWorkWeekHours(otRule.getWeekOtAfter());

						if (otRule.getWorkTotalDaysToCount().equalsIgnoreCase("ALL")) {
							htgDetails.setDaysInWeek(7);
						} else if (otRule.getWorkTotalDaysToCount().equalsIgnoreCase("ALLWD")) {
							// override "days in week" = minimum of either 1) week
							// hours / day hours or 2) actual worked days
							// days in week x guaranteed daily hours e.g. 4 x 8

							// Already counted the work days

							if (tch.getGuaranteeDays() > 0 && tch.getGuaranteeDays() < htgDetails.getNumberOfDaysWorked()) {
								htgDetails.setDaysInWeek(htgDetails.getNumberOfDaysWorked());
								htgDetails.setWorkWeekHours(tch.getGuaranteeHours().divide(new BigDecimal(tch.getGuaranteeDays())).multiply(new BigDecimal(htgDetails.getNumberOfDaysWorked())));

								tch.setNegotiationRate(tch.getNegotiationRate().multiply(new BigDecimal(htgDetails.getNumberOfDaysWorked())).divide(new BigDecimal(tch.getGuaranteeDays()), 2, RoundingMode.HALF_UP));

								tch.setGuaranteeDays(htgDetails.getNumberOfDaysWorked());
								tch.setGuaranteeHours(htgDetails.getWorkWeekHours());
							} else if (tch.getGuaranteeHours().compareTo(HtgConstants.HOURS_24) == 0) {
								tch.setGuaranteeDays(3);
							} else if (tch.getGuaranteeHours().compareTo(new BigDecimal("32")) == 0) {
								tch.setGuaranteeDays(4);
							} else {
								tch.setGuaranteeDays(5);
							}
						} else if (otRule.getWorkTotalDaysToCount().equalsIgnoreCase("DY1-6")) {
							tch.setGuaranteeDays(6);
						} else {
							if (tch.getGuaranteeHours().compareTo(HtgConstants.HOURS_24) == 0) {
								tch.setGuaranteeDays(3);
							} else {
								tch.setGuaranteeDays(5);
							}
						}

						if (i > 0 && tcd.getHourlyPayRate().compareTo(ZERO) != 0 
							&& (htgDetails.getIsNonUnion() == 1 || originalTch.getUnionId().startsWith("NON")) || originalTch.getUnionId().startsWith("Non") 
							&& !htgDetails.getOtRules().get(gridDate).getRuleName().equals(htgDetails.getOtRules().get(gridDate).getRuleName())) {
							// Always reset Rate for Non Unions when OT Rule has
							// changed - 7/19/13
							tch.setHourlyPayRate(ZERO);
						}

						if (tch.getHourlyPayRate().compareTo(ZERO) == 0) {
							// Set Hourly Pay Rate for Week based on Days 1 - 5 Grid
							
							HtgOtRule tempOtRule = otRule;
							
							if (htgDetails.getOtRuleByCd().get(tcd.getGridDate()) != null) {
								tempOtRule = htgDetails.getOtRuleByCd().get(tcd.getGridDate());
							}
							
							// Set Hourly Pay Rate for Week based on Days 1 - 5 Grid
							calculateHourlyPayRateForWeek(originalTch, tch, htgDetails, tcd, tempOtRule, cdRule, i);
						}
						
						//calculateHourlyPayRateForDay(tch, htgDetails, tcd, otRule, cdRule, i);

						htgService.applyHtgRules(tch, tcd, htgDetails, otRule, htgDetails.getMpRules().get(gridDate), htgDetails.getNpRules().get(gridDate), htgDetails.getCodRules().get(gridDate), i);

						if ((i < 6 && tcd.getGridConsecutiveDay() > tch.getTimecardDayList().get(i + 1).getGridConsecutiveDay()) || (!"WORK".equalsIgnoreCase(tcd.getWorkStatus()) && !"HOA".equalsIgnoreCase(tcd.getWorkStatus()))) {
							tch.setHourlyPayRate(ZERO);
						}
					} else {
						tcd.setTimecardGrossList(new ArrayList<TimecardGrossDto>());
						TimecardGrossDto tcg = new TimecardGrossDto();
						
						tcg.setPayTypeCode("IDLE");
						tcg.setMp1Units(0);
						tcg.setMp2Units(0);
						tcg.setHours(BigDecimal.ONE);
						tcg.setActualWorkHours(BigDecimal.ZERO);
						tcg.setMultiplier(100);
						tcg.setCalcPayRate(tcd.getHourlyPayRate());
						tcg.setGross(BigDecimal.ZERO);
						
						tcg.setHourlyPayRate(tcd.getHourlyPayRate());
						
						if ("PAID".equalsIgnoreCase(cdRule.getPensionCode())) {
							tcg.setPensionHours(tcg.getHours());
						} else if ("HALF".equalsIgnoreCase(cdRule.getPensionCode())) {
							tcg.setHours(tcg.getHours().divide(new BigDecimal("2.00"), 2, RoundingMode.HALF_UP));
							tcg.setPensionHours(tcg.getHours());
						} else if ("FLAT".equalsIgnoreCase(cdRule.getPensionCode())) {
							tcg.setPensionHours(cdRule.getPensionHours());
						}
 						tcd.getTimecardGrossList().add(tcg);
					}
				}

			} 
			
			// Copy calculated result from HtgTimecardHeader to original Time card 
			
			originalTch.setHourlyPayRate(tch.getHourlyPayRate());
			originalTch.setHourlyOTRate(tch.getHourlyOTRate());
			//originalTch.setPayRate(tch.getPayRate());
			if (tch.getMessageList() != null && !tch.getMessageList().isEmpty()) {
				originalTch.getMessageList().addAll(tch.getMessageList());
			}
			
			List<CrewTimecardDayDto> originalDayList = originalTch.getTimecardDayList();
			
			for (int i = 0; i < 7; i++) {
				HtgTimecardDayDto htgTcd = timecardDayList.get(i);
				CrewTimecardDayDto tcd = originalDayList.get(i);
				
				String gridDate = tcd.getGridDate();
				HtgCdRule cdRule = htgDetails.getCdRules().get(gridDate);

				if ((StringUtils.isNotBlank(tcd.getWorkStatus()) || tcd.getTimeIn().compareTo(ZERO) > 0 || tcd.getTimeOut().compareTo(ZERO) > 0 || tcd.getIsHoliday() == 0) 
						&& cdRule != null && StringUtils.isNotBlank(cdRule.getPayCode())) {
					tcd.setTimecardGrossList(htgTcd.getTimecardGrossList());	
				}
				
				if (tch.getNegotiationRate().compareTo(htgTcd.getPayRate()) != 0) {
					tcd.setPayRate(htgTcd.getPayRate());
				}
				
				tcd.setHourlyOtRate(htgTcd.getHourlyOtRate());
				tcd.setHourlyPayRate(htgTcd.getHourlyPayRate());
				tcd.setLastUsedMultiplier(htgTcd.getLastUsedMultiplier());
				tcd.setLastUsedRate(htgTcd.getLastUsedRate());
				tcd.setActaulHours(htgTcd.getActaulHours());
				tcd.setElapsedHours(htgTcd.getElapsedHours());
				tcd.setDeficitHours(htgTcd.getDeficitHours());
				tcd.setTotalGross(htgTcd.getTotalGross());
				tcd.setPaid1xHours(htgTcd.getPaid1xHours());
				tcd.setPaidAllHours(htgTcd.getPaidAllHours());
				tcd.setForceAlreadyProcessed(htgTcd.getForceAlreadyProcessed());
				tcd.setMpAmount(htgTcd.getMpAmount());
				tcd.setMeal1Units(htgTcd.getMeal1Units());
				tcd.setMeal2Units(htgTcd.getMeal2Units());
				tcd.setPensionHours(htgTcd.getPensionHours());
				tcd.setNpAmount(htgTcd.getNpAmount());
				tcd.setNp1xAmount(htgTcd.getNp1xAmount());
				tcd.setLongDayAmount(htgTcd.getLongDayAmount());
				tcd.setRvCalculatedGross(htgTcd.getRvCalculatedGross());
				tcd.setRvCalculatedHours(htgTcd.getRvCalculatedHours());
				
				if (tcd.getHourlyScaleRate().compareTo(ZERO) == 0) {
					tcd.setHourlyScaleRate(originalTch.getHourlyScaleRate());
				}
				
			}
		} catch (Exception e) {
			tch.setIsSucces(0);
			e.printStackTrace();
		}
		return tch;
	}

	private void calculateHourlyPayRateForWeek(CrewTimecardHeaderDto originalTch, HtgTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails, HtgTimecardDayDto tcd, HtgOtRule otRule, HtgCdRule cdRule, int i) {
		BigDecimal savedRegHours = ZERO;
		BigDecimal regHours = ZERO;
		SimpleDateFormat sdfShort = new SimpleDateFormat("MM/dd");

		if ("SCALE".equalsIgnoreCase(cdRule.getPayRateSource())) {
			if (tcd.getHourlyScaleRate().compareTo(ZERO) != 0) {
				tch.setHourlyPayRate(tcd.getHourlyScaleRate());
				tcd.setHourlyPayRate(tcd.getHourlyScaleRate());
			} else {
				tch.setHourlyPayRate(tch.getHourlyScaleRate());
				tcd.setHourlyPayRate(tch.getHourlyScaleRate());
			}
		} else {
			if (tch.getGuaranteeHours().compareTo(ZERO) == 0 || tch.getRateUnit().equals("H")) {
				// must be hourly paid with no guaranteed hours
				tch.setHourlyPayRate(originalTch.getNegotiationRate());
			} else {
				

				if (tch.getRateUnit().equals("H")) {
					tch.setHourlyPayRate(originalTch.getNegotiationRate());
				} else if (tch.getRateUnit().equals("D")) {
					// hourly
					regHours = calculateHours(otRule, tch.getRateUnit(), originalTch.getGuaranteeHours());
					savedRegHours = regHours;
					
					tch.setHourlyPayRate(originalTch.getNegotiationRate().divide(regHours, 6, RoundingMode.HALF_UP));
				} else {
					// Weekly
					if (originalTch.getGuaranteeHours().compareTo(HtgConstants.HOURS_24) >= 0) {
						if (originalTch.getGuaranteeHours().compareTo(otRule.getWeekOtAfter()) <= 0) {
							tch.setHourlyPayRate(originalTch.getNegotiationRate().divide(originalTch.getGuaranteeHours(), 6, RoundingMode.HALF_UP));
						} else {
							// e.g. Guar 54 hours with 1.5 OT after 40
							// 54 - 40 = 14 * 1.5 = 21 + 40 = 61
							BigDecimal temp = originalTch.getGuaranteeHours().subtract(otRule.getWeekOtAfter());
							temp = temp.multiply(new BigDecimal("1.5"));
							temp = temp.add(otRule.getWeekOtAfter());
							tch.setHourlyPayRate(originalTch.getNegotiationRate().divide(temp, 6, RoundingMode.HALF_UP));
						}
					} 
					tch.setGuaranteeHours(originalTch.getGuaranteeHours().divide(new BigDecimal(originalTch.getGuaranteeDays()), 2, RoundingMode.HALF_UP));
				}
			}
			//

			if (tch.getIsPayPremiumOt() == 1 && htgDetails.getPayPremiumOtType() == 0) {
				if (tch.getRateUnit().equals("D") && tch.getPayPremiumOTBasedOn().compareTo(ZERO) > 0) {
					tch.setHourlyOTRate(tch.getNegotiationRate().divide(tch.getPayPremiumOTBasedOn(), 6, RoundingMode.HALF_UP));
				} else {
					tch.setHourlyOTRate(tch.getHourlyPayRate());
				}
			} else {
				if (htgDetails.getIsScaleOtIndicator() == 0 || (tcd.getHourlyOtRate().compareTo(ZERO) == 0 && tch.getHourlyOTRate().compareTo(ZERO) == 0)) {
					tch.setHourlyOTRate(tch.getHourlyPayRate());
				}
			}
		}

		if (htgDetails.getIsScaleOtIndicator() == 1 && tch.getHourlyPayRate().compareTo(ZERO) > 0 && tch.getHourlyPayRate().subtract(tch.getHourlyPayRate()).abs().compareTo(new BigDecimal("0.10")) > 0) {
			// Only use the entered project employee hourly rate for
			// overtime
			htgDetails.setHourlyOtCap(tch.getHourlyPayRate());
			htgDetails.setHourlyOtRate(tch.getHourlyPayRate());
		}
		
		boolean firstScaleRateChange = true;
		
		// Now check for any days with overridden rates and/or hours
		for (int j = i; j < 7; j++) {
			System.out.println("7");
			HtgTimecardDayDto timecardDay = tch.getTimecardDayList().get(j);
			String dayGridDate = timecardDay.getGridDate();
			HtgCdRule dayCdRule = htgDetails.getCdRules().get(dayGridDate);
			// HtgOtRule dayOtRule = htgDetails.getOtRules().get(dayGridDate);

			BigDecimal scaleRate =tch.getHourlyScaleRate();
			
			if (timecardDay.getHourlyScaleRate().compareTo(ZERO) > 0) {
				scaleRate = timecardDay.getHourlyScaleRate();
			}
			
			if ("SCALE".equalsIgnoreCase(dayCdRule.getPayRateSource())) {
				if (timecardDay.getHourlyScaleRate().compareTo(ZERO) > 0) {
					timecardDay.setHourlyPayRate(timecardDay.getHourlyScaleRate());
				} else {
					timecardDay.setHourlyPayRate(tch.getHourlyScaleRate());
				}
			} else {
				boolean nonWorkDayWithSpecialWeeklyPayCode = false;

				if (!"WORK".equalsIgnoreCase(timecardDay.getWorkStatus())
						&& !"HOA".equalsIgnoreCase(timecardDay.getWorkStatus())
						&& StringUtils.isNotBlank(dayCdRule.getPayCode())
						&& ("WG/3".equalsIgnoreCase(dayCdRule.getPayCode())
								|| "WG/5".equalsIgnoreCase(dayCdRule.getPayCode())
								|| "WG/6".equalsIgnoreCase(dayCdRule.getPayCode())
								|| "WG/56".equalsIgnoreCase(dayCdRule.getPayCode())
								|| "WG/12".equalsIgnoreCase(dayCdRule.getPayCode()))) {

					nonWorkDayWithSpecialWeeklyPayCode = true;
					timecardDay.setGuaranteeHours(originalTch.getTimecardDayList().get(j).getGuaranteeHours());
					timecardDay.setHourlyPayRate(tch.getNegotiationRate().divide(tch.getGuaranteeHours(), 6, RoundingMode.HALF_UP));

					if ("WG/3".equalsIgnoreCase(dayCdRule.getPayCode())) {
						timecardDay.setPayRate(tch.getNegotiationRate().divide(new BigDecimal("3"), 6, RoundingMode.HALF_UP));
					} else if ("WG/5".equalsIgnoreCase(dayCdRule.getPayCode())) {
						timecardDay.setPayRate(tch.getNegotiationRate().divide(new BigDecimal("5"), 6, RoundingMode.HALF_UP));
					} else if ("WG/5".equalsIgnoreCase(dayCdRule.getPayCode())) {
						timecardDay.setPayRate(tch.getNegotiationRate().divide(new BigDecimal("5"), 6, RoundingMode.HALF_UP));
					} else if ("WG/56".equalsIgnoreCase(dayCdRule.getPayCode())) {
						// Fifth plus a Sixth
						timecardDay.setPayRate(tch.getNegotiationRate().divide(new BigDecimal("5"), 6, RoundingMode.HALF_UP));
						timecardDay.setPayRate(timecardDay.getPayRate().add(tch.getNegotiationRate().divide(new BigDecimal("5"), 6, RoundingMode.HALF_UP)));
					} else {
						timecardDay.setPayRate(tch.getNegotiationRate().divide(new BigDecimal("12"), 6, RoundingMode.HALF_UP));
					}

					if (tch.getRateUnit().equals("W") && timecardDay.getGuaranteeHours().compareTo(new BigDecimal("8")) >= 0) {
						timecardDay.setPayRate(timecardDay.getPayRate().multiply(tch.getGuaranteeHours()));
						timecardDay.setGuaranteeHours(timecardDay.getGuaranteeHours().multiply(new BigDecimal(tch.getGuaranteeDays())));
					}
				}
				
				
				if ((timecardDay.getPayRate().compareTo(ZERO) == 0 || tch.getNegotiationRate().compareTo(timecardDay.getPayRate()) == 0)
						&& (tch.getGuaranteeHours().compareTo(timecardDay.getGuaranteeHours()) == 0 || timecardDay.getGuaranteeHours().compareTo(ZERO) == 0)) {
					// Same rate and hours
					timecardDay.setHourlyPayRate(tch.getHourlyPayRate());
					
					if (originalTch.getIsPayPremiumOt() == 1 && htgDetails.getPayPremiumOtType() == 0) {
						if (tch.getPayPremiumOTBasedOn().compareTo(timecardDay.getOtPremiumBasedOn()) == 0 || timecardDay.getOtPremiumBasedOn().compareTo(ZERO) == 0) {
							timecardDay.setHourlyOtRate(tch.getHourlyOTRate());
						} else {
							timecardDay.setHourlyOtRate(tch.getNegotiationRate().divide(timecardDay.getOtPremiumBasedOn(), 6, RoundingMode.HALF_UP));
						}

						// if Day 6, 7, or a Holiday always use premium rate
						if (timecardDay.getIsHoliday() == 1 || timecardDay.getGridConsecutiveDay() == 6 || timecardDay.getGridConsecutiveDay() == 7) {
							timecardDay.setHourlyPayRate(timecardDay.getHourlyOtRate());
						}
					} else if (htgDetails.getIsScaleOtIndicator() == 0) {
						timecardDay.setHourlyOtRate(tch.getHourlyPayRate());
					}
					
				} else {
					if (!nonWorkDayWithSpecialWeeklyPayCode && htgDetails.getIsPayAtScaleRate() == 0 && htgDetails.getIsCommercialCard() == 0) {
						// TODO: check functionality of line #5410 -- 5563
					} else {
						//Different Rate and/or Hours
						if (timecardDay.getGuaranteeHours().compareTo(tch.getGuaranteeHours()) != 0 && timecardDay.getGuaranteeHours().compareTo(BigDecimal.ZERO) != 0) {
							regHours = calculateHours(otRule, tch.getRateUnit(), timecardDay.getGuaranteeHours());
						}
						if (timecardDay.getGuaranteeHours().compareTo(BigDecimal.ZERO) == 0) {
							timecardDay.setGuaranteeHours(tch.getGuaranteeHours());
						}
						if (htgDetails.getIsPayAtScaleRate() == 1 && firstScaleRateChange 
								&& (tch.getContractUnionScheduleOccupationId() == timecardDay.getContractUnionScheduleOccupationId() || tch.getContractUnionScheduleOccupationId() == -1)
								&& tch.getPayRate().compareTo(BigDecimal.ZERO) != 0 
								&& tch.getPayRate().compareTo(timecardDay.getPayRate()) != 0) {
							firstScaleRateChange = false;
							// TODO : tc.setG_Message("Scale Rate changed to " + tcdBD.getG_NegRate(j) + " during week", "G_NegRate", "Warning", j);
						}
						
						if (timecardDay.getPayRate().compareTo(BigDecimal.ZERO) == 0) {
							timecardDay.setPayRate(tch.getNegotiationRate());
						} 
						
						if (tch.getRateUnit().equalsIgnoreCase("H")) {
							timecardDay.setHourlyPayRate(timecardDay.getPayRate());
						} else if (tch.getRateUnit().equalsIgnoreCase("D")) {
							timecardDay.setHourlyPayRate(timecardDay.getPayRate().divide(regHours, 6, RoundingMode.HALF_UP));
						} else {
							// Weekly
							timecardDay.setHourlyPayRate(tch.getHourlyPayRate());
							timecardDay.setGuaranteeHours(tcd.getGuaranteeHours().divide(new BigDecimal(tch.getGuaranteeDays()), 2, RoundingMode.HALF_UP));
						}
						
						if (originalTch.getIsPayPremiumOt() == 1 && htgDetails.getPayPremiumOtType() == 0) {
							if (tch.getPayPremiumOTBasedOn().compareTo(BigDecimal.ZERO) != 0) {
								timecardDay.setOtPremiumBasedOn(tch.getPayPremiumOTBasedOn());
								timecardDay.setHourlyOtRate(tch.getPayRate().divide(tch.getPayPremiumOTBasedOn(), 6, RoundingMode.HALF_UP));
							}
							
						} else {
							if (originalTch.getIsScaleOT() == 1 && timecardDay.getHourlyOtRate().compareTo(BigDecimal.ZERO) > 0) {
								if (tch.getHourlyOTRate().compareTo(BigDecimal.ZERO) == 0) {
									timecardDay.setHourlyOtRate(timecardDay.getHourlyOtRate());
								}
							} else {
								timecardDay.setHourlyOtRate(tch.getHourlyOTRate());
							}
						}
						
						regHours = savedRegHours;
					}
				}

				if ("SAG7D".equalsIgnoreCase(otRule.getWeekTotalCalcMethod()) && tch.getRateUnit().equals("W") && (timecardDay.getIsHoliday() == 1 || timecardDay.getGridConsecutiveDay() == 6 || timecardDay.getGridConsecutiveDay() == 7)) {
				} else {
					// TODO: check functioanality of hourly premium day rate
				}
			}
			
			if (timecardDay.getGuaranteeHours().compareTo(ZERO) == 0) {
				// Set Guar hours from header
				
				if (tch.getRateUnit().equals("H") || tch.getRateUnit().equals("D")) {
					// Daily and hourly
					tcd.setGuaranteeHours(tch.getGuaranteeHours());
				} else {
					
					tcd.setGuaranteeHours(originalTch.getGuaranteeHours().divide(new BigDecimal(tch.getGuaranteeDays()), 2, RoundingMode.HALF_UP));
				}
			}

			if ((timecardDay.getHourlyPayRate().compareTo(scaleRate) < 0) 
					  && (originalTch.getIsAllowPayBelowScale() == 0)
					  && (((timecardDay.getWorkStatus().equalsIgnoreCase("WORK")) 
						  || (timecardDay.getWorkStatus().equalsIgnoreCase("HOA")))		//Work or HOA
						  || (((originalTch.getClientType().equalsIgnoreCase("COMMERCIAL")) || (originalTch.getClientType().equalsIgnoreCase("FEATURE")))	//Commercial/Feature and Travel or Idle/Paid Idle, Holiday/Paid Holiday
							&& ((timecardDay.getWorkStatus().equalsIgnoreCase("TRVD"))
		  				      || ((timecardDay.getWorkStatus().equalsIgnoreCase("IDLE")) && (!cdRule.getPayCode().equalsIgnoreCase("NONE"))) 														
							  || ((timecardDay.getWorkStatus().startsWith("HOL")) && (!cdRule.getPayCode().equalsIgnoreCase("NONE"))))))) {
				
				if (timecardDay.getIsRateLessThanScale() == 0) {
					originalTch.setIsCalcError(1);
					timecardDay.setIsRateLessThanScale(1);
					originalTch.getMessageList().add(new MessageDto(0, "Hourly Negotiated Rate (" + timecardDay.getHourlyPayRate().toString() + ") cannot be less than Scale Rate (" + scaleRate + ") on " + timecardDay.getGridDate()));
				}
				//return;
			}
		}
		
		//validateScaleRate(htgDetails, tch, originalTch);
	}
	
	private void calculateHourlyPayRateForDay(CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails, CrewTimecardDayDto timecardDay, HtgOtRule otRule, HtgCdRule cdRule, int i) {
		// Set Hourly Rate for Week based on Days 1 - 5 Grid
		// If the Rate and/or Hours are overridden on a day recalculate for that
		// day
		BigDecimal savedRegHours = ZERO;
		BigDecimal regHours = ZERO;
		SimpleDateFormat sdfShort = new SimpleDateFormat("MM/dd");

		if ("SCALE".equalsIgnoreCase(cdRule.getPayRateSource())) {
			if (timecardDay.getHourlyScaleRate().compareTo(ZERO) != 0) {
				timecardDay.setHourlyPayRate(timecardDay.getHourlyScaleRate());
			} else {
				timecardDay.setHourlyPayRate(tch.getHourlyScaleRate());
			}
		} else {
			if (tch.getGuaranteeHours().compareTo(ZERO) == 0 || tch.getRateUnit().equals("H")) {
				// must be hourly paid with no guaranteed hours
				if (timecardDay.getPayRate().compareTo(ZERO) != 0) {
					// Day level rate
					timecardDay.setHourlyPayRate(timecardDay.getPayRate());
				} else {
					// Header level rate
					timecardDay.setHourlyPayRate(tch.getNegotiationRate());
				}
			} else {
				
				if (tch.getRateUnit().equals("D")) {
					
					// Calculated hourly rate for weekly and daily
					BigDecimal guarHours = tch.getGuaranteeHours();
					
					if (timecardDay.getGuaranteeHours().compareTo(ZERO) > 0) {
						// Day guarantee hours
						guarHours = timecardDay.getGuaranteeHours();
					}
					regHours = calculateHours(otRule, tch.getRateUnit(), guarHours);
					savedRegHours = regHours;

					if (timecardDay.getPayRate().compareTo(ZERO) != 0) {
						// Day level rate
						timecardDay.setHourlyPayRate(timecardDay.getPayRate().divide(regHours, 6, RoundingMode.HALF_UP));
					} else {
						// Header rate
						timecardDay.setHourlyPayRate(tch.getNegotiationRate().divide(regHours, 6, RoundingMode.HALF_UP));
					}
				} else {
					// Weekly
					
					timecardDay.setHourlyPayRate(tch.getHourlyPayRate());
					timecardDay.setGuaranteeHours(tch.getGuaranteeHours().divide(new BigDecimal(tch.getGuaranteeDays()), 2, RoundingMode.HALF_UP));
				}
			}
			//

			if (tch.getIsPayPremiumOt() == 1 && htgDetails.getPayPremiumOtType() == 0) {
				if (tch.getRateUnit().equals("D") && tch.getPayPremiumOTBasedOn().compareTo(ZERO) > 0) {
					tch.setHourlyOTRate(tch.getNegotiationRate().divide(tch.getPayPremiumOTBasedOn(), 6, RoundingMode.HALF_UP));
				} else {
					tch.setHourlyOTRate(tch.getHourlyPayRate());
				}
			} else {
				if (htgDetails.getIsScaleOtIndicator() == 0 || (timecardDay.getHourlyOtRate().compareTo(ZERO) == 0 && tch.getHourlyOTRate().compareTo(ZERO) == 0)) {
					tch.setHourlyOTRate(tch.getHourlyPayRate());
				}
			}
		}

		if (htgDetails.getIsScaleOtIndicator() == 1 && originalTch.getHourlyPayRate().compareTo(ZERO) > 0 && originalTch.getHourlyPayRate().subtract(tch.getHourlyPayRate()).abs().compareTo(new BigDecimal("0.10")) > 0) {
			// Only use the entered project employee hourly rate for
			// overtime
			htgDetails.setHourlyOtCap(originalTch.getHourlyPayRate());
			htgDetails.setHourlyOtRate(originalTch.getHourlyPayRate());
		}
		
		if (!"WORK".equalsIgnoreCase(timecardDay.getWorkStatus()) && !"HOA".equalsIgnoreCase(timecardDay.getWorkStatus()) && StringUtils.isNotBlank(cdRule.getPayCode()) 
				&& ("WG/3".equalsIgnoreCase(cdRule.getPayCode()) 
						|| "WG/5".equalsIgnoreCase(cdRule.getPayCode()) 
						|| "WG/6".equalsIgnoreCase(cdRule.getPayCode()) 
						|| "WG/56".equalsIgnoreCase(cdRule.getPayCode()) 
						|| "WG/12".equalsIgnoreCase(cdRule.getPayCode()))) {

			timecardDay.setGuaranteeHours(tch.getGuaranteeHours());
			timecardDay.setHourlyPayRate(tch.getNegotiationRate().divide(tch.getGuaranteeHours(), 6, RoundingMode.HALF_UP));

			if ("WG/3".equalsIgnoreCase(cdRule.getPayCode())) {
				timecardDay.setPayRate(tch.getNegotiationRate().divide(new BigDecimal("3"), 6, RoundingMode.HALF_UP));
			} else if ("WG/5".equalsIgnoreCase(cdRule.getPayCode())) {
				timecardDay.setPayRate(tch.getNegotiationRate().divide(new BigDecimal("5"), 6, RoundingMode.HALF_UP));
			} else if ("WG/5".equalsIgnoreCase(cdRule.getPayCode())) {
				timecardDay.setPayRate(tch.getNegotiationRate().divide(new BigDecimal("5"), 6, RoundingMode.HALF_UP));
			} else if ("WG/56".equalsIgnoreCase(cdRule.getPayCode())) {
				// Fifth plus a Sixth
				timecardDay.setPayRate(tch.getNegotiationRate().divide(new BigDecimal("5"), 6, RoundingMode.HALF_UP));
				timecardDay.setPayRate(timecardDay.getPayRate().add(tch.getNegotiationRate().divide(new BigDecimal("5"), 6, RoundingMode.HALF_UP)));
			} else {
				timecardDay.setPayRate(tch.getNegotiationRate().divide(new BigDecimal("12"), 6, RoundingMode.HALF_UP));
			}
		}
	}

	// Calculates hours worked for the week / day after applying OT rule
	private BigDecimal calculateHours(HtgOtRule otRule, String rateUnit, BigDecimal hours) {
		BigDecimal regHours = ZERO;
		List<OtRuleMultiplierDetailDto> otMultiplierList = otRule.getOtRuleMultiplierDetailList();
		
		if (otRule.getOtRuleMultiplierDetailListFor1to5() != null && !otRule.getOtRuleMultiplierDetailListFor1to5().isEmpty()) {
			otMultiplierList = otRule.getOtRuleMultiplierDetailListFor1to5();
		}

		if (rateUnit.equalsIgnoreCase("W")) {
			if (otRule.getWeekOtAfter().compareTo(hours) >= 0) {
				// All hours are flat
				regHours = hours;
			} else {
				// Calc hours, e.g. 54 hours with 1.5X after 40 = 40 + (14 *
				// 1.5) = 61
				regHours = hours.subtract(otRule.getWeekOtAfter());
				regHours = regHours.multiply(new BigDecimal("1.50"));
				regHours = regHours.add(otRule.getWeekOtAfter());
			}
		} else {
			BigDecimal newHours = ZERO;
			int j = 0;
			OtRuleMultiplierDetailDto otMultiplier = otMultiplierList.get(j);
			BigDecimal usedHours = ZERO;

			while (hours.compareTo(ZERO) > 0) {
				BigDecimal mult = otMultiplier.getRuleMultiplier().divide(new BigDecimal("100"), 4, RoundingMode.HALF_UP);
				if (hours.compareTo(otMultiplier.getRuleHours()) <= 0) {
					newHours = usedHours.add((hours.subtract(usedHours)).multiply(mult));
					usedHours = usedHours.add(otMultiplier.getRuleHours().subtract(usedHours));
					break;
				} else {
					newHours = newHours.add((otMultiplier.getRuleHours().subtract(usedHours)).multiply(mult));
					usedHours = usedHours.add(otMultiplier.getRuleHours().subtract(usedHours));
					otMultiplier = otMultiplierList.get(++j);
				}
			}
			regHours = newHours;

		}
		return regHours;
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
		params.put("dayNumber", tcd.getGridConsecutiveDay() + ApplicationConstants.EMPTY_STRING);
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

		// params.put("unionJurisdictionId",
		// crewTimecardDto.getHireLocationId());
		// params.put("contractType", crewTimecardDto.getContractType());
		params.put("projectCategoryId", htgDetails.getProjectCategoryId());
		params.put("projectSpecialRuleId", htgDetails.getProjectSpecialRuleId());
		params.put("workZone", tcd.getWorkZone());

		params.put("numberOfDaysWorked", htgDetails.getNumberOfDaysWorked());

		if (tcd.getIsProduction() == 1) {
			params.put("prod", "ON");
		} else {
			params.put("prod", "OFF");
		}

		params.put("budgetId", htgDetails.getBudgetId());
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
			if (otRule.getOtRuleLongDayId() != null && otRule.getOtRuleLongDayId() > 0) {
				// Long date rule.
				
				if (!dayOfWeek.equalsIgnoreCase("H") && Integer.parseInt(dayOfWeek) < 5) {
					dayOfWeek = "5";
				}
				otRule.setLongDayRuleDeatils(htgCalculationDao.getLongDayRuleDetails(otRule.getOtRuleLongDayId(), tcd.getGridDate(), dayOfWeek));
			}
			
			otRule.setOtRuleMultiplierDetailList(htgCalculationDao.getOtRuleMultiplier(otRule.getOtRuleDetailId()));
			
			
			if (htgDetails.getIsScaleOtIndicator() == 1 && !otRule.getOtRuleMultiplierDetailList().isEmpty() && otRule.getOtRuleMultiplierDetailList().size() > 1) {
				tch.getMessageList().add(new MessageDto(1, "Invalid OT Rule, only 1X can be specified when Scale OT Rate used on " + tcd.getGridDate()));
				tch.setIsSucces(0);
			}
			
			if (!otRule.getDayCode().equals("5")) {
				otRule.setOtRuleMultiplierDetailListFor1to5(htgCalculationDao.getOtRuleMultiplierForDay1to5(otRule.getOtRuleHeaderId()));
			}
			
			tcd.setOtRuleId(otRule.getOtRuleId());
			tcd.setOtRuleName(otRule.getRuleName());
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

		params.put("dayNumber", tcd.getGridConsecutiveDay() + ApplicationConstants.EMPTY_STRING);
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

		// params.put("unionJurisdictionId",
		// crewTimecardDto.getHireLocationId());
		// params.put("contractType", crewTimecardDto.getContractType());
		params.put("projectCategoryId", htgDetails.getProjectCategoryId());
		params.put("projectSpecialRuleId", htgDetails.getProjectSpecialRuleId());
		params.put("workZone", tcd.getWorkZone());

		params.put("workStatusDesc", tcd.getWorkStatusDescription());
		params.put("workStatus", tcd.getWorkStatus());

		if (tcd.getIsProduction() == 1) {
			params.put("prod", "ON");
		} else {
			params.put("prod", "OFF");
		}
		params.put("budgetId", htgDetails.getBudgetId());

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
				// Current day is Holiday
				dayOfWeek = "H";
			} else {
				// This Day is Prior to a Holiday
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

		params.put("dayNumber", tcd.getGridConsecutiveDay() + ApplicationConstants.EMPTY_STRING);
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

		// params.put("unionJurisdictionId",
		// crewTimecardDto.getHireLocationId());
		// params.put("contractType", crewTimecardDto.getContractType());
		params.put("projectCategoryId", htgDetails.getProjectCategoryId());
		params.put("projectSpecialRuleId", htgDetails.getProjectSpecialRuleId());
		params.put("workZone", tcd.getWorkZone());

		params.put("workStatusDesc", workStatusDesc);
		params.put("workStatus", workStatus);

		if (tcd.getIsProduction() == 1) {
			params.put("prod", "ON");
		} else {
			params.put("prod", "OFF");
		}

		params.put("budgetId", htgDetails.getBudgetId());
		params.put("effectiveDate", tcd.getGridDate());

		return htgCalculationDao.getCodRule(params);
	}

	private HtgRvRule loadRvRuleDetails(CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails, CrewTimecardDayDto tcd, BigDecimal elapsedHours) {
		HtgRvRule rvRule = null;

		if (((StringUtils.isBlank(tcd.getWorkStatus()) || "WORK".equalsIgnoreCase(tcd.getWorkStatus()) || "HOA".equalsIgnoreCase(tcd.getWorkStatus())) && (tcd.getTimeIn().compareTo(ZERO) > 0 || tcd.getTimeOut().compareTo(ZERO) > 0))) {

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
				if (cal.get(Calendar.DAY_OF_WEEK) == 1 || cal.get(Calendar.DAY_OF_WEEK) == 7) {
					dayOfWeek = "" + cal.get(Calendar.DAY_OF_WEEK);
				}
			}

			Map<String, Object> params = new HashMap<String, Object>();

			params.put("dayType", dayType);
			params.put("dayNumber", tcd.getGridConsecutiveDay() + ApplicationConstants.EMPTY_SPACE);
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

			// params.put("unionJurisdictionId",
			// crewTimecardDto.getHireLocationId());
			// params.put("contractType", crewTimecardDto.getContractType());
			params.put("projectCategoryId", htgDetails.getProjectCategoryId());
			params.put("projectSpecialRuleId", htgDetails.getProjectSpecialRuleId());
			params.put("workZone", tcd.getWorkZone());

			if (tcd.getIsProduction() == 1) {
				params.put("prod", "ON");
			} else {
				params.put("prod", "OFF");
			}

			params.put("budgetId", htgDetails.getBudgetId());

			params.put("elapsedHours", elapsedHours);
			params.put("effectiveDate", tcd.getGridDate());

			rvRule = htgCalculationDao.getRvRule(params);
			if (rvRule == null) {
				rvRule = getRvDefaults();
			}
		} else {
			rvRule = getRvDefaults();
		}

		tcd.setRvRuleId(rvRule.getRvRuleId());
		tcd.setRvRuleName(rvRule.getRuleName());

		return rvRule;
	}

	private HtgRvRule getRvDefaults() {

		HtgRvRule rvRule = new HtgRvRule();
		rvRule.setRuleName("None");
		rvRule.setInterval(0);
		rvRule.setRvMultipleCap(ZERO);
		rvRule.setRvTotalCap(ZERO);
		rvRule.setIsAllowOverrides(0);
		rvRule.setIsPortalToPortal(0);
		rvRule.setIsMultiBand(0);
		rvRule.setAmAdjustmentHours(ZERO);
		rvRule.setPmAdjustmentHours(ZERO);
		rvRule.setIsIncludeTravelAm(0);
		rvRule.setIsIncludeTravelPm(0);
		rvRule.setIsIncludeMakeupAm(0);
		rvRule.setIsIncludeMakeupPm(0);
		rvRule.setIsCalcOnElapsed(0);

		rvRule.setDailyBand1(new BigDecimal("99"));
		rvRule.setPaymentDaily1("None");
		rvRule.setDurationDaily1(ApplicationConstants.EMPTY_STRING);

		rvRule.setDailyBand2(ZERO);
		rvRule.setPaymentDaily2("None");
		rvRule.setDurationDaily2(ApplicationConstants.EMPTY_STRING);

		rvRule.setDailyBand3(ZERO);
		rvRule.setPaymentDaily3("None");
		rvRule.setDurationDaily3(ApplicationConstants.EMPTY_STRING);

		/*
		 * weekly5DayPaymentBand1 = "None"; weekly5DayWeekendLenBand1 = new
		 * BigDecimal("99"); weekly5DayDurationBand1 = new BigDecimal("0");
		 * weekly5DayPaymentBand2 = "None"; weekly5DayWeekendLenBand2 = new
		 * BigDecimal("-1"); weekly5DayDurationBand2 = new BigDecimal("0");
		 * weekly6DayPayment = "None"; weekly6DayWeekendLen = new
		 * BigDecimal("-1"); weekly6DayDuration = new BigDecimal("0");
		 * weekly7DayPayment = "None"; weekly7DayWeekendLen = new
		 * BigDecimal("-1"); weekly7DayDuration = new BigDecimal("0");
		 * weeklyDay1StartTime = new BigDecimal("-1");
		 */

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
		params.put("projectCategoryId", htgDetails.getProjectCategoryId());
		params.put("projectSpecialRuleId", htgDetails.getProjectSpecialRuleId());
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

		params.put("budgetId", htgDetails.getBudgetId());
		params.put("effectiveDate", tcd.getGridDate());

		HtgNpRule npRule = htgCalculationDao.getNpRule(params);

		if (npRule != null) {
			tcd.setNpRuleId(npRule.getNightPremiumId());
			tcd.setNpRuleName(npRule.getDescription());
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
		params.put("projectCategoryId", htgDetails.getProjectCategoryId());
		params.put("projectSpecialRuleId", htgDetails.getProjectSpecialRuleId());
		params.put("budgetId", htgDetails.getBudgetId());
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
		} else {
			mpRule = new HtgMpRule();
			mpRule.setRuleName("None");
		}

		tcd.setMpRuleId(mpRule.getMpRuleId());
		tcd.setMpRuleName(mpRule.getRuleName());
		return mpRule;
	}

	// Gets minimum call set up for the day
	private void getMinCallHours(CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails, CrewTimecardDayDto tcd) {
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

		// params.put("unionJurisdictionId",
		// crewTimecardDto.getHireLocationId());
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

		HtgMinCallDto minCallDetails = htgCalculationDao.getMinimumCallSetup(params);

		if (minCallDetails == null) {
			tcd.setMinimumCallHours(tch.getMinCallHours());
		} else {
			tcd.setMinimumCallHours(minCallDetails.getMinimumCallHours());
		}

	}

	/*
	 * private void getConsecutiveDayRuleDetails(CrewTimecardHeaderDto
	 * crewTimecardDto, CrewTimeCardHtgDetails htgDetails, int
	 * firstDataEntryDay, int consecutiveDayNumber, int gridDayNumber, int i)
	 * throws ParseException { CrewTimecardDayDto tcd =
	 * crewTimecardDto.getTimecardDayList().get(i); String workStatus =
	 * tcd.getWorkStatus();
	 * 
	 * if (StringUtils.isNotBlank(workStatus)) { workStatus =
	 * workStatus.toUpperCase(); }
	 * 
	 * if ((StringUtils.isBlank(workStatus) ||
	 * "HOL".equalsIgnoreCase(workStatus) ||
	 * "HOLNOPAY".equalsIgnoreCase(workStatus) ||
	 * "HOLPAY".equalsIgnoreCase(workStatus)) && tcd.getTimeIn().compareTo(ZERO)
	 * == 0 && tcd.getTimeOut().compareTo(ZERO) == 0) { if (tcd.getIsHoliday()
	 * == 1 && StringUtils.isBlank(workStatus)) { workStatus = "HOL"; } else {
	 * workStatus = "DOWN"; } }
	 * 
	 * String dayNumber = getDayNumber(crewTimecardDto, htgDetails, i,
	 * consecutiveDayNumber, gridDayNumber, firstDataEntryDay == i ? 1: 0);
	 * String dayOfWeek = "";
	 * 
	 * if (tcd.getIsHoliday() == 1) { dayOfWeek = "H"; } else { Calendar cal =
	 * Calendar.getInstance(); try {
	 * cal.setTime(DateUtil.parseDate(tcd.getGridDate())); } catch
	 * (ParseException e) { e.printStackTrace(); } int intDOW =
	 * cal.get(Calendar.DAY_OF_WEEK); if (intDOW == 1 || intDOW == 7) {
	 * dayOfWeek = "" + intDOW; } }
	 * 
	 * if ("DOWN".equalsIgnoreCase(workStatus) && htgDetails.getIsFirstWeek() ==
	 * 1 && firstDataEntryDay == -1) { //Ignore "Down" days in first week until
	 * something entered // htgDetails.setIdleDays(htgDetails.getIdleDays() +
	 * 1); //
	 * htgDetails.setConsecutiveIdleDays(htgDetails.getConsecutiveIdleDays() +
	 * 1); return; } else { //Read CD Rule
	 * 
	 * HtgCdRule cdRule = getCdRule(crewTimecardDto, htgDetails, tcd,
	 * workStatus, i, consecutiveDayNumber, gridDayNumber, dayNumber,
	 * dayOfWeek);
	 * 
	 * // TODO: Analyse logic #570
	 * 
	 * if (htgDetails.getFirstDayToCount() == i) { if
	 * (htgDetails.getIsConsecutiveDayFromPreviousWeek() == 0 &&
	 * cdRule.getIsCountsToConsec() == 0 && (consecutiveDayNumber == 1 ||
	 * (consecutiveDayNumber > 1 && (i== 0 && firstDataEntryDay == -1)))) {
	 * consecutiveDayNumber--; } } else {
	 * 
	 * if (cdRule.getIsCountsToConsec() == 1) { consecutiveDayNumber++; } }
	 * 
	 * 
	 * if (cdRule.getIsCountsToConsec() == 1) { consecutiveDayNumber++; }
	 * 
	 * if (cdRule.getIsCountsToWorkWeek() == 1) { gridDayNumber++; }
	 * 
	 * if (cdRule.getIsCountsToConsecIdle() == 1) {
	 * htgDetails.setConsecutiveIdleDays(htgDetails.getConsecutiveIdleDays() +
	 * 1); }
	 * 
	 * // If Down/Idle and contract has set up to break work week for any Idle
	 * days or CD rule has set up to break week for 2 idle days if
	 * (("DOWN".equalsIgnoreCase(workStatus) ||
	 * "Idle".equalsIgnoreCase(workStatus)) &&
	 * (htgDetails.getIsOneIdleDayBreakWeek() == 1 ||
	 * (htgDetails.getIsPreviousDayIdle() == 1 &&
	 * cdRule.getIsAnyIdleDayBreakWeek() == 1))) { consecutiveDayNumber = 1;
	 * gridDayNumber = 1; }
	 * 
	 * tcd.setGridConsecutiveDay(consecutiveDayNumber);
	 * tcd.setGridDayNumber(gridDayNumber); }
	 * 
	 * }
	 */

	public HtgCdRule getCdRule(CrewTimecardHeaderDto crewTimecardDto, CrewTimeCardHtgDetails htgDetails, CrewTimecardDayDto tcd, int i, int consecutiveDayNumber, int gridDayNumber, int firstDataEntryDay) throws ParseException {

		String workStatus = tcd.getWorkStatus();

		if (StringUtils.isNotBlank(workStatus)) {
			workStatus = workStatus.toUpperCase();
		}

		if ((StringUtils.isBlank(workStatus) || "HOL".equalsIgnoreCase(workStatus) || "HOLNOPAY".equalsIgnoreCase(workStatus) || "HOLPAY".equalsIgnoreCase(workStatus)) && tcd.getTimeIn().compareTo(ZERO) == 0 && tcd.getTimeOut().compareTo(ZERO) == 0) {
			if (tcd.getIsHoliday() == 1 && StringUtils.isBlank(workStatus)) {
				workStatus = "HOL";
			} else {
				workStatus = "DOWN";
			}
		}

		String dayNumber = getDayNumber(crewTimecardDto, htgDetails, i, consecutiveDayNumber, gridDayNumber, firstDataEntryDay == i ? 1 : 0);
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

			if (cal.get(Calendar.DAY_OF_WEEK) == 1 || cal.get(Calendar.DAY_OF_WEEK) == 7) {
				dayOfWeek = "" + cal.get(Calendar.DAY_OF_WEEK);
			}
		}

		Map<String, Object> params = new HashMap<String, Object>();
		params.put("unWorkedDayType", workStatus);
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

		// params.put("unionJurisdictionId",
		// crewTimecardDto.getHireLocationId());
		// params.put("contractType", crewTimecardDto.getContractType());
		params.put("projectCategoryId", htgDetails.getProjectCategoryId());
		params.put("projectSpecialRuleId", htgDetails.getProjectSpecialRuleId());
		params.put("workZone", tcd.getWorkZone());

		if (tcd.getIsProduction() == 1) {
			params.put("prod", "ON");
		} else {
			params.put("prod", "OFF");
		}

		params.put("budgetId", htgDetails.getBudgetId());
		params.put("effectiveDate", tcd.getGridDate());

		HtgCdRule cdRule = htgCalculationDao.getCdRule(params);

		if (cdRule != null) {
			// TODO: Reset First Data Entry Day subscript for unpaid Holiday
		} else {
			cdRule = new HtgCdRule();
			cdRule.setIsAnyIdleDayBreakWeek(0);
			cdRule.setIsDay1To5(0);
			cdRule.setRoundingMinutes(ZERO);
			cdRule.setMustWorkAfter(0);
			cdRule.setMustWorkBefore(0);
			cdRule.setPayHours(ZERO);
			cdRule.setOtPremium(ZERO);
			cdRule.setConsecutiveDayPayBandId(null);

			if ("WORK".equalsIgnoreCase(workStatus)) {

				cdRule.setPensionCode("PAID");
				cdRule.setRuleName("Work Default - GUAR / Neg / Pension - PAID");
				cdRule.setPayCode("GUAR");
				cdRule.setIsCountsToConsecIdle(0);
				cdRule.setIsCountsToConsec(1);
				cdRule.setIsCountsToWorkWeek(1);
				cdRule.setPayRateSource("NEG");

				cdRule.setRoundingMinutes(ZERO);
				cdRule.setIsIncludeInWeeklyOt(1);
				cdRule.setIsIncludeDayInWeeklyGuar(1);
			} else {
				// Assume Basic "Down" Day

				cdRule = new HtgCdRule();
				cdRule.setPensionCode("None");
				cdRule.setRuleName("None");
				cdRule.setIsCountsToConsecIdle(1);
				cdRule.setIsCountsToConsec(0);
				cdRule.setIsIncludeInWeeklyOt(0);
				cdRule.setIsIncludeDayInWeeklyGuar(0);
				cdRule.setPayRateSource("");
				cdRule.setPayCode("");
				cdRule.setIsAnyIdleDayBreakWeek(1);

				if (i > 0 & tcd.getGridDayNumber() > 0) {
					cdRule.setIsCountsToWorkWeek(1);
				} else {
					cdRule.setIsCountsToWorkWeek(0);
				}

				if (!"DOWN".equalsIgnoreCase(workStatus)) {
					// Display Error if not Down Day

					// TODO: 2694
				} else {
					cdRule.setRuleName("Down Default - None");
				}
			}
		}

		if (cdRule.getCdRuleId() > 0) {
			tcd.setCdRuleId(cdRule.getCdRuleId());
		}
		tcd.setCdRuleName(cdRule.getRuleName());
		return cdRule;
	}

	public String getDayNumber(CrewTimecardHeaderDto crewTimecardDto, CrewTimeCardHtgDetails htgDetails, int i, int consecutiveDayNumber, int gridDayNumber, int incr) {

		String dayNumber = "";

		if ((consecutiveDayNumber + incr > 7) || (gridDayNumber + incr > 7)) {
			dayNumber = "5";
		} else {
			if (consecutiveDayNumber + incr <= 5) {
				dayNumber = "5";
			} else {
				dayNumber = "" + (consecutiveDayNumber + incr);
			}
		}
		return dayNumber;
	}

	public String getDayNumberForMinCall(CrewTimecardHeaderDto crewTimecardDto, CrewTimeCardHtgDetails htgDetails, int gridDayNumber) {

		String dayNumber = "";

		if (gridDayNumber > 7) {
			dayNumber = "5";
		} else {
			if (gridDayNumber <= 5) {
				dayNumber = "5";
			} else {
				dayNumber = "" + (gridDayNumber);
			}
		}
		return dayNumber;
	}

	private void determineStartOfWeek(CrewTimecardHeaderDto crewTimecardDto, CrewTimeCardHtgDetails htgDetails, int dayInd) {
		// Get previous time cards gross amount
		CrewTimecardDayDto tcd = crewTimecardDto.getTimecardDayList().get(dayInd);
		Map<String, Object> params = new HashMap<String, Object>();
		
		if (crewTimecardDto.getTimecardHeaderId() != null) {
			params.put("timecardHeaderId", crewTimecardDto.getTimecardHeaderId());	
		} else {
			params.put("timecardHeaderId", 0);	
		}
		
		params.put("projectEmployeeId", crewTimecardDto.getProjectEmployeeId());
		params.put("startOfWeek", tcd.getGridDate());

		BigDecimal previousTimecardGross = htgCalculationDao.getPreviousTimecardGross(params);
		htgDetails.setPreviousGross(previousTimecardGross);

		if (htgDetails.getPreviousGross().compareTo(ZERO) > 0) {
			htgDetails.setIsFirstWeek(0);
			htgDetails.setIsPreviousDayIdle(0);
		} else {
			htgDetails.setIsFirstWeek(1);
			htgDetails.setIsPreviousDayIdle(1);
		}

		params.put("startOfWeek2", "2014-01-01");
		params.put("effectiveDate", tcd.getGridDate());

		List<HtgPreviousTcDayDetails> previousTimecardDetails = htgCalculationDao.getPreviousTimecardDetails(params);

		// htgCalculationSqlMap -> getPreviousTimecardDayDetails
		// TODO : Check max prior days
		// No previous days time cards or previous day is idle and contract
		// schedule set up has one idle day to break to week
		if (previousTimecardDetails == null || previousTimecardDetails.isEmpty() || (htgDetails.getIsOneIdleDayBreakWeek() == 1 && previousTimecardDetails.get(0).getDayGap() < -1)) {
			htgDetails.setPrevDistantDays(0);
			htgDetails.setIsPreviousDayIdle(1);

			// Clear day number and consecutive day counter
			for (int i = 0; i < 7; i++) {
				CrewTimecardDayDto t = crewTimecardDto.getTimecardDayList().get(i);
				t.setGridDayNumber(0);
				t.setGridConsecutiveDay(0);
			}

			if (tcd.getWorkStatus().equalsIgnoreCase("WORK")) {
				tcd.setGridDayNumber(1);
				tcd.setGridConsecutiveDay(1);
			} else {
				tcd.setGridDayNumber(0);
				tcd.setGridConsecutiveDay(0);
			}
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

	private void checkForRestViolations(CrewTimeCardHtgDetails crewTimeCardHtgDetails, CrewTimecardHeaderDto tch, CrewTimecardDayDto tcd, int i) {

		BigDecimal elapsedHours = ZERO;
		BigDecimal prevDayTimeout = ZERO;
		CrewTimecardDayDto prevTcd = null;
		BigDecimal prevDayMultiplier = ZERO;
		BigDecimal prevDayRate = ZERO;
		BigDecimal rvOverrideBand1 = ZERO;
		
		additionalMultiplier = ZERO;
		subtractMultiplier = ZERO;

		System.out.println(i);
		
		if (i == 0) {
			prevDayTimeout = crewTimeCardHtgDetails.getPreviousDayTimeOut();
			prevDayMultiplier = crewTimeCardHtgDetails.getPreviousDayMultiplier();
			prevDayRate = crewTimeCardHtgDetails.getPreviousDayRate();
		} else {
			prevTcd = tch.getTimecardDayList().get(i - 1);

			prevDayTimeout = prevTcd.getTimeOut();
			prevDayMultiplier = prevTcd.getLastUsedMultiplier();
			prevDayRate = prevTcd.getLastUsedRate();
		}

		if (i > 0 && ("HOA".equalsIgnoreCase(prevTcd.getWorkStatus()) || "HOA".equalsIgnoreCase(prevTcd.getWorkStatus()))) {
			elapsedHours = prevTcd.getTimeOut().subtract(prevTcd.getTimeIn());
		}

		HtgOtRule otRule = crewTimeCardHtgDetails.getOtRules().get(tcd.getGridDate());

		HtgRvRule rvRule = loadRvRuleDetails(tch, crewTimeCardHtgDetails, tcd, elapsedHours);

		BigDecimal prevTimeOut = ZERO;
		BigDecimal inTime = tcd.getTimeIn();
		BigDecimal restTime = HOURS_24.subtract(prevDayTimeout); // 24 - prev
																	// time out
																	// + today's
																	// in time
																	// => rest
																	// time

		additionalGross = ZERO;
		BigDecimal invadedGross = ZERO;

		if ((rvRule.getIsPortalToPortal() == 1 || rvRule.getIsIncludeTravelAm() == 1)) {
			if (tcd.getTravelToLeave().compareTo(ZERO) > 0) {
				inTime = tcd.getTravelToLeave();
			} else if (tcd.getSagMakeUpWardToIn().compareTo(ZERO) > 0) {
				inTime = tcd.getSagMakeUpWardToIn();
			}
		}

		// Make any AM/PM adjustments. This is used on some of the DGA contracts
		if (rvRule.getPmAdjustmentHours().compareTo(ZERO) > 0) {
			restTime = restTime.add(rvRule.getPmAdjustmentHours());
			prevTimeOut = restTime;
		}

		if (rvRule.getAmAdjustmentHours().compareTo(ZERO) > 0) {
			inTime = inTime.subtract(rvRule.getAmAdjustmentHours());
		}

		// prevTimeOut = prevTimeOut.add(rvRule.get)

		// total rest time >= RV rules rest time
		restTime = restTime.add(inTime);
		if (restTime.compareTo(rvRule.getDailyBand1()) >= 0) {
			return;
		}
		
		/*BigDecimal difference = BigDecimal.ZERO;
		
		BigDecimal invadedHours = BigDecimal.ZERO;
		difference = prevTimeOut;
		difference = difference.add(rvRule.getDailyBand3());
		difference = difference.subtract(HtgConstants.HOURS_24); */

		/*if (rvRule.getDailyBand3().compareTo(BigDecimal.ZERO) != 0 
				&& rvRule.getDailyBand3().compareTo(new BigDecimal("99")) != 0
				&& difference.compareTo(tcd.getTimeIn()) > 0 
				&& rvRule.getIsMultiBand() == 0) {
			
			ruleDurationDaily = rvRule.getDurationDaily3();
			rulePaymentDaily = rvRule.getPaymentDaily3();
			invadedHours = difference.subtract(tcd.getTimeIn());
			// Always use Band 1 Hours for Invaded Hours
			invadedHours = prevTimeOut.add(rvRule.getDailyBand1()).subtract(HtgConstants.HOURS_24).subtract(inTime);
			
		} else {
			difference = difference.add(rvRule.getDailyBand2());
			difference = difference.subtract(HtgConstants.HOURS_24); 
			
			if (rvRule.getDailyBand2().compareTo(BigDecimal.ZERO) != 0 
					&& rvRule.getDailyBand2().compareTo(new BigDecimal("99")) != 0
					&& difference.compareTo(tcd.getTimeIn()) > 0 
					&& rvRule.getIsMultiBand() == 0) {
				
				ruleDurationDaily = rvRule.getDurationDaily2();
				rulePaymentDaily = rvRule.getPaymentDaily2();
				
				// Always use Band 1 Hours for Invaded Hours
				invadedHours = prevTimeOut.add(rvRule.getDailyBand1()).subtract(HtgConstants.HOURS_24).subtract(inTime);
				
			} else {
				difference = difference.add(rvRule.getDailyBand1());
				difference = difference.subtract(HtgConstants.HOURS_24); 
				
				ruleDurationDaily = rvRule.getDurationDaily1();
				rulePaymentDaily = rvRule.getPaymentDaily1();
				invadedHours = difference.subtract(tcd.getTimeIn());
			}
			
		}*/
		
		
		if (restTime.compareTo(rvRule.getDailyBand3()) < 0 && rvRule.getIsMultiBand() == 0) {
			ruleDurationDaily = rvRule.getDurationDaily3();
			rulePaymentDaily = rvRule.getPaymentDaily3();
		} else if (restTime.compareTo(rvRule.getDailyBand2()) < 0 && rvRule.getIsMultiBand() == 0) {
			ruleDurationDaily = rvRule.getDurationDaily2();
			rulePaymentDaily = rvRule.getPaymentDaily2();
		} else {
			ruleDurationDaily = rvRule.getDurationDaily1();
			rulePaymentDaily = rvRule.getPaymentDaily1();
		}

/*		ruleDurationDaily = rvRule.getDurationDaily1();
		rulePaymentDaily = rvRule.getPaymentDaily1();*/

		// If rule says no penalty
		if ("NONE".equalsIgnoreCase(ruleDurationDaily) || "N/A".equalsIgnoreCase(ruleDurationDaily)) {
			return;
		}

		// calculate RV
		BigDecimal invadedHours = rvRule.getDailyBand1().subtract(restTime);
		if (tcd.getRvHoursOverride().compareTo(ZERO) > 0 && tcd.getRvHoursOverride().compareTo(rvRule.getDailyBand1()) != 0) {
			// RV Band override
			rvOverrideBand1 = tcd.getRvHoursOverride();
		} else {
			rvOverrideBand1 = rvRule.getDailyBand1();

			if (rvRule.getIsAllowOverrides() == 1) {
				tcd.setRvHoursOverride(rvRule.getDailyBand1());
			} else {
				tcd.setRvHoursOverride(ZERO);
			}
		}

		if (tcd.getRvHoursOverride().compareTo(ZERO) > 0) {
			invadedHours = invadedHours.add(tcd.getRvHoursOverride().subtract(rvRule.getDailyBand1()));
		}

		// rvOverrideBand = rvRule.get

		// Determine rate, multiplier
		getRvBandDetails(tch, crewTimeCardHtgDetails, tcd, rvRule, otRule, ruleDurationDaily, rulePaymentDaily, prevDayMultiplier, prevDayRate, i);

		// Apply Penalty duration

		if (ruleDurationDaily.equalsIgnoreCase("INVADED") || ruleDurationDaily.equalsIgnoreCase("INVADED R") || ruleDurationDaily.equalsIgnoreCase("INVADEDD R") || ruleDurationDaily.equalsIgnoreCase("INVADEDDIF")) {
			// INVADED - Penalty calculated on Invaded time
			// INVADED R - Penalty calculated on Invaded time rounded to full
			// hour
			// INVADEDDIF - Penalty calculated on Invaded time minus any paid
			// gross
			// INVADEDD R - Penalty calculated on Invaded time rounded to full
			// hour minus any paid gross

			if (ruleDurationDaily.equalsIgnoreCase("INVADED R") || ruleDurationDaily.equalsIgnoreCase("INVADEDD R")) {
				invadedHours = invadedHours.setScale(0, RoundingMode.UP);
			}

			// Calculate Additional Gross using Grid
			if (additionalMultiplier.compareTo(new BigDecimal("-1")) == 0) {
				BigDecimal tempHours = invadedHours;
				BigDecimal tempGross = ZERO;

				// Look-up Multiplier for Day
				List<OtRuleMultiplierDetailDto> otRuleMultiplierList = otRule.getOtRuleMultiplierDetailList();

				if (otRuleMultiplierList != null && !otRuleMultiplierList.isEmpty()) {
					int j = 0;
					OtRuleMultiplierDetailDto otRuleMultiplier = otRuleMultiplierList.get(j);

					while (tempHours.compareTo(ZERO) > 0) {
						BigDecimal tempMult = otRuleMultiplier.getRuleMultiplier();

						if (rvRule.getRvMultipleCap().compareTo(ZERO) > 0 && tempMult.compareTo(rvRule.getRvMultipleCap()) > 0) {
							// Cap Multiplier
							tempMult = rvRule.getRvMultipleCap();
							// TODO : Rest Violation occurred, but penalty
							// multiplier capped on
						}

						if (otRuleMultiplier.getRuleHours().compareTo(tempHours) >= 0) {
							tempGross = tempHours.multiply(tcd.getHourlyPayRate().multiply(tempMult).divide(new BigDecimal("100"), 6, RoundingMode.HALF_UP));
							additionalGross = additionalGross.add(tempGross);
							break;
						} else {
							tempGross = otRuleMultiplier.getRuleHours().multiply(tcd.getHourlyPayRate().multiply(tempMult).divide(new BigDecimal("100"), 6, RoundingMode.HALF_UP));
							additionalGross = additionalGross.add(tempGross);
							tempHours = tempHours.subtract(otRuleMultiplier.getRuleHours());

							otRuleMultiplier = otRuleMultiplierList.get(++j);
						}
					}
				}

			} else {
				// Use first rate of current day and rule's additional
				// multiplier

				if (additionalMultiplier.compareTo(new BigDecimal("0")) > 0) {
					additionalGross = invadedHours.multiply(rate).multiply(additionalMultiplier);
				} else {
					additionalGross = ZERO;
				}
			}

			if (increment.compareTo(BigDecimal.ONE) != 0 || rvRule.getIsMultiBand() == 1) {
				// Loop through in increments to calculate RV gross
				invadedGross = calcRvGross(tch, crewTimeCardHtgDetails, tcd, otRule, rvRule, prevDayMultiplier, prevDayRate, i, invadedHours);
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

			if (ruleDurationDaily.equalsIgnoreCase("INVADEDDIF")) {
				// Only difference
				BigDecimal hourCount = ZERO;
				BigDecimal grossDiff = ZERO;
				BigDecimal multCap = ZERO;
				BigDecimal temp = ZERO;

				List<TimecardGrossDto> timecardGrossList = tcd.getTimecardGrossList();

				if (timecardGrossList != null && !timecardGrossList.isEmpty()) {
					for (TimecardGrossDto timecardGrossDto : timecardGrossList) {
						if (timecardGrossDto.getPayTypeCode().equalsIgnoreCase("REG") || timecardGrossDto.getPayTypeCode().equalsIgnoreCase("OREG")) {
							if (hourCount.add(timecardGrossDto.getHours()).compareTo(invadedHours) >= 0) {
								temp = invadedHours.subtract(hourCount);

								if (rvRule.getRvMultipleCap().compareTo(ZERO) > 0 && rvRule.getRvMultipleCap().compareTo(new BigDecimal(timecardGrossDto.getMultiplier())) >= 0) {
									multCap = rvRule.getRvMultipleCap();
								} else {
									multCap = new BigDecimal(timecardGrossDto.getMultiplier());
								}

								temp = temp.multiply(multCap);
								temp = temp.multiply(timecardGrossDto.getCalcPayRate());
								temp = temp.divide(new BigDecimal("100.00")).setScale(4, RoundingMode.HALF_UP);
								grossDiff = grossDiff.add(temp);
								break;
							} else {
								grossDiff = grossDiff.add(timecardGrossDto.getHours());
								hourCount = hourCount.add(timecardGrossDto.getHours());
							}
						}
					}
				}

				invadedGross = invadedGross.subtract(grossDiff);
				invadedGross = invadedGross.setScale(2, RoundingMode.HALF_UP);

				if (invadedGross.compareTo(ZERO) < 0) {
					invadedGross = ZERO;
				}

			} else {
				invadedGross = invadedGross.setScale(2, RoundingMode.HALF_UP);
			}
		} else {
			// REST - Penalty calculated on time until a rest period is received
			// REST DIFF - Penalty calculated on time until a rest period is
			// received minus any paid gross

			if (!ruleDurationDaily.equalsIgnoreCase("REST") && !ruleDurationDaily.equalsIgnoreCase("REST DIFF")) {
				// TODO: Invalid Rest Violation Rule, contact System Support -
				// No RV Penalty applied on @ 4574
				return;
			}
			if (rvRule.getInterval() > 0 || rvRule.getIsMultiBand() == 1) {
				if (rvRule.getInterval() > 0) {
					// Interval specified, calculate based on increments
					increment = new BigDecimal(rvRule.getInterval()).divide(new BigDecimal("60.00"), 4, RoundingMode.HALF_UP);
				} else {
					increment = BigDecimal.ONE;
				}

				if (rvRule.getIsCalcOnElapsed() == 0) {
					// Actual Hours, but not including any Deficit time added to
					// reach guarantee
					invadedHours = tcd.getActaulHours().subtract(tcd.getDeficitHours());
				} else {
					// Used in DGA contracts
					invadedHours = tcd.getElapsedHours();
				}

				int incrs = 1;
				BigDecimal tempHours = invadedHours;

				invadedGross = calcRvGross(tch, crewTimeCardHtgDetails, tcd, otRule, rvRule, prevDayMultiplier, prevDayRate, incrs, invadedHours);

				if (ruleDurationDaily.equalsIgnoreCase("REST DIFF")) {
					// Only difference
					invadedGross = invadedGross.subtract(tcd.getNpAmount().subtract(tcd.getMpAmount()).subtract(tcd.getLongDayAmount()));

					if (invadedGross.compareTo(ZERO) < 0) {
						invadedGross = ZERO;
					}
				}

				// Loop through following days until a qualifying "break" in
				// work is found
				for (int j = i + 1; j < 7; j++) {
					CrewTimecardDayDto nextDay = tch.getTimecardDayList().get(j);
					if (!((StringUtils.isBlank(nextDay.getWorkStatus()) || nextDay.getWorkStatus().equalsIgnoreCase("WORK") || nextDay.getWorkStatus().contentEquals("HOA")) && nextDay.getTimeOut().compareTo(ZERO) != 0)) {
						// If next day is not actual day.
						break;
					}

					BigDecimal temp = tcd.getTimeOut().add(rvOverrideBand1);
					temp = temp.subtract(HtgConstants.HOURS_24);

					if (temp.compareTo(nextDay.getTimeIn()) < 0) {
						// OK Break Found
						break;
					}

					invadedGross = BigDecimal.ZERO;
					invadedGross = calcRvGross(tch, crewTimeCardHtgDetails, nextDay, otRule, rvRule, prevDayMultiplier, prevDayRate, j, invadedHours);

					if (ruleDurationDaily.equalsIgnoreCase("REST DIFF")) {
						// Only difference
						invadedGross = invadedGross.subtract(nextDay.getNpAmount().subtract(nextDay.getMpAmount()).subtract(nextDay.getLongDayAmount()));
					}

					if (invadedGross.compareTo(ZERO) > 0) {
						nextDay.setForceAlreadyProcessed(1);

						invadedHours = invadedHours.setScale(4, RoundingMode.HALF_UP);
						invadedGross = invadedGross.setScale(2, RoundingMode.HALF_UP);

						nextDay.setRvCalculatedGross(invadedGross);
						nextDay.setRvCalculatedHours(invadedHours);
					}

				}
			} else {
				// No Interval specified, calculate based on complete days
				invadedHours = tcd.getActaulHours();
				invadedGross = tcd.getActaulHours().multiply(rate);

				if (additionalMultiplier.compareTo(ZERO) <= 0) {
					invadedGross = invadedGross.multiply(multiplier);
				} else {
					multiplier = multiplier.add(additionalMultiplier);
					invadedGross = invadedGross.multiply(multiplier);
				}

				if (ruleDurationDaily.equalsIgnoreCase("REST DIFF")) {
					// Only difference
					BigDecimal temp = tcd.getTotalGross().subtract(tcd.getMpAmount());
					temp  = temp.subtract(tcd.getNpAmount());
					temp  = temp.subtract(tcd.getLongDayAmount());
					invadedGross = invadedGross.subtract(temp);

					if (invadedGross.compareTo(ZERO) < 0) {
						invadedGross = ZERO;
					}
				}

				// Loop through following days until a qualifying "break" in
				// work is found
				for (int j = i + 1; j < 7; j++) {
					CrewTimecardDayDto nextDay = tch.getTimecardDayList().get(j);
					if (!((StringUtils.isBlank(nextDay.getWorkStatus()) || nextDay.getWorkStatus().equalsIgnoreCase("WORK") || nextDay.getWorkStatus().contentEquals("HOA")) && nextDay.getTimeOut().compareTo(ZERO) != 0)) {
						// If next day is not actual day.
						break;
					}

					BigDecimal temp = tcd.getTimeOut().add(rvOverrideBand1);
					temp = temp.subtract(HtgConstants.HOURS_24);

					if (temp.compareTo(nextDay.getTimeIn()) < 0) {
						// OK Break Found
						break;
					}

					BigDecimal invadedHours2 = nextDay.getActaulHours();
					BigDecimal invadedGross2 = nextDay.getActaulHours();

					invadedGross2 = invadedGross2.multiply(rate);
					invadedGross2 = invadedGross2.multiply(multiplier);

					if (ruleDurationDaily.equalsIgnoreCase("REST DIFF")) {
						// Only difference
						invadedGross2 = invadedGross2.subtract(nextDay.getNpAmount().subtract(nextDay.getMpAmount()).subtract(nextDay.getLongDayAmount()));
					}

					if (invadedGross.compareTo(ZERO) > 0) {
						nextDay.setForceAlreadyProcessed(1);

						invadedHours2 = invadedHours2.setScale(4, RoundingMode.HALF_UP);
						nextDay.setRvCalculatedHours(invadedHours2);

						invadedGross2 = invadedGross2.setScale(2, RoundingMode.HALF_UP);

						if (rvRule.getRvTotalCap().compareTo(ZERO) == 0 || rvRule.getRvTotalCap().compareTo(invadedGross2) >= 0) {
							nextDay.setRvCalculatedGross(invadedGross2);
						} else {
							nextDay.setRvCalculatedGross(rvRule.getRvTotalCap());
						}
					}

				}
			}
		}

		if (invadedGross.compareTo(ZERO) > 0) {
			invadedHours = invadedHours.setScale(4, RoundingMode.HALF_UP);
			invadedGross = invadedGross.setScale(2, RoundingMode.HALF_UP);

			tcd.setRvCalculatedHours(invadedHours);
			if (rvRule.getRvTotalCap().compareTo(ZERO) == 0 || rvRule.getRvTotalCap().compareTo(invadedGross) >= 0) {
				tcd.setRvCalculatedGross(invadedGross);
			} else {
				tcd.setRvCalculatedGross(rvRule.getRvTotalCap());
				tch.getMessageList().add(new MessageDto(0, "Rest Violation occurred, but penalty capped on " + tcd.getGridDate()));
			}
			
			if (rvRule.getIsAllowOverrides() == 1) {
				if (tcd.getRvHoursOverride().compareTo(ZERO) == 0) {
					tcd.setRvHoursOverride(rvRule.getDailyBand1());
				}
			}
			
			tcd.setRvHours(rvRule.getDailyBand1());

		} else {
			tch.getMessageList().add(new MessageDto(0, "Rest Violation occurred, but penalty calculated to zero or less on " + tcd.getGridDate()));
			return;
		}
	}

	private BigDecimal calcRvGross(CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails, CrewTimecardDayDto tcd, HtgOtRule otRule, HtgRvRule rvRule, BigDecimal previousDayMultiplier, BigDecimal previousDayRate, int i, BigDecimal invadedHours) {

		BigDecimal tempHours = invadedHours;
		BigDecimal runningTotal = ZERO;
		BigDecimal bandHours = ZERO;
		BigDecimal invadedGross = ZERO;

		if (rvRule.getDailyBand1().compareTo(ZERO) != 0
				&& rvRule.getDailyBand2().compareTo(new BigDecimal("99.00")) != 0
				&& rvRule.getDailyBand2().compareTo(rvRule.getDailyBand1()) < 0 && rvRule.getIsMultiBand() == 1) {
			bandHours = rvRule.getDailyBand1().subtract(rvRule.getDailyBand2());
		}

		if (tempHours.compareTo(ZERO) > 0) {
			// Loop through invaded time in penalty increments, i.e. 30 minutes

			while (tempHours.compareTo(ZERO) > 0) {
				if (rvRule.getIsMultiBand() == 1 && bandHours.compareTo(ZERO) > 0) {
					runningTotal = runningTotal.add(increment);

					if (runningTotal.compareTo(bandHours) > 0) {
						if (rvRule.getDailyBand3().compareTo(ZERO) != 0 && rvRule.getDailyBand3().compareTo(new BigDecimal("99")) != 0 && rvRule.getDailyBand3().compareTo(rvRule.getDailyBand1()) < 0 && rvRule.getDailyBand1().subtract(rvRule.getDailyBand3()).compareTo(bandHours) > 0) {
							bandHours = rvRule.getDailyBand1().subtract(rvRule.getDailyBand3());

							if (rvRule.getDailyBand2().compareTo(ZERO) != 0 && rvRule.getDailyBand2().compareTo(new BigDecimal("99")) != 0) {
								rulePaymentDaily = rvRule.getPaymentDaily2();
								ruleDurationDaily = rvRule.getDurationDaily2();
							} else {
								rulePaymentDaily = rvRule.getPaymentDaily1();
								ruleDurationDaily = rvRule.getDurationDaily1();
							}
						} else {
							bandHours = new BigDecimal("999");

							if (rvRule.getDailyBand3().compareTo(ZERO) != 0 && rvRule.getDailyBand3().compareTo(new BigDecimal("99")) != 0) {
								rulePaymentDaily = rvRule.getPaymentDaily3();
								ruleDurationDaily = rvRule.getDurationDaily3();
							} else if (rvRule.getDailyBand2().compareTo(ZERO) != 0 && rvRule.getDailyBand2().compareTo(new BigDecimal("99")) != 0) {
								rulePaymentDaily = rvRule.getPaymentDaily2();
								ruleDurationDaily = rvRule.getDurationDaily2();
							} else {
								rulePaymentDaily = rvRule.getPaymentDaily1();
								ruleDurationDaily = rvRule.getDurationDaily1();
							}
						}

						// reset multiplier/rate when band change
						getRvBandDetails(tch, htgDetails, tcd, rvRule, otRule, ruleDurationDaily, rulePaymentDaily, previousDayMultiplier, previousDayRate, i);
					}
				}

				tempHours = tempHours.subtract(increment);
				BigDecimal temp = increment.multiply(rate);

				if (additionalMultiplier.compareTo(ZERO) > 0) {
					temp = temp.multiply((multiplier.add(additionalMultiplier)));
				} else {
					temp = temp.multiply(multiplier);
				}

				invadedGross = invadedGross.add(temp);

				if (rulePaymentDaily.startsWith("PREV+")) {
					additionalGross = additionalGross.multiply(increment);
					invadedGross = invadedGross.add(additionalGross);
				}
			}
		}

		return invadedGross.setScale(2, RoundingMode.HALF_UP);
	}

	private void getRvBandDetails(CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails, CrewTimecardDayDto tcd, HtgRvRule rvRule, HtgOtRule otRule, String ruleDurationDaily, String rulePaymentDaily, BigDecimal previousDayMultiplier, BigDecimal previousDayRate, int i) {

		if ((rulePaymentDaily.endsWith("X") || rulePaymentDaily.endsWith("x")) && !rulePaymentDaily.startsWith("PREV")) {

			if (rulePaymentDaily.length() > 3 && rulePaymentDaily.substring(0, 2).equals("OT")) {
				// OT Multiplier - OT 0.3333X
				multiplier = new BigDecimal("0.333333");

				// Get Premium Rate
				rate = tcd.getHourlyOtRate();

			} else if (rulePaymentDaily.length() > 4 && rulePaymentDaily.substring(0, 3).equals("DAY")) {
				// Day Multiplier - Day 0.25X, 0.5X, Day1X
				multiplier = new BigDecimal(rulePaymentDaily.substring(4, rulePaymentDaily.length() - 1));

				if (tcd.getPayRate().compareTo(BigDecimal.ZERO) > 0) {
					rate = tcd.getPayRate();
				} else {
					rate = tch.getNegotiationRate();
				}
				
			} else if (rulePaymentDaily.length() > 5 && rulePaymentDaily.substring(0, 4).equals("PREM")) {
				// Hour Multiplier - 0.5X, 1X, 1.5X, 2X, 2.5X, 3X, Prem1X
				multiplier = new BigDecimal(rulePaymentDaily.substring(4, rulePaymentDaily.length() - 1));
				rate = tcd.getHourlyPayRate();
				if (multiplier.compareTo(BigDecimal.ONE) != 0) {
					// update multiplier rather than use premium rate, always
					// assumes 11/10!
					multiplier = multiplier.multiply(new BigDecimal("1.1"));
				}
			} else if (rulePaymentDaily.length() > 6 && rulePaymentDaily.substring(0, 5).equals("SCALE")) {
				multiplier = new BigDecimal(rulePaymentDaily.substring(6, rulePaymentDaily.length() - 1));

				rate = tcd.getHourlyScaleRate();
				
				if (tcd.getHourlyScaleRate().compareTo(ZERO) > 0 || tch.getHourlyScaleRate().compareTo(ZERO) > 0) {
					if (tcd.getHourlyScaleRate().compareTo(ZERO) > 0) {
						rate = tcd.getHourlyScaleRate();	
					} else {
						rate = tch.getHourlyScaleRate();
					}
					
				} else {
					rate = tcd.getHourlyPayRate();
				}
			} else {
				// Current day.
				multiplier = new BigDecimal(rulePaymentDaily.substring(0, rulePaymentDaily.length() - 1));
				rate = tcd.getHourlyPayRate();
			}
		} else if (rulePaymentDaily.endsWith("%")) {
			// Percentage Penalty - e.g. MC 15%, NEG 15%
			if (rulePaymentDaily.length() > 3 && rulePaymentDaily.substring(0, 2).equals("MC")) {
				multiplier = new BigDecimal(rulePaymentDaily.substring(3, rulePaymentDaily.length() - 1)).divide(new BigDecimal("100"), 4, RoundingMode.HALF_UP);

				getRatesForRestViolations(tch, htgDetails, tcd, i, true);
				// TODO: Get functionality of getting rate
			} else if (rulePaymentDaily.length() > 4 && rulePaymentDaily.substring(0, 3).equals("NEG")) {
				multiplier = new BigDecimal(rulePaymentDaily.substring(4, rulePaymentDaily.length() - 1)).divide(new BigDecimal("100"), 4, RoundingMode.HALF_UP);
				getRatesForRestViolations(tch, htgDetails, tcd, i, false);
			} else {

				// TODO - Invalid Rest Violation Rule, contact System Support -
				// No RV Penalty applied on
				return;
			}
		} else if (rulePaymentDaily.startsWith("PREV")) {
			// Get Last Rate/Multiplier from Previous Day
			if (rulePaymentDaily.endsWith("X") || rulePaymentDaily.endsWith("x")) {
				additionalMultiplier = new BigDecimal(rulePaymentDaily.substring(5, rulePaymentDaily.length() - 1));
			} else if (rulePaymentDaily.endsWith("MULT-1")) {
				// Use Grid
				additionalMultiplier = new BigDecimal("-1");
				subtractMultiplier = new BigDecimal("1");
			} else if (rulePaymentDaily.endsWith("MULT") || rulePaymentDaily.endsWith("RATE")) {
				additionalMultiplier = BigDecimal.ZERO;
			} else if (rulePaymentDaily.startsWith("PREVXGRD+")) {
				additionalMultiplier = new BigDecimal(rulePaymentDaily.substring(9, 10));
			} else {
				// Use Grid
				additionalMultiplier = new BigDecimal("-1");
			}

			// Get Previous Rate and Multiplier

			if (i == htgDetails.getFirstDayToCount()) {
				if (htgDetails.getPreviousGross().compareTo(ZERO) > 0) {
					multiplier = htgDetails.getPreviousDayMultiplier();
					rate = htgDetails.getPreviousDayRate();
				}
			} else {
				multiplier = previousDayMultiplier;
				rate = previousDayRate;
			}

			// Get extended Multiplier
			multiplier = getPremiumOTMultiplierExtended(htgDetails, tcd, multiplier.divide(new BigDecimal("100"), 4, RoundingMode.HALF_UP), i);

			if (subtractMultiplier.compareTo(ZERO) != 0 && multiplier.compareTo(BigDecimal.ONE) > 0) {
				multiplier = multiplier.subtract(subtractMultiplier);
			}

			if (rulePaymentDaily.startsWith("PREVXGRD+")) {
				// Use first multiplier of current day.
				multiplier = multiplier.multiply(new BigDecimal(tcd.getTimecardGrossList().get(0).getMultiplier()).divide(new BigDecimal("100"), 4, RoundingMode.HALF_UP));
				multiplier = multiplier.add(additionalMultiplier);
				additionalMultiplier = ZERO;

			}
		} else {
			// TODO: Error message
			return;
		}

		// Get interval information
		if (new BigDecimal(rvRule.getInterval()).compareTo(ZERO) > 0) {
			increment = new BigDecimal(rvRule.getInterval()).divide(new BigDecimal("60.00"), 4, RoundingMode.HALF_UP);

			if (increment.compareTo(BigDecimal.ONE) != 0 && !(rulePaymentDaily.endsWith("X") && !rulePaymentDaily.startsWith("PREV") && rulePaymentDaily.length() > 3 && rulePaymentDaily.substring(0, 2).equalsIgnoreCase("OT"))) {
				// e.g. if the increment is 30 mins, the multiplier will be
				// doubled
				// if the increment is 120 mins, the multiplier will be halved

				multiplier = multiplier.multiply(BigDecimal.ONE.divide(increment, 4, RoundingMode.HALF_UP));
				if (additionalMultiplier.compareTo(BigDecimal.ZERO) > 0) {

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
				// TODO - Error message Rest Violation occurred, but penalty
				// multiplier capped on
			} else if (multiplier.add(additionalMultiplier).compareTo(multCap) > 0) {
				additionalMultiplier = multCap.subtract(multiplier);
				// TODO -
				// tcd.setG_Message("Rest Violation occurred, but penalty multiplier capped on "
				// + sdfmdy.format(tcd.getG_Date(i)), "", "Info", -1);
			}
		}
	}

	private BigDecimal getPremiumOTMultiplierExtended(CrewTimeCardHtgDetails htgDetails, CrewTimecardDayDto tcd, BigDecimal multiplier, int i) {

		// TODO : fix the logic of premium pay type.
		if (htgDetails.getPayPremiumOtType() == 2 && htgDetails.getIsCommercialCard() == 1 && htgDetails.getIsIgnorePremiumOt() == 0) {

		}
		return multiplier;
	}
	
	
	@Override
	public List<String> getOverlappingDays(final Long timecardHeaderId, final Integer projectEmployeeId, final Long timecardHeaderAdjustFromId, final Long batchId, final String startOfWeek, int dayRange) {
		return htgCalculationDao.getOverlappingDays(timecardHeaderId, projectEmployeeId, timecardHeaderAdjustFromId, batchId, startOfWeek, dayRange);
	}

	private void getRatesForRestViolations(CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails, CrewTimecardDayDto tcd, int i, boolean useMc) {
	
		if (useMc) {
			//When using MC, always use Scale Rate
			if (tcd.getHourlyScaleRate().compareTo(ZERO) != 0) {
				rate = tcd.getHourlyScaleRate();
			} else {
				rate = htgDetails.getHourlyScaleRate();
			}
			
		} else {
			if (tcd.getPayRate().compareTo(ZERO) != 0) {
				rate = tcd.getPayRate();
			} else {
				rate = tch.getNegotiationRate();
			}
			
		}
		
		if (tch.getRateUnit().equals("W") && !useMc) {
			// TODO: check functionality
			if (tch.getGuaranteeDays() != 0) {
				rate = rate.divide(new BigDecimal(tch.getGuaranteeDays()), 6, RoundingMode.HALF_UP);
			} else {
				// Assume 5 days
				rate = rate.divide(new BigDecimal(5), 6, RoundingMode.HALF_UP);
			}
		} else if (tch.getRateUnit().equals("H") || useMc) {
			BigDecimal hours = BigDecimal.ZERO;
			if (useMc) {
				if (tcd.getMinimumCallHours().compareTo(ZERO) > 0) {
					hours = tcd.getMinimumCallHours();
				} else {
					hours = tch.getMinCallHours();
				}
			} else {
				if (tcd.getGuaranteeHours().compareTo(ZERO) > 0) {
					hours = tcd.getGuaranteeHours();
				} else {
					hours = tch.getGuaranteeHours();
				}
			}
			
			BigDecimal dayRate = BigDecimal.ZERO;
			BigDecimal priorHours = BigDecimal.ZERO;
			BigDecimal tempRate = rate;
			
			if (tch.getRateUnit().equals("H") || (useMc && hours.compareTo(ZERO) > 0)) {
				// Calculate Daily Rate using OT Grid
				
				HtgOtRule otRule = htgDetails.getOtRules().get(tcd.getGridDate());
				List<OtRuleMultiplierDetailDto> otMultipliers = otRule.getOtRuleMultiplierDetailList();
				
				for (OtRuleMultiplierDetailDto otMultiplierDto : otMultipliers) {
					
					if (hours.compareTo(otMultiplierDto.getRuleHours()) <= 0) {
						BigDecimal temp = hours;
						temp = temp.subtract(priorHours);
						temp = temp.multiply(otMultiplierDto.getRuleMultiplier());
						temp = temp.multiply(tempRate);
						temp  = temp.divide(HtgConstants.MULTIPLIER_100X, 6, RoundingMode.HALF_UP);
						dayRate = dayRate.add(temp);
						break;
					} else {
						BigDecimal temp = otMultiplierDto.getRuleHours();
						temp = temp.subtract(priorHours);
						temp = temp.multiply(otMultiplierDto.getRuleMultiplier());
						temp = temp.multiply(tempRate);
						temp  = temp.divide(HtgConstants.MULTIPLIER_100X, 6, RoundingMode.HALF_UP);
						dayRate = dayRate.add(temp);
						priorHours = priorHours.add(otMultiplierDto.getRuleHours());
					}
				}
				
				rate = dayRate;
			} else {
				if (useMc) {
					if (hours.compareTo(ZERO) == 0) {
						tch.getMessageList().add(new MessageDto(0, "Rest Violation Rule uses MC, but MC has not been set on " + tcd.getGridDate()));
					} 
					
					if (rate.compareTo(ZERO) == 0) {
						tch.getMessageList().add(new MessageDto(0, "Rest Violation Rule uses Scale Rate, but Scale Rate has not been set on " + tcd.getGridDate()));
					}
				} else {
					if (tcd.getPayRate().compareTo(ZERO) == 0) {
						rate = tcd.getPayRate();
					} else {
						rate = tch.getNegotiationRate();
					}
					
				}
			}
			
		}
	}
	
	public void setHtgService(HtgService htgService) {
		this.htgService = htgService;
	}
}
