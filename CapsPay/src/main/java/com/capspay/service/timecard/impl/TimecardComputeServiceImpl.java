package com.capspay.service.timecard.impl;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.setup.ContractDao;
import com.capspay.dao.system.PayTypeMappingDao;
import com.capspay.dao.timecard.HtgCalculationDao;
import com.capspay.dto.common.MessageDto;
import com.capspay.dto.htg.*;
import com.capspay.dto.rules.OtRuleMultiplierDetailDto;
import com.capspay.dto.timecard.*;
import com.capspay.model.common.TcHtgLog;
import com.capspay.service.htg.HtgService;
import com.capspay.service.timecard.TimecardComputeService;
import com.capspay.utils.*;
import org.apache.commons.beanutils.BeanUtils;
import org.apache.commons.beanutils.BeanUtilsBean;
import org.apache.commons.lang3.StringUtils;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.lang.reflect.InvocationTargetException;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.*;

import static com.capspay.utils.ApplicationConstants.*;
import static com.capspay.utils.HtgConstants.ALL;
import static com.capspay.utils.HtgConstants.*;
@Transactional(readOnly = true)
@Service
public class TimecardComputeServiceImpl implements TimecardComputeService {

	private static final Logger logger = LoggerFactory.getLogger(TimecardComputeServiceImpl.class);
	private BigDecimal multiplier = BigDecimal.ZERO;
	private BigDecimal additionalMultiplier = BigDecimal.ZERO;
	private BigDecimal rate = BigDecimal.ZERO;
	private BigDecimal subtractMultiplier = BigDecimal.ZERO;
	private BigDecimal increment = BigDecimal.ZERO;
	private CrewTimecardHeaderDto originalTch;

	BigDecimal additionalGross = BigDecimal.ZERO;

	// For RV
	String ruleDurationDaily = EMPTY_STRING;
	String rulePaymentDaily = EMPTY_STRING;
	String flat = EMPTY_STRING;
	String band = EMPTY_STRING;
	private BigDecimal weeklyBandLegth = BigDecimal.ZERO;

	@Autowired
	private HtgCalculationDao htgCalculationDao;

	@Autowired
	private HtgService htgService;
	
	@Autowired
	PayTypeMappingDao payTypeMappingDao;
	
	@Autowired
	ContractDao contractDao;
	
	@Autowired
	CommonDao commonDao;

	@Override
	public void processExemptTimecard(CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails,Map<String,TcHtgLog> htgLog) {

		// iterate each time card day
		String methodName=new Throwable().getStackTrace()[0].getMethodName();
		TcHtgLog logHtg=new TcHtgLog();
		try {
			String ssn = CommonUtil.nullCheck(tch.getSsn());
			if (!"".equals(ssn)) {
				logHtg.setLast4Ssn(CommonUtil.nullCheck(tch.getSsn().substring(tch.getSsn().length() - 4, tch.getSsn().length())));
			}
			Long headerId=tch.getTimecardHeaderId();
			logHtg.setBatchId(tch.getBatchId());
			logHtg.setFirstName(CommonUtil.nullCheck(tch.getFirstName()));
			logHtg.setHeaderId(headerId);
			logHtg.setLastName(CommonUtil.nullCheck(tch.getLastName()));
			logHtg.setMessage("processExemptTimecard starts");
			logHtg.setCreatedBy(tch.getUpdateUser()!=null?Long.valueOf(tch.getUpdateUser()):null);
			logHtg.setStep(methodName+"-"+headerId);
			logHtg.setCreatedOn(new Date());
			htgLog.put(logHtg.getStep(), logHtg);
			List<CrewTimecardDayDto> timecardDayList = tch.getTimecardDayList();
			SimpleDateFormat sdf = new SimpleDateFormat(DATE_FORMAT);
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

						if (!(SUNDAY.equalsIgnoreCase(dow) || SATURDAY.equalsIgnoreCase(dow))) {
							monToFridayCount++;
						}
					}
				} catch (ParseException e) {
					logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
				}
			}

			for (CrewTimecardDayDto timecardDay : timecardDayList) {
				String workStatus = timecardDay.getWorkStatus();
				if (StringUtils.isBlank(workStatus) && timecardDay.getDeleted() == 1) {
					continue;
				}

				try {
					if (timecardDay.getTimeIn().compareTo(BigDecimal.ZERO) > 0 && timecardDay.getTimeOut().compareTo(BigDecimal.ZERO) > 0
							&& TC_STATUS_TRAVEL.equals(timecardDay.getWorkStatus()) && "NON".equals(timecardDay.getUnionId())) {
						tch.getMessageList().add(new MessageDto(1, "YOU MUST NOT ENTER ANY TIMES ON TRAVEL DAYS " + new SimpleDateFormat("EEE, dd/MM/yyyy").format(DateUtil.parseDate(timecardDay.getGridDate()))));
						break;
					}
				} catch (Exception e) {
					logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
				}

				String dow = EMPTY_STRING;
				try {
					Date gridDate = sdf.parse(timecardDay.getGridDate());
					dow = sdfDow.format(gridDate);
				} catch (Exception e) {
					logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
				}

				if (RATE_UNIT_WEEK.equals(tch.getRateUnit()) && ((totalWorkDays == 7 && (SUNDAY.equalsIgnoreCase(dow) || SATURDAY.equalsIgnoreCase(dow)))
						|| (totalWorkDays == 6 && SATURDAY.equalsIgnoreCase(dow))
						|| (totalWorkDays == 6 && monToFridayCount == 5 && SUNDAY.equalsIgnoreCase(dow)))) {
					continue;
				}
			
			/*if(RATE_UNIT_WEEK.equals(tch.getRateUnit())){
				if(processedDays > guaranteeDays){
					continue;
				}
			}*/

				BigDecimal hourlyRate = BigDecimal.ZERO;
				BigDecimal workedHours = BigDecimal.ZERO;
				BigDecimal dailyRate = BigDecimal.ZERO;
				BigDecimal guaranteeHours = timecardDay.getGuaranteeHours() != null && timecardDay.getGuaranteeHours().compareTo(BigDecimal.ZERO) > 0 ? timecardDay.getGuaranteeHours() : tch.getGuaranteeHours();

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
				timecardGross.setMultiplier(new BigDecimal(100));
				// Find hourly rate & worked hours

				BigDecimal sickTimeHours = BigDecimal.ZERO;
				String payType = "";
				String workState = StringUtils.isBlank(timecardDay.getWorkState()) ? tch.getWorkState() : timecardDay.getWorkState();
				Integer workLocationId = timecardDay.getLocationId() == null || timecardDay.getLocationId() < 1 ? tch.getLocationId() : timecardDay.getLocationId();

				List<HtgStateMinimumWage> minimumWages = htgCalculationDao.getStateMinimumWage(workLocationId, timecardDay.getGridDate(), workState);
				if (minimumWages != null && !minimumWages.isEmpty()) {
					BigDecimal minimumFederalDailyRate = BigDecimal.ZERO;
					BigDecimal minimumFederalWeeklyRate = BigDecimal.ZERO;
					BigDecimal minimumStateDailyRate = BigDecimal.ZERO;
					BigDecimal minimumStateWeeklyRate = BigDecimal.ZERO;
					BigDecimal dailyPayRate = BigDecimal.ZERO;
					Integer locationId = 0;

					for (HtgStateMinimumWage htgStateMinimumWage : minimumWages) {
						if (htgStateMinimumWage.getStateCode().equalsIgnoreCase("FED")) {
							minimumFederalDailyRate = htgStateMinimumWage.getDailyMinWageExempt();
							minimumFederalWeeklyRate = htgStateMinimumWage.getWeeklyMinWageExempt();
						} else {
							minimumStateDailyRate = htgStateMinimumWage.getDailyMinWageExempt();
							minimumStateWeeklyRate = htgStateMinimumWage.getWeeklyMinWageExempt();
							if (htgStateMinimumWage.getLocationId() > 0) {
								locationId = htgStateMinimumWage.getLocationId();
								break;
							}
						}
					}

					if (RATE_UNIT_DAY.equals(tch.getRateUnit())) {

						guaranteeHours = guaranteeHours.compareTo(BigDecimal.ZERO) > 0 ? guaranteeHours : new BigDecimal(8);
						workedHours = guaranteeHours;
						hourlyRate = timecardDay.getPayRate() != null && timecardDay.getPayRate().compareTo(BigDecimal.ZERO) > 0 ? timecardDay.getPayRate().divide(workedHours, 6, RoundingMode.HALF_UP)
								: tch.getNegotiationRate().divide(workedHours, 6, RoundingMode.HALF_UP);

						dailyRate = timecardDay.getPayRate() != null && timecardDay.getPayRate().compareTo(BigDecimal.ZERO) > 0 ? timecardDay.getPayRate() : tch.getNegotiationRate();
						if (timecardDay.getIsRateLessThanExemptWage()==0 && "NON".equals(tch.getUnionId()) && ((timecardDay.getTimeIn().compareTo(BigDecimal.ZERO) > 0 && timecardDay.getTimeOut().compareTo(BigDecimal.ZERO) > 0) || CommonUtil.nullCheck(timecardDay.getWorkStatus()).length()>0)) {
							if ((minimumStateDailyRate.compareTo(minimumFederalDailyRate) < 0) && (dailyRate.compareTo(minimumFederalDailyRate) < 0)) {
								timecardDay.setIsRateLessThanExemptWage(1);
								tch.setIsExemptWageError(1);
								tch.getMessageList().add(new MessageDto(1, "Rate is less than Federal Minimum Exempt Threshold of " + minimumFederalDailyRate));
							} else if (dailyRate.compareTo(minimumStateDailyRate) < 0) {
								timecardDay.setIsRateLessThanExemptWage(1);
								tch.setIsExemptWageError(1);
								if (locationId > 0) {
									tch.getMessageList().add(new MessageDto(1, "Rate is less than Location Minimum Exempt Threshold of " + minimumStateDailyRate));
								} else {
									tch.getMessageList().add(new MessageDto(1, "Rate is less than State Minimum Exempt Threshold of " + minimumStateDailyRate));
								}
							}
						}
						timecardGross.setCalcPayRate(dailyRate);
						timecardGross.setHours(new BigDecimal(1));
						timecardGross.setGross(dailyRate);

						sickTimeHours = new BigDecimal(8);
						payType = "TD";

					} else if (RATE_UNIT_WEEK.equals(tch.getRateUnit())) {
						guaranteeHours = guaranteeHours.compareTo(BigDecimal.ZERO) > 0 ? guaranteeHours : new BigDecimal(tch.getGuaranteeDays() * 8);
						workedHours = guaranteeHours.divide(new BigDecimal(tch.getGuaranteeDays()), 6, RoundingMode.HALF_UP);

						hourlyRate = timecardDay.getPayRate() != null && timecardDay.getPayRate().compareTo(BigDecimal.ZERO) > 0 ? timecardDay.getPayRate().divide(guaranteeHours, 6, RoundingMode.HALF_UP)
								: tch.getNegotiationRate().divide(guaranteeHours, 6, RoundingMode.HALF_UP);
						dailyRate = timecardDay.getPayRate() != null && timecardDay.getPayRate().compareTo(BigDecimal.ZERO) > 0 ? timecardDay.getPayRate().divide(new BigDecimal(tch.getGuaranteeDays()), 6, RoundingMode.HALF_UP)
								: tch.getNegotiationRate().divide(new BigDecimal(tch.getGuaranteeDays()), 6, RoundingMode.HALF_UP);
						if(timecardDay.getIsRateLessThanExemptWage()==0 && "NON".equals(tch.getUnionId()) && ((timecardDay.getTimeIn().compareTo(BigDecimal.ZERO) > 0 && timecardDay.getTimeOut().compareTo(BigDecimal.ZERO) > 0)  || CommonUtil.nullCheck(timecardDay.getWorkStatus()).length()>0)) {
							if ((minimumStateWeeklyRate.compareTo(minimumFederalWeeklyRate) < 0) && (tch.getNegotiationRate().compareTo(minimumFederalWeeklyRate) < 0)) {
								timecardDay.setIsRateLessThanExemptWage(1);
								tch.setIsExemptWageError(1);
								tch.getMessageList().add(new MessageDto(1, "Rate is less than Federal Minimum Exempt Threshold of " + minimumFederalWeeklyRate));
							} else if (tch.getNegotiationRate().compareTo(minimumStateWeeklyRate) < 0) {
								timecardDay.setIsRateLessThanExemptWage(1);
								tch.setIsExemptWageError(1);
								if (locationId > 0) {
									tch.getMessageList().add(new MessageDto(1, "Rate is less than Location Minimum Exempt Threshold of " + minimumStateWeeklyRate));
								} else {
									tch.getMessageList().add(new MessageDto(1, "Rate is less than State Minimum Exempt Threshold of " + minimumStateWeeklyRate));
								}
							}
						}
						timecardGross.setCalcPayRate(dailyRate);
						timecardGross.setHours(new BigDecimal(1));
						timecardGross.setGross(dailyRate);

						sickTimeHours = new BigDecimal(8);
						payType = "TD";
					} else {
						// Assuming hourly rate
						hourlyRate = timecardDay.getPayRate() != null && timecardDay.getPayRate().compareTo(BigDecimal.ZERO) > 0 ? timecardDay.getPayRate() : tch.getNegotiationRate();
						workedHours = guaranteeHours;
						sickTimeHours = workedHours;
						timecardGross.setCalcPayRate(hourlyRate);
						timecardGross.setHours(workedHours);
						timecardGross.setGross(hourlyRate.multiply(workedHours));
						payType = "TH";
					}
				}
			BigDecimal dailyPayRate = hourlyRate;
			String scaleRateWarning = "This contract has conditions for employees being paid at scale. Please be sure to adhere to these conditions or reach out to System Support if needed.";
			Boolean isScaleRateWarning = false;
			
			if (tch.getRateUnit().equals(HtgConstants.RATE_UNIT_DAY) || tch.getRateUnit().equals(HtgConstants.RATE_UNIT_WEEK)) {
				payType = (timecardDay.getHourlyPayRate().compareTo(BigDecimal.ZERO) > 0) ? "TD" : "TH";
			} else if (tch.getRateUnit().equals(HtgConstants.RATE_UNIT_HOUR)) {				
				payType = (timecardDay.getPayRate().compareTo(BigDecimal.ZERO) > 0) ? "TD" : "TH";
			}
			
			if(("CREW".equalsIgnoreCase(tch.getTimecardType()) || "CREW2".equalsIgnoreCase(tch.getTimecardType())) && tch.getIsContractAtScale()==1 
					&& ((payType.equals("TD") && dailyPayRate.compareTo(timecardDay.getHourlyScaleRate())==0)
							|| (payType.equals("TH") && dailyPayRate.compareTo(tch.getHourlyScaleRate())==0))) {
				if(tch.getMessageList().size()>0) {
					for(MessageDto msg : tch.getMessageList()) {
						if(!msg.getMessage().equalsIgnoreCase(scaleRateWarning)) {
							isScaleRateWarning=true;
						}
					}	
				}else {
					isScaleRateWarning=true;
				}			
			}
			if(isScaleRateWarning) {
				tch.getMessageList().add(new MessageDto(0, scaleRateWarning));
			}
			
			// Currently hard coded for HNW. Assuming exempt employees don't get IDLE, DOWN and Travel work statuses. 
			if ("HNW".equalsIgnoreCase(timecardDay.getWorkStatus()) || "HOLPAY".equalsIgnoreCase(timecardDay.getWorkStatus())) {
				timecardGross.setPayTypeCode("HOLPAY");
			} else {
				if ("CREW2".equalsIgnoreCase(htgDetails.getTimecardType())) {
					timecardGross.setPayTypeCode("DAY");	
				} else {
					timecardGross.setPayTypeCode("REG");	
				}	
			}

			timecardGross.setHourlyPayRate(hourlyRate);
			timecardGross.setIsFromCalculation(1);
			timecardGross.setPensionHours(BigDecimal.ZERO);
			timecardGross.setContractUnionScheduleOccupationId(timecardDay.getContractUnionScheduleOccupationId());
			timecardGross.setTcFringePayoutId(null);
			timecardGross.setTimecardDayHnwPayoutId(null);
			timecardGross.setDeleted(0);
			timecardGross.setUpdateCount(0);
			timecardGross.setHourlyScaleRate(BigDecimal.ZERO);
			timecardGross.setBenefitHourlyScaleRate(BigDecimal.ZERO);
			timecardGross.setIsOverrideSickTimeHours(0);
			timecardGross.setIsHideRate(0);
			timecardGross.setDayNumber(1);
			if (htgDetails.getIsSundayDay7() == 0) {
				timecardDay.setGridDayNumber(1);
				timecardDay.setGridConsecutiveDay(1);
			}
			timecardGross.setSickTimeHours(sickTimeHours);

			ArrayList<TimecardGrossDto> timeCardGrossList = new ArrayList<TimecardGrossDto>();
			timeCardGrossList.add(timecardGross);
			timecardDay.setTimecardGrossList(timeCardGrossList);
		}
		
		}
		catch(Exception e) 
		{
			TcHtgLog logHtgE=new TcHtgLog();
			String ssnE=CommonUtil.nullCheck(tch.getSsn());
			if(!"".equals(ssnE)) {
			logHtgE.setLast4Ssn(CommonUtil.nullCheck(tch.getSsn().substring(tch.getSsn().length()-4,tch.getSsn().length())));
					}
			logHtgE.setBatchId(tch.getBatchId());
			logHtgE.setFirstName(CommonUtil.nullCheck(tch.getFirstName()));
			logHtgE.setHeaderId(tch.getTimecardHeaderId());
			logHtgE.setLastName(CommonUtil.nullCheck(tch.getLastName()));
			logHtgE.setMessage("processExemptTimecard Ends With EXception-"+ ExceptionUtils.getStackTrace(e));
			logHtgE.setCreatedBy(Long.valueOf(tch.getUpdateUser()));
			logHtg.setStep(methodName+"-End");
			logHtgE.setCreatedOn(new Date());
			htgLog.put(logHtgE.getStep(),logHtgE);	
			throw e;
		}
	}

	@Override
	public void processNonExemptTimecard(CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails,Map<String,TcHtgLog> htgLog) throws ParseException, IllegalAccessException, InvocationTargetException {
		String methodName=new Throwable().getStackTrace()[0].getMethodName();
		TcHtgLog logHtg=new TcHtgLog();
		try {
		String ssn=CommonUtil.nullCheck(tch.getSsn());
		if(!"".equals(ssn)) {
		logHtg.setLast4Ssn(CommonUtil.nullCheck(tch.getSsn().substring(tch.getSsn().length()-4,tch.getSsn().length())));
					}
		Long headerId=tch.getTimecardHeaderId();
		logHtg.setBatchId(tch.getBatchId());
		logHtg.setFirstName(CommonUtil.nullCheck(tch.getFirstName()));
		logHtg.setHeaderId(headerId);
		logHtg.setLastName(CommonUtil.nullCheck(tch.getLastName()));
		logHtg.setMessage("processNonExemptTimecard starts");
		logHtg.setCreatedBy(Long.valueOf(CommonUtil.nullCheck(tch.getUpdateUser())));
		logHtg.setStep(methodName+"-"+headerId);
		logHtg.setCreatedOn(new Date());
		htgLog.put(logHtg.getStep(),logHtg);
//		int firstDayOfTimecard = 1;
		int dayNumber = 1;
		int consecutiveDayNumber = 1;
//		boolean prevWeekExist = false;
		int firstDataEntryDay = -1;
		int timecardDayCount = 0;
		
		if (tch.getTimecardTypeId().equals(1) || htgDetails.getTimecardTypeId() == 1) {
			timecardDayCount = tch.getTimecardDayList().size();
		} else {
			timecardDayCount = 7;
		}

		originalTch = new CrewTimecardHeaderDto();
		BeanUtils.copyProperties(originalTch, tch);

		BigDecimal weeklyBumpGross = BigDecimal.ZERO;

		List<CrewTimecardDayDto> timecardDayList = tch.getTimecardDayList();

		// Fetch week time card data
		// find first day with data
		if (timecardDayList != null && !timecardDayList.isEmpty()) {
			for (CrewTimecardDayDto tcd : timecardDayList) {
				firstDataEntryDay++;
				if (StringUtils.isNotBlank(tcd.getWorkStatus())) {
					htgDetails.setFirstDayToCount(firstDataEntryDay);
					break;
				}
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

		// Check for producers start of week
		if (StringUtils.isNotBlank(tch.getStartOfProducersWeek()) && tch.getIsOnProducerWeek() == 1) {
			c.setTime(DateUtil.parseDate(tch.getStartOfProducersWeek()));
			producerStartOfWeekDayNumber = c.get(Calendar.DAY_OF_WEEK);
		}
		
		boolean isProdStartWeekApplied = false;

		CrewTimecardDayDto tcd = timecardDayList.get(firstDataEntryDay);

		// Check whether first day of work week is on producer start of week
		if (producerStartOfWeekDayNumber != null) {
			c.setTime(DateUtil.parseDate(tcd.getGridDate()));
			// Reset dates if they are on producer start of week
			if (producerStartOfWeekDayNumber == c.get(Calendar.DAY_OF_WEEK)) { //  && htgDetails.getIsSundayDay7() == 0
				tcd.setGridConsecutiveDay(0);
				tcd.setGridDayNumber(0);
				isProdStartWeekApplied = true;
			}
		}

		int startIndex = 0;
		// if producer start of week not applied. Determine start of week
		if (!isProdStartWeekApplied && tch.getDayOverride() == 0) {
			if (determineStartOfWeek(tch, htgDetails, firstDataEntryDay) == 1) {
				startIndex = firstDataEntryDay;
			};
		} else if (tch.getDayOverride() != 0 && htgDetails.getIsSundayDay7() == 0) {
			tcd.setGridConsecutiveDay(tch.getDayOverride() - 1);
			tcd.setGridDayNumber(tch.getDayOverride() - 1);
			startIndex = firstDataEntryDay;
		}

		dayNumber = tcd.getGridDayNumber();
		consecutiveDayNumber = tcd.getGridConsecutiveDay();
		
		// Iterate all day data, determine day numbering
		htgDetails.setIsPreviousDayIdle(0);
		
		int numPrevIdleDays = 0;
		for (int i = startIndex; i < timecardDayCount; i++) {

			tcd = timecardDayList.get(i);
			tcd.setGridIndex(i);
			c.setTime(DateUtil.parseDate(tcd.getGridDate()));
			CrewTimecardDayDto prvTcd = null;
			Boolean isIdleDay = false;
			
			if (i > 0) {
				prvTcd = timecardDayList.get(i - 1);
			}
			
			if(tcd.getTimeIn().compareTo(BigDecimal.ZERO) == 0 && tcd.getTimeOut().compareTo(BigDecimal.ZERO) == 0
					&& TC_STATUS_TRAVEL.equals(tcd.getWorkStatus()) && "NON".equals(tcd.getUnionId())){
					tch.getMessageList().add(new MessageDto(0, "You must enter in/out times for "+new SimpleDateFormat("EEE, MM/dd/yyyy").format(DateUtil.parseDate(tcd.getGridDate()))));
					tch.setIsSucces(0);
			}	
			
			if (dayNumber > 7 || (producerStartOfWeekDayNumber != null && producerStartOfWeekDayNumber == c.get(Calendar.DAY_OF_WEEK))) {
				dayNumber = 0;
				consecutiveDayNumber = 0;
				
				htgDetails.setPreviousWeekHours(BigDecimal.ZERO);
				htgDetails.setPrevious1xWeekHours(BigDecimal.ZERO);
				htgDetails.setPrevious1xWeekWorkHours(BigDecimal.ZERO);
				htgDetails.setPreviousWeekWorkHours(BigDecimal.ZERO);
				
				if (producerStartOfWeekDayNumber != null && producerStartOfWeekDayNumber == c.get(Calendar.DAY_OF_WEEK)
						&& (i == 0 || i == numPrevIdleDays)) {
					htgDetails.setHasPriorTcHours(0);
				}
			}
			
			if (StringUtils.isBlank(tcd.getWorkStatus()) || TC_STATUS_IDLE.equalsIgnoreCase(tcd.getWorkStatus())) {
				numPrevIdleDays++;
				isIdleDay = true;
			}
			
			if (isIdleDay && tcd.getGridDayNumber() == 0 
					&& ((tch.getDayOverride() != 0 && ((tch.getDayOverride() + tcd.getGridIndex()) - (firstDataEntryDay + 1)) == 7) 
							|| (tch.getDayOverride() != 0 && tcd.getGridIndex() - (firstDataEntryDay + 1) == 7) 
							|| dayNumber == 7)) {
				dayNumber = dayNumber -1;
			}
			
			int tempDayNumber = dayNumber;
			if (prvTcd != null && prvTcd.getGridDayNumber() == 0
					&& ((TC_STATUS_TRAVEL.equalsIgnoreCase(prvTcd.getWorkStatus())
							&& TC_STATUS_IDLE.equalsIgnoreCase(tcd.getWorkStatus()))
							|| (TC_STATUS_IDLE.equalsIgnoreCase(prvTcd.getWorkStatus())
									&& TC_STATUS_TRAVEL.equalsIgnoreCase(tcd.getWorkStatus())))) {
				tempDayNumber = tempDayNumber - 1;
			}

			HtgCdRule cdRule = getCdRule(tch, htgDetails, tcd, i, consecutiveDayNumber + 1, dayNumber + 1, firstDataEntryDay, false, tcd.getGridDate());
			htgDetails.getCdRules().put(tcd.getGridDate(), cdRule);

			tcd.setPensionHours(cdRule.getPensionHours());
			if (StringUtils.isNotBlank(tcd.getWorkStatus()) && TC_STATUS_WORK.equalsIgnoreCase(tcd.getWorkStatus())) {

				// If work always increase the consecutive day and work day numbers
				consecutiveDayNumber++;
				dayNumber++;
				
				if (dayNumber > 7 || dayNumber == 0) {
					dayNumber = 1;
					consecutiveDayNumber = 1;
				}
				if (htgDetails.getIsSundayDay7() == 0) {
					tcd.setGridDayNumber(dayNumber);
					tcd.setGridConsecutiveDay(consecutiveDayNumber);
				}
				htgDetails.setIsPreviousDayIdle(0);
				htgDetails.setConsecutiveIdleDays(0);
				
				if (cdRule.getIsWork() == 1) {
					cdRule.setIsIncludeDayInWeeklyGuar(1);
				}
			} else {
				// If there is no work status, check for CD rule whether to
				// count towards work, consecutive or idle days
				// getConsecutiveDayRuleDetails(tch, htgDetails,
				// firstDataEntryDay, consecutiveDayNumber, dayNumber, i);

				// If not work check whether CD rule exists
				if (cdRule.getIsWork() == 1) {
					consecutiveDayNumber++;
					dayNumber++;
					cdRule.setIsIncludeDayInWeeklyGuar(1);
				} else if (cdRule != null && cdRule.getCdRuleId() > 0 && StringUtils.isNotBlank(tcd.getWorkStatus()) 
						&& !(TC_STATUS_DOWN.equalsIgnoreCase(tcd.getWorkStatus()) || TC_STATUS_IDLE.equalsIgnoreCase(tcd.getWorkStatus()))) {
					
					
					htgDetails.setIsPreviousDayIdle(0);
					
					if (cdRule.getIsCountsToConsec() == 1) {
						consecutiveDayNumber++;
					}

					if (cdRule.getIsCountsToWorkWeek() == 1) {
						dayNumber++;
					}
					
					if (dayNumber > 7) {
						dayNumber = 0;
						consecutiveDayNumber = 0;
						if (cdRule.getIsCountsToConsec() == 1) {
							consecutiveDayNumber++;
						}

						if (cdRule.getIsCountsToWorkWeek() == 1) {
							dayNumber++;
						}
					}
					if (htgDetails.getIsSundayDay7() == 0) {
						tcd.setGridConsecutiveDay(consecutiveDayNumber);
						tcd.setGridDayNumber(dayNumber);
					}
					
					if (cdRule.getIsCountsToConsecIdle() == 1) {
						htgDetails.setConsecutiveIdleDays(htgDetails.getConsecutiveIdleDays() + 1);
					} else {
						htgDetails.setConsecutiveIdleDays(0);
					}
				} else {
					// If work always increase the consecutive day and work day numbers
					if (firstDataEntryDay != i || cdRule.getCdRuleId() > 0) {
						if (cdRule.getIsCountsToConsec() == 1) {
							consecutiveDayNumber++;
						}
	
						if (cdRule.getIsCountsToWorkWeek() == 1) {
							dayNumber++;
						}
	
						if (cdRule.getIsCountsToConsecIdle() == 1) {
							htgDetails.setConsecutiveIdleDays(htgDetails.getConsecutiveIdleDays() + 1);
						}
	
						if (dayNumber > 7) {
							dayNumber = 1;
							consecutiveDayNumber = 0;
							
							if (cdRule.getIsCountsToConsec() == 1) {
								consecutiveDayNumber++;
							}
							htgDetails.setConsecutiveIdleDays(0);
						}

						if (StringUtils.isNotBlank(tcd.getWorkStatus()) && htgDetails.getIsSundayDay7() == 0) {
							tcd.setGridConsecutiveDay(consecutiveDayNumber);
							tcd.setGridDayNumber(dayNumber);
						}
						// If Down/Idle and contract has set up to break work week for
						// any Idle days or CD rule has set up to break week for 2 idle
						// days
						if (firstDataEntryDay != i) {
							if ((StringUtils.isBlank(tcd.getWorkStatus()) || TC_STATUS_DOWN.equalsIgnoreCase(tcd.getWorkStatus()) || TC_STATUS_IDLE.equalsIgnoreCase(tcd.getWorkStatus())) 
									&& (htgDetails.getIsOneIdleDayBreakWeek() == 1 || (htgDetails.getConsecutiveIdleDays() >= 2 && htgDetails.getIsPreviousDayIdle() == 1 && cdRule.getIsAnyIdleDayBreakWeek() == 1))) {
								consecutiveDayNumber = 0;
								dayNumber = 0;
							}
						}
					}
	
					// If previous day idle, reset counter
					if (htgDetails.getConsecutiveIdleDays() >= 2 || htgDetails.getIsPreviousDayIdle() == 1) {
						consecutiveDayNumber = 0;
						dayNumber = 0;
						htgDetails.setConsecutiveIdleDays(1);
					}
					
					if (StringUtils.isBlank(tcd.getWorkStatus()) || TC_STATUS_IDLE.equalsIgnoreCase(tcd.getWorkStatus()) && cdRule.getIsCountsToConsecIdle() == 1) {
						htgDetails.setIsPreviousDayIdle(1);	
					}
					
				}
			}

			// tcd.setGridDayOfWeek(tcd.getGridConsecutiveDay());
			if (TC_STATUS_WORK.equalsIgnoreCase(tcd.getWorkStatus()) || TC_STATUS_HOA.equalsIgnoreCase(tcd.getWorkStatus())) {
				htgDetails.setNumberOfDaysWorked(htgDetails.getNumberOfDaysWorked() + 1);
			}
			
			if (TC_STATUS_TRAVEL.equalsIgnoreCase(tcd.getWorkStatus()) && cdRule.getIsIncludeInWeeklyOt() == 1) {
				tcd.setIsWorkTotalIncludeTravel(1);
			}
		}
		
		// Check for scale rate validation

		if (tch.getIsSucces() == 0) {
			return;
		}
		
		int lastWorkingDay = 0;
		// Iterate each day and get rule associated
		for (int i = 0; i < timecardDayCount; i++) {
			tcd = timecardDayList.get(i);
			tcd.setRvHours(BigDecimal.ZERO);
			HtgCdRule cdRule = htgDetails.getCdRules().get(tcd.getGridDate());
			// TODO: Please revisit # 6734 - 6861
			// Non-Blank Work Status or Hours entered
			if (StringUtils.isNotBlank(tcd.getWorkStatus()) || tcd.getTimeIn().compareTo(BigDecimal.ZERO) > 0 || tcd.getTimeOut().compareTo(BigDecimal.ZERO) > 0) {
				// Get previous time card gross id;
				lastWorkingDay = i;
			}

			// Only process if some form of time to calculate, e.g. Work,
			// Holiday, Travel, Idle, or entered hours (work)
			if (StringUtils.isNotBlank(tcd.getWorkStatus()) || tcd.getTimeIn().compareTo(BigDecimal.ZERO) > 0
					|| tcd.getTimeOut().compareTo(BigDecimal.ZERO) > 0
					|| (tcd.getIsHoliday() == 1 && cdRule != null && STR_NONE.equalsIgnoreCase(cdRule.getPayCode()))) {

				if (tcd.getWorkStatus() == null) {
					tcd.setWorkStatus(ApplicationConstants.EMPTY_STRING);
					tcd.setWorkStatusDescription(ApplicationConstants.EMPTY_STRING);
				}
				//Load state minimum call hours
				tcd.setStateMinimumCallHours(getStateMinCallHours(tch.getUnionLocalId(),
						Optional.ofNullable(tcd.getLocationId()).orElse(tch.getLocationId()),
						Optional.ofNullable(tcd.getWorkState()).filter(workState -> !workState.equals("")).orElse(tch.getWorkState()), tcd.getGridDate()));
				tch.setStateMinCallHours(tcd.getStateMinimumCallHours());
				// Load minimum Call set up
				getMinCallHours(tch, htgDetails, tcd);

				// Load MP rule
				htgDetails.getMpRules().put(tcd.getGridDate(), loadMpRuleDetails(tch, htgDetails, tcd));

				// Load NP rule
				if ((TC_STATUS_WORK.equalsIgnoreCase(tcd.getWorkStatus())
						|| TC_STATUS_HOA.equalsIgnoreCase(tcd.getWorkStatus()))
						&& (tcd.getTimeIn().compareTo(BigDecimal.ZERO) > 0
								|| tcd.getTimeOut().compareTo(BigDecimal.ZERO) > 0)) {
					
					htgDetails.getNpRules().put(tcd.getGridDate(), loadNpRuleDetails(tch, htgDetails, tcd));
				}

				// Load OT Rule
				HtgOtRule otRule = loadOtRule(tch, htgDetails, tcd);
				
				if (tch.getIsSucces() == 0) {
					return;
				}
				
				if (otRule == null) {
					tch.setIsSucces(0);
					tch.getMessageList().add(new MessageDto(1, "Overtime rule is not set up. Please contact system support"));
					return;
				}
				htgDetails.getOtRules().put(tcd.getGridDate(), otRule);

				HtgCodRule codRule = null;
				// Load COD Rule - only when there is time entered
				if (tcd.getTimeOut().compareTo(BigDecimal.ZERO) > 0 ) {
					
					codRule = loadCodRuleDetails(tch, htgDetails, tcd, otRule, true, i);
					htgDetails.getCodRules().put(tcd.getGridDate(), codRule);

					// Load COD Rule for next day if time card is not One Day SAG
					if (!tch.getTimecardTypeId().equals(1) && htgDetails.getTimecardTypeId() != 1 && i < 6) {
						HtgCodRule codNextDayRule = loadCodRuleDetails(tch, htgDetails, timecardDayList.get(i + 1), otRule, false, i + 1);
						htgDetails.getCodNextDayRules().put(tcd.getGridDate(), codNextDayRule);
						
						if (codNextDayRule != null && codRule == null) {
							codRule = codNextDayRule;
						}
					}
				}
				
				// Logic for Pay additional Day from COD Rule setup
				if (codRule != null && "PayAddlDay".equals(codRule.getProcessOption()) 
						&& i < 6 
						&& !TC_STATUS_WORK.equalsIgnoreCase(timecardDayList.get(i + 1).getWorkStatus())
						&& codRule.getIsChangeOut() == 1 
						&& codRule.getOutTimeOfDay().compareTo(tcd.getTimeOut()) < 0
						&& (StringUtils.isBlank(codRule.getElapsedHoursCondition()) 
							|| ("MX".equalsIgnoreCase(codRule.getElapsedHoursCondition()) && (codRule.getElapsedHours().compareTo(BigDecimal.ZERO) == 0 
																|| codRule.getElapsedHours().compareTo(codRule.getOutTimeOfDay().subtract(tcd.getTimeIn())) > 0))
							|| ("MN".equalsIgnoreCase(codRule.getElapsedHoursCondition()) && (codRule.getElapsedHours().compareTo(BigDecimal.ZERO) == 0 
													|| codRule.getElapsedHours().compareTo(codRule.getOutTimeOfDay().subtract(tcd.getTimeIn())) <= 0)))) {
					
					tcd.setIsCodRuleChangeStartDay(1);
					
					CrewTimecardDayDto nextDay = timecardDayList.get(i + 1);
					nextDay.setWorkStatus(TC_STATUS_WORK);
					nextDay.setWorkStatusDescription(TC_STATUS_WORK);
					nextDay.setGridDayNumber(tcd.getGridDayNumber() + 1);
					nextDay.setIsCodRuleChangeDay(1);
					nextDay.setTimecardGrossList(new ArrayList<TimecardGrossDto>());
					
					// Load CD Rule 
					htgDetails.getCdRules().put(nextDay.getGridDate(), getCdRule(tch, htgDetails, nextDay, i, tcd.getGridConsecutiveDay() + 1, tcd.getGridDayNumber() + 1, firstDataEntryDay, false, nextDay.getGridDate()));
				}
				

				// Check for Pay PROD Fee
				if (htgDetails.getIsPayProdFee() == 1) {
					checkForProdFee(tch, htgDetails, tcd);
				} else {
					tcd.setIsPayProdFee(0);
				}

				// Load OT rule for CD set up
				if (cdRule != null 
						&& !cdRule.getRuleName().equals("Work Default - GUAR / Neg / Pension - PAID")
						&& (cdRule.getPayCode().equals(PAY_CODE_GUAR)
							|| cdRule.getPayCode().equals(PAY_CODE_MCALL)
							|| cdRule.getPayCode().equals(PAY_CODE_FLATG)
							|| cdRule.getPayCode().equals(PAY_CODE_HALF)
							|| cdRule.getPayCode().equals(PAY_CODE_WORKG))) {
					HtgOtRule tempOtRule = htgCalculationDao.getOtRuleByRuleForDay1to5(otRule.getOtRuleHeaderId());
					tempOtRule.setOtRuleMultiplierDetailList(htgCalculationDao.getOtRuleMultiplierByDayTypeCode(otRule.getOtRuleHeaderId(), "5"));
					htgDetails.getOtRuleByCd().put(tcd.getGridDate(), tempOtRule);
				}
				
				
				//Load SOH Rule
				HtgSohRule sohRule = loadSohRule(tch, htgDetails, tcd);
								
				if (sohRule != null) {
					htgDetails.getSohRules().put(tcd.getGridDate(), sohRule);
				}
			}

			if (RATE_UNIT_WEEK.equals(tch.getRateUnit())) {
				// Bumps for Weekly pay has to be "averaged" across week
				for (CrewTimecardDayDto crewTimecardDayDto : timecardDayList) {
					weeklyBumpGross = weeklyBumpGross.add(crewTimecardDayDto.getBump());
				}
			}
		}

		BigDecimal hours = tch.getGuaranteeHours();

		if (hours.compareTo(BigDecimal.ZERO) == 0) {
			// Assume 40 hours per week
			hours = HOURS_40;
		}

		if (weeklyBumpGross.compareTo(BigDecimal.ZERO) != 0) {
			htgDetails.setHourlyBumpRate(weeklyBumpGross.divide(hours, 6, RoundingMode.HALF_UP));
		} else {
			htgDetails.setHourlyBumpRate(BigDecimal.ZERO);
		}

		// Need to Pro-rate Weekly Guarantee and "1.5X After" hours
		// TODO: 7154
		HtgTimecardHeaderDto HtgTimecardHeaderDto = startHtgService(tch, htgDetails,htgLog);
		
		
		
		if (htgDetails.getHasPriorTcHours() == 1) {
			tch.getMessageList().add(new MessageDto(0, "Counted hours from prior timecard(s)"));
		}
		
		if (htgDetails.getIsOnCallIndicator() == 0 || htgDetails.getIsOnCallPaySameAsNonExempt() == 1 || htgDetails.getIsOnCallPayRv() == 1) {
			// Check for Rest violation rule
			for (int i = 0; i < timecardDayCount; i++) {
				tcd = tch.getTimecardDayList().get(i);
				
				tcd.setTotalGross(tcd.getTotalGross().setScale(2, RoundingMode.HALF_UP));

				
				if (tcd.getTimeOut().compareTo(BigDecimal.ZERO) != 0
						&& (TC_STATUS_HOA.equalsIgnoreCase(tcd.getWorkStatus())
								|| TC_STATUS_WORK.equalsIgnoreCase(tcd.getWorkStatus()))) {
						//&& tcd.getForceAlreadyProcessed() == 0
					checkForRestViolations(htgDetails, tch, tcd, i);
				}

				// Insert RV gross to TCG
				if (tcd.getRvCalculatedGross().compareTo(BigDecimal.ZERO) != 0) {
					TimecardGrossDto tcg = new TimecardGrossDto();
					tcg.setPayTypeCode("RESTV");
					tcg.setPensionHours(BigDecimal.ZERO);
					
					tcg.setGross(tcd.getRvCalculatedGross());

					if (tcd.getRvCalculatedHours().compareTo(BigDecimal.ZERO) != 0) {
						tcg.setHours(tcd.getRvCalculatedHours());
						if(htgDetails.isWeeklyBandApplied()) {
							tcg.setCalcPayRate(tcd.getRvCalculatedGross().divide(tcd.getRvCalculatedHours(), 6, RoundingMode.HALF_UP).divide(multiplier, 2, RoundingMode.HALF_UP));
						} else {
							tcg.setCalcPayRate(tcd.getRvCalculatedGross().divide(tcd.getRvCalculatedHours(), 6, RoundingMode.HALF_UP));
						}
					} else {
						tcg.setHours(BigDecimal.ONE);
						tcg.setCalcPayRate(tcd.getRvCalculatedGross());
					}

					tcg.setHourlyPayRate(tcg.getCalcPayRate());
					if(htgDetails.isWeeklyBandApplied()) {
						tcg.setMultiplier(new BigDecimal(100).multiply(multiplier));
					} else {
						tcg.setMultiplier(new BigDecimal(100));
					}
					tcg.setMp1Units(0);
					tcg.setMp2Units(0);
					tcg.setIsActualWork(0);
					tcg.setActualWorkHours(BigDecimal.ZERO);
					tcd.getTimecardGrossList().add(tcg);
				}
			}
		}

		// Check for weekly gaurantee
		if (tch.getIsAllowPartialWorkWeek() == 0 && RATE_UNIT_WEEK.equalsIgnoreCase(tch.getRateUnit()) 
				&& tch.getNegotiationRate().compareTo(htgDetails.getTotalWeeklyGaurGross()) > 0) {
			TimecardGrossDto tcg = new TimecardGrossDto();
			
			CrewTimecardDayDto lastTcd = timecardDayList.get(lastWorkingDay);
			tcg.setPayTypeCode("REG+");
			
			tcg.setGross(tch.getNegotiationRate().subtract(htgDetails.getTotalWeeklyGaurGross()));
			tcg.setHours(tch.getGuaranteeHours().subtract(htgDetails.getTotalWeeklyGaurHours()));
			tcg.setPensionHours(tcg.getHours());
			tcg.setHourlyPayRate(lastTcd.getHourlyPayRate());
			tcg.setMultiplier(new BigDecimal(100));
			tcg.setMp1Units(0);
			tcg.setMp2Units(0);
			tcg.setIsActualWork(0);
			tcg.setActualWorkHours(BigDecimal.ZERO);
			
			htgDetails.setIsPaidFullWeek(1);
			
			if (!(lastTcd.getTimecardGrossList() ==  null)){
			lastTcd.getTimecardGrossList().add(tcg);
			}
			
		}

		// distribute gross by client mapping
		
		// update weekly total
		
		// check rounding
		
		// Check for overlapping time cards.
	}catch(Exception e) 
		{
		TcHtgLog logHtgE=new TcHtgLog();
		String ssnE=CommonUtil.nullCheck(tch.getSsn());
		if(!"".equals(ssnE)) {
		logHtgE.setLast4Ssn(CommonUtil.nullCheck(tch.getSsn().substring(tch.getSsn().length()-4,tch.getSsn().length())));
				}
		logHtgE.setBatchId(tch.getBatchId());
		logHtgE.setFirstName(CommonUtil.nullCheck(tch.getFirstName()));
		logHtgE.setHeaderId(tch.getTimecardHeaderId());
		logHtgE.setLastName(CommonUtil.nullCheck(tch.getLastName()));
		logHtgE.setMessage("processNonExemptTimecard Ends With EXception-"+ExceptionUtils.getStackTrace(e));
		logHtgE.setCreatedBy(Long.valueOf(tch.getUpdateUser()));
		logHtg.setStep(methodName+"-End");
		logHtgE.setCreatedOn(new Date());
		htgLog.put(logHtgE.getStep(),logHtgE);
		throw e;
		}
		
	}
	
	private HtgTimecardHeaderDto startHtgService(CrewTimecardHeaderDto originalTch, CrewTimeCardHtgDetails htgDetails,Map<String,TcHtgLog> htgLog) {
		String methodName=new Throwable().getStackTrace()[0].getMethodName();
		TcHtgLog logHtgD=new TcHtgLog();
		Long headerId=originalTch.getTimecardHeaderId();
		String ssn=CommonUtil.nullCheck(originalTch.getSsn());
		logHtgD.setBatchId(originalTch.getBatchId());
		logHtgD.setFirstName(CommonUtil.nullCheck(originalTch.getFirstName()));
		logHtgD.setHeaderId(headerId);
		if(!"".equalsIgnoreCase(CommonUtil.nullCheck(ssn))) {
			logHtgD.setLast4Ssn(CommonUtil.nullCheck(ssn.substring(ssn.length() - 4, ssn.length())));
		}
		logHtgD.setLastName(CommonUtil.nullCheck(originalTch.getLastName()));
		logHtgD.setMessage("startHtgService starts");
		logHtgD.setCreatedBy(Long.valueOf(originalTch.getUpdateUser()));
		logHtgD.setStep(methodName+"-"+headerId+"-starts");
		logHtgD.setCreatedOn(new Date());
		htgLog.put(logHtgD.getStep(),logHtgD);
		HtgTimecardHeaderDto tch  = new HtgTimecardHeaderDto();
		
		int timecardDayCount = 0;
		
		if (originalTch.getTimecardTypeId().equals(1) || htgDetails.getTimecardTypeId() == 1) {
			timecardDayCount = originalTch.getTimecardDayList().size();
		} else {
			timecardDayCount = 7;
		}
		
		try {
			
			// copy original time card details to htg time cards for calculation
			
			tch.setTimecardHeaderId(originalTch.getTimecardHeaderId());
			tch.setContractUnionScheduleOccupationId(originalTch.getContractUnionScheduleOccupationId());
			tch.setRateUnit(originalTch.getRateUnit());
			tch.setGuaranteeDays(originalTch.getGuaranteeDays());
			tch.setGuaranteeHours(originalTch.getGuaranteeHours());
			tch.setMinCallHours(originalTch.getMinCallHours());
			tch.setStateMinCallHours(originalTch.getStateMinCallHours());
			tch.setTimecardType(originalTch.getTimecardType());
			tch.setScaleRate(originalTch.getScaleRate());
			tch.setScaleOtRate(originalTch.getScaleOtRate());
			tch.setHourlyScaleRate(originalTch.getHourlyScaleRate());
			tch.setScaleRate(originalTch.getScaleRate());
			tch.setIsPayPremiumOt(originalTch.getIsPayPremiumOt());
			if (originalTch.getProjectEmployeeId() != null) {
				tch.setProjectEmployeeId(originalTch.getProjectEmployeeId());
			}
			tch.setHourlyOTRate(originalTch.getHourlyOTRate());
			tch.setPayRate(originalTch.getPayRate());
			tch.setNegotiationRate(originalTch.getNegotiationRate());
			tch.setScaleRateUnit(originalTch.getScaleRateUnit());
			tch.setIsClientUser(originalTch.getIsClientUser());
			
			for (CrewTimecardDayDto crewTimecardDayDto : originalTch.getTimecardDayList()) {
				HtgTimecardDayDto htgTcd = new HtgTimecardDayDto();
				BeanUtilsBean.getInstance().getConvertUtils().register(false, false, 0);
				BeanUtils.copyProperties(htgTcd, crewTimecardDayDto);
				
				tch.setProdFeeCap(originalTch.getProdFeeCap());
				tch.setProdFeeUnits(originalTch.getProdFeeUnits());
				if ("DISTANT".equalsIgnoreCase(crewTimecardDayDto.getWorkZone())) {
					htgTcd.setProdFee(crewTimecardDayDto.getDistantProdFee());
					tch.setProdFeeCap(originalTch.getDistantProdFeeCap());
				}
				
				if (crewTimecardDayDto.getIsCodRuleChangeStartDay() == 1) {
					htgTcd.setTimeIn(BigDecimal.ZERO);
					htgTcd.setTimeOut(BigDecimal.ZERO);
				}
				tch.getTimecardDayList().add(htgTcd);
			}
			
			tch.setHourlyPayRate(BigDecimal.ZERO);
			
			tch.setIsSucces(1);
			
			List<HtgTimecardDayDto> timecardDayList = tch.getTimecardDayList();
					
			// Start of Weekly Calculation - "For" Loop
			for (int i = 0; i < timecardDayCount; i++) {
				HtgTimecardDayDto tcd = timecardDayList.get(i);
				if (tcd != null) {
					String gridDate = tcd.getGridDate();
					if (htgDetails != null) {
						HtgCdRule cdRule = htgDetails.getCdRules().get(gridDate);
						// reset weekly hours
						if (tcd.getGridDayNumber() == 1) {
							htgDetails.setPrevious1xWeekHours(BigDecimal.ZERO);
							htgDetails.setPreviousWeekHours(BigDecimal.ZERO);
							htgDetails.setPrevious1xWeekWorkHours(BigDecimal.ZERO);
							htgDetails.setPreviousWeekWorkHours(BigDecimal.ZERO);
						}

						if ((StringUtils.isNotBlank(tcd.getWorkStatus()) || tcd.getTimeIn().compareTo(BigDecimal.ZERO) > 0 || tcd.getTimeOut().compareTo(BigDecimal.ZERO) > 0)
								&& cdRule != null && StringUtils.isNotBlank(cdRule.getPayCode())) {

							if (!STR_NONE.equalsIgnoreCase(cdRule.getPayCode())) {
								HtgOtRule otRule = htgDetails.getOtRules().get(gridDate);

								// check for partial work week
								if (htgDetails.getIsAllowPartialWeek() == 1 && "CREW2".equalsIgnoreCase(tch.getTimecardType()) && RATE_UNIT_WEEK.equals(tch.getRateUnit())) {
									// Temporarily alter Weekly Rate
									if (otRule.getShortWeekProrationPercent().compareTo(BigDecimal.ZERO) > 0) {
										// Not entered as a percentage
										otRule.setShortWeekProrationPercent(otRule.getShortWeekProrationPercent().divide(NUMBER_100, 4, RoundingMode.HALF_UP));
									}

									if (tcd.getPayRate().compareTo(BigDecimal.ZERO) != 0) {
										tcd.setPayRate(tcd.getPayRate().add(tcd.getPayRate().multiply(otRule.getShortWeekProrationPercent())));
										tcd.setHourlyPayRate(tcd.getHourlyPayRate().add(tcd.getHourlyPayRate().multiply(otRule.getShortWeekProrationPercent())));
										tch.setHourlyPayRate(tch.getHourlyPayRate().add(tch.getHourlyPayRate().multiply(otRule.getShortWeekProrationPercent())));
									} else {
										tch.setNegotiationRate(tch.getNegotiationRate().add(tch.getNegotiationRate().multiply(otRule.getShortWeekProrationPercent())));
										tch.setHourlyPayRate(tch.getHourlyPayRate().add(tch.getHourlyPayRate().multiply(otRule.getShortWeekProrationPercent())));
									}
								}

								if (!TC_TYPE_VENUE.equalsIgnoreCase(tch.getTimecardType())
										&& (!TC_TYPE_7DAY_SAG.equalsIgnoreCase(tch.getTimecardType())
										|| (otRule.getWeekOtAfter().compareTo(BigDecimal.ZERO) != 0
										&& otRule.getWeekOtAfter().compareTo(NUMBER_99) != 0
										&& otRule.getWeekOtAfter().compareTo(NUMBER_999) != 0))) {
									// Reset hourly accumulators when week re-starts i.e.
									// Day 1
									if (tcd.getGridConsecutiveDay() == 1 && i > 0 && (timecardDayList.get(i - 1).getGridConsecutiveDay() != 1 || tcd.getGridConsecutiveDay() < timecardDayList.get(i - 1).getGridConsecutiveDay())) {
										htgDetails.setTotalOneXHours(BigDecimal.ZERO);
										htgDetails.setTotalActualHours(BigDecimal.ZERO);
									}
								}

								htgDetails.setWorkWeekHours(otRule.getWeekOtAfter());

								if (otRule.getWorkTotalDaysToCount().equalsIgnoreCase(ALL)) {
									htgDetails.setDaysInWeek(7);
								} else if (otRule.getWorkTotalDaysToCount().equalsIgnoreCase(ALL_WORKING_DAY)) {
									// override "days in week" = minimum of either 1) week
									// hours / day hours or 2) actual worked days
									// days in week x guaranteed daily hours e.g. 4 x 8

									// Already counted the work days
									if (tch.getGuaranteeDays() > 0 && tch.getGuaranteeDays() < htgDetails.getNumberOfDaysWorked()) {
										htgDetails.setDaysInWeek(htgDetails.getNumberOfDaysWorked());
										tch.setGuaranteeDays(htgDetails.getNumberOfDaysWorked());
										htgDetails.setWorkWeekHours(tch.getGuaranteeHours().divide(new BigDecimal(tch.getGuaranteeDays()), 2, RoundingMode.HALF_UP).multiply(new BigDecimal(htgDetails.getNumberOfDaysWorked())));

										tch.setNegotiationRate(tch.getNegotiationRate().multiply(new BigDecimal(htgDetails.getNumberOfDaysWorked())).divide(new BigDecimal(tch.getGuaranteeDays()), 2, RoundingMode.HALF_UP));

										tch.setGuaranteeHours(htgDetails.getWorkWeekHours());
									} else if (tch.getGuaranteeHours().compareTo(HtgConstants.HOURS_24) == 0) {
										tch.setGuaranteeDays(3);
									} else if (tch.getGuaranteeHours().compareTo(new BigDecimal("32")) == 0) {
										tch.setGuaranteeDays(4);
									} else {
										tch.setGuaranteeDays(5);
									}
								} else if (otRule.getWorkTotalDaysToCount().equalsIgnoreCase("DY1-6")) {
									if (originalTch.getGuaranteeDays() > 0) {
										tch.setGuaranteeDays(originalTch.getGuaranteeDays());
									} else {
										tch.setGuaranteeDays(6);
									}

								} else {
									if (tch.getGuaranteeHours().compareTo(HtgConstants.HOURS_24) == 0) {
										tch.setGuaranteeDays(3);
									} else {
										tch.setGuaranteeDays(5);
									}
								}

								if (i > 0 && tcd.getHourlyPayRate().compareTo(BigDecimal.ZERO) != 0
										&& (htgDetails.getIsNonUnion() == 1 || originalTch.getUnionId().startsWith("NON")) || originalTch.getUnionId().startsWith("Non")
										&& !htgDetails.getOtRules().get(gridDate).getRuleName().equals(htgDetails.getOtRules().get(gridDate).getRuleName())) {
									// Always reset Rate for Non Unions when OT Rule has
									// changed - 7/19/13
									tch.setHourlyPayRate(BigDecimal.ZERO);
								}

								if (tch.getHourlyPayRate().compareTo(BigDecimal.ZERO) == 0) {
									// Set Hourly Pay Rate for Week based on Days 1 - 5 Grid

									HtgOtRule tempOtRule = otRule;

									if (htgDetails.getOtRuleByCd().get(tcd.getGridDate()) != null) {
										tempOtRule = htgDetails.getOtRuleByCd().get(tcd.getGridDate());
									}

									// Set Hourly Pay Rate for Week based on Days 1 - 5 Grid
									calculateHourlyPayRateForWeek(originalTch, tch, htgDetails, tcd, tempOtRule, cdRule, i);
								}
								//calculateHourlyPayRateForDay(tch, htgDetails, tcd, otRule, cdRule, i);
								htgService.applyHtgRules(tch, tcd, htgDetails, otRule, htgDetails.getMpRules().get(gridDate), htgDetails.getNpRules().get(gridDate), htgDetails.getCodRules().get(gridDate), i, htgLog);

								if (originalTch.getTimecardTypeId() != null && originalTch.getTimecardTypeId().equals(1) && !tch.getTimecardDayList().isEmpty()) {
									List<TimecardGrossDto> grossList = tch.getTimecardDayList().get(0).getTimecardGrossList();
									if (grossList != null && !grossList.isEmpty()) {
										originalTch.getTimecardDayList().get(0).setTimecardGrossList(grossList);
									}
								} else {
									/*if ((i < 6 && tcd.getGridConsecutiveDay() > tch.getTimecardDayList().get(i + 1).getGridConsecutiveDay())
											|| (!TC_STATUS_WORK.equalsIgnoreCase(tcd.getWorkStatus()) && !TC_STATUS_HOA.equalsIgnoreCase(tcd.getWorkStatus()))) {

										tch.setHourlyPayRate(BigDecimal.ZERO);
									}*/
									tch.setHourlyPayRate(BigDecimal.ZERO);
								}

							} else {
								tcd.setTimecardGrossList(new ArrayList<TimecardGrossDto>());
								TimecardGrossDto tcg = new TimecardGrossDto();

								tcg.setPayTypeCode(TC_STATUS_IDLE);
								tcg.setMp1Units(0);
								tcg.setMp2Units(0);
								tcg.setHours(BigDecimal.ZERO);
								tcg.setActualWorkHours(BigDecimal.ZERO);
								tcg.setMultiplier(new BigDecimal(100));
								tcg.setCalcPayRate(tcd.getHourlyPayRate());
								tcg.setGross(BigDecimal.ZERO);

								tcg.setHourlyPayRate(tcd.getHourlyPayRate());

								if ("PAID".equalsIgnoreCase(cdRule.getPensionCode())) {
									tcg.setPensionHours(tcg.getHours());
								} else if (PAY_CODE_HALF.equalsIgnoreCase(cdRule.getPensionCode())) {
									tcg.setHours(tcg.getHours().divide(NUMBER_2, 2, RoundingMode.HALF_UP));
									tcg.setPensionHours(tcg.getHours());
								} else if ("FLAT".equalsIgnoreCase(cdRule.getPensionCode())) {
									tcg.setPensionHours(cdRule.getPensionHours());
								}
								tcd.getTimecardGrossList().add(tcg);
							}
						}


						// SOH rule apply
						HtgSohRule htgSohRule = htgDetails.getSohRules().get(gridDate);
						if ((StringUtils.isNotBlank(tcd.getWorkStatus()) || tcd.getTimeIn().compareTo(BigDecimal.ZERO) > 0 || tcd.getTimeOut().compareTo(BigDecimal.ZERO) > 0)
								&& htgSohRule != null) {
							boolean isSOHApplied = false;
							BigDecimal totalElapsedHours = tcd.getTimeOut().subtract(tcd.getTimeIn());

							if (htgSohRule.getElapsedHours() == null) {
								htgSohRule.setElapsedHours(BigDecimal.ZERO);
							}
							if (totalElapsedHours.compareTo(BigDecimal.ZERO) == 0) {
								totalElapsedHours = tcd.getGuaranteeHours();
							}


							if (totalElapsedHours.doubleValue() > htgSohRule.getElapsedHours().doubleValue()) {
								//Removing meal
								BigDecimal totalWorkedHours = totalElapsedHours.subtract(tcd.getMeal1TimeIn().subtract(tcd.getMeal1TimeOut())).subtract(tcd.getMeal2TimeIn().subtract(tcd.getMeal2TimeOut()));

								TimecardGrossDto tcg = new TimecardGrossDto();
								// Formula  : (totalWorkedHours + 1 ) * minimumwage
								BigDecimal calculatedPay = (totalWorkedHours.add(BigDecimal.ONE)).multiply(htgSohRule.getMinimumWage());
								// actualPay = total hours * multiplier * hourly pay rate

								BigDecimal actualPay = BigDecimal.ZERO;
								if (tcd.getTimecardGrossList() != null) {
									for (TimecardGrossDto timecardGrossDto : tcd.getTimecardGrossList()) {
										actualPay = actualPay.add(timecardGrossDto.getGross());
									}
								}

								if (actualPay.compareTo(BigDecimal.ZERO) <= 0) {
									actualPay = totalWorkedHours.multiply(tcd.getHourlyPayRate());
								}

								if (actualPay.compareTo(calculatedPay) < 0) {
									// use actual pay
									//use calculated Pay
									isSOHApplied = true;
									tcg.setPayTypeCode(HtgConstants.PAY_TYPE_SOH_CODE);
									tcg.setMp1Units(0);
									tcg.setMp2Units(0);
									tcg.setHours(BigDecimal.ONE);
									tcg.setActualWorkHours(BigDecimal.ONE);
									if (htgDetails.getIsSickTimeAccrual() == 1) {
										tcg.setSickTimeHours(BigDecimal.ONE);
									} else {
										tcg.setSickTimeHours(BigDecimal.ZERO);
									}
									if (tcd.getPensionHours().compareTo(BigDecimal.ZERO) > 0) {
										tcg.setPensionHours(BigDecimal.ONE);
									} else {
										tcg.setPensionHours(BigDecimal.ZERO);
									}
									tcg.setMultiplier(new BigDecimal(100));
									tcg.setCalcPayRate(htgSohRule.getMinimumWage());
									tcg.setGross(htgSohRule.getMinimumWage());
									tcg.setHourlyPayRate(htgSohRule.getMinimumWage());
									tcg.setHourlyOtRate(htgSohRule.getMinimumWage());
									tcg.setHourlyScaleRate(htgSohRule.getMinimumWage());
									tcg.setPayRate(htgSohRule.getMinimumWage());
									tcg.setDeleted(0);

									if ("PAID".equalsIgnoreCase(cdRule.getPensionCode())) {
										tcg.setPensionHours(tcg.getHours());
									} else if (PAY_CODE_HALF.equalsIgnoreCase(cdRule.getPensionCode())) {
										tcg.setHours(tcg.getHours().divide(NUMBER_2, 2, RoundingMode.HALF_UP));
										tcg.setPensionHours(tcg.getHours());
									} else if ("FLAT".equalsIgnoreCase(cdRule.getPensionCode())) {
										tcg.setPensionHours(cdRule.getPensionHours());
									}
									tcd.getTimecardGrossList().add(tcg);
									tcd.setSohRuleId(htgSohRule.getSohRuleId());
									tcd.setSohRuleName(htgSohRule.getRuleName());
									tch.getTimecardDayIdsForSohRule().add(tcd.getGridDate());


									if (originalTch.getTimecardDayList().get(i).getGridDate() == tcd.getGridDate()) {
										originalTch.getTimecardDayList().get(i).setSohRuleId(htgSohRule.getSohRuleId());
										originalTch.getTimecardDayList().get(i).setSohRuleName(htgSohRule.getRuleName());
									}
								}
							}
							if (!isSOHApplied && originalTch.getTimecardDayList().get(i).getGridDate() == tcd.getGridDate()) {
								originalTch.getTimecardDayList().get(i).setSohRuleId(null);
								originalTch.getTimecardDayList().get(i).setSohRuleName(null);
							}
						} else {
							if (originalTch.getTimecardDayList().get(i).getGridDate() == tcd.getGridDate()) {
								originalTch.getTimecardDayList().get(i).setSohRuleId(null);
								originalTch.getTimecardDayList().get(i).setSohRuleName(null);
							}
						}

						//update tch data


						// reset weekly hours after 7th day
						if (tcd.getGridDayNumber() == 7) {
							htgDetails.setPrevious1xWeekHours(BigDecimal.ZERO);
							htgDetails.setPreviousWeekHours(BigDecimal.ZERO);
							htgDetails.setPrevious1xWeekWorkHours(BigDecimal.ZERO);
							htgDetails.setPreviousWeekWorkHours(BigDecimal.ZERO);
						}
					}
				}
			} 
			
			
			
			
			// TODO: Caclulate weekly guar hours
			
			// Copy calculated result from HtgTimecardHeader to original Time card 
			
			originalTch.setHourlyPayRate(tch.getHourlyPayRate());
			originalTch.setHourlyOTRate(tch.getHourlyOTRate());
			//originalTch.setPayRate(tch.getPayRate());
			if (tch.getMessageList() != null && !tch.getMessageList().isEmpty()) {
				originalTch.getMessageList().addAll(tch.getMessageList());
			}
			
			List<CrewTimecardDayDto> originalDayList = originalTch.getTimecardDayList();
			
			for (int i = 0; i < timecardDayCount; i++) {
				if (timecardDayList != null && timecardDayList.size() > i) {
					HtgTimecardDayDto htgTcd = timecardDayList.get(i);
					CrewTimecardDayDto tcd = originalDayList.get(i);

					String gridDate = tcd.getGridDate();
					HtgCdRule cdRule = htgDetails.getCdRules().get(gridDate);

					if ((StringUtils.isNotBlank(tcd.getWorkStatus()) || tcd.getTimeIn().compareTo(BigDecimal.ZERO) > 0 || tcd.getTimeOut().compareTo(BigDecimal.ZERO) > 0 || tcd.getIsHoliday() == 0)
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
					tcd.setCodRuleName(htgTcd.getCodRuleName());
					tcd.setCodRuleId(htgTcd.getCodRuleId());
					tcd.setActualUnPaidTravelHours(htgTcd.getActualUnPaidTravelHours());

					if (tcd.getHourlyScaleRate().compareTo(BigDecimal.ZERO) == 0) {
						tcd.setHourlyScaleRate(originalTch.getHourlyScaleRate());
					}
				}
			}
		} catch (Exception e) {
			tch.setIsSucces(0);
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			TcHtgLog logHtgDE=new TcHtgLog();
			logHtgDE.setBatchId(originalTch.getBatchId());
			logHtgDE.setFirstName(CommonUtil.nullCheck(originalTch.getFirstName()));
			logHtgDE.setHeaderId(originalTch.getTimecardHeaderId());
			logHtgDE.setLast4Ssn(CommonUtil.nullCheck(originalTch.getSsn().substring(originalTch.getSsn().length()-4,originalTch.getSsn().length())));
			logHtgDE.setLastName(CommonUtil.nullCheck(originalTch.getLastName()));
			logHtgDE.setMessage("startHtgService ends with Exception "+ExceptionUtils.getStackTrace(e));
			logHtgDE.setCreatedBy(Long.valueOf(originalTch.getUpdateUser()));
			logHtgDE.setStep(methodName+"-ends");
			logHtgDE.setCreatedOn(new Date());
			htgLog.put(logHtgDE.getStep(),logHtgDE);
		}
		return tch;
	}

	private void calculateHourlyPayRateForWeek(CrewTimecardHeaderDto originalTch, HtgTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails, HtgTimecardDayDto tcd, HtgOtRule otRule, HtgCdRule cdRule, int i) {
		BigDecimal savedRegHours = BigDecimal.ZERO;
		BigDecimal regHours = BigDecimal.ZERO;
		BigDecimal meal1Time = BigDecimal.ZERO;
		BigDecimal meal2Time = BigDecimal.ZERO;
		BigDecimal workTime = BigDecimal.ZERO;
		
		workTime = tcd.getTimeOut().subtract(tcd.getTimeIn());
		meal1Time = tcd.getMeal1TimeIn().subtract(tcd.getMeal1TimeOut());
		meal2Time = tcd.getMeal2TimeIn().subtract(tcd.getMeal2TimeOut());
		
		int timecardDayCount = 0;
		
		if (originalTch.getTimecardTypeId().equals(1) || htgDetails.getTimecardTypeId() == 1) {
			timecardDayCount = tch.getTimecardDayList().size();
		} else {
			timecardDayCount = 7;
		}
		
		if ("SCALE".equalsIgnoreCase(cdRule.getPayRateSource())) {
			if (tcd.getHourlyScaleRate().compareTo(BigDecimal.ZERO) != 0) {
				tch.setHourlyPayRate(tcd.getHourlyScaleRate());
				tcd.setHourlyPayRate(tcd.getHourlyScaleRate());
			} else {
				tch.setHourlyPayRate(tch.getHourlyScaleRate());
				tcd.setHourlyPayRate(tch.getHourlyScaleRate());
			}
		} else {
			if (tch.getGuaranteeHours().compareTo(BigDecimal.ZERO) == 0 || tch.getRateUnit().equals(RATE_UNIT_HOUR)) {
				// must be hourly paid with no guaranteed hours
				tch.setHourlyPayRate(originalTch.getNegotiationRate());
			} else {	

				if (tch.getRateUnit().equals(RATE_UNIT_HOUR)) {
					tch.setHourlyPayRate(originalTch.getNegotiationRate());
				} else if (tch.getRateUnit().equals(RATE_UNIT_DAY)) {
					// hourly
					regHours = HtgServiceHelper.calculateHours(otRule, tch.getRateUnit(), originalTch.getGuaranteeHours());
					savedRegHours = regHours;
					
					tch.setHourlyPayRate(originalTch.getNegotiationRate().divide(regHours, 6, RoundingMode.HALF_UP));
				} else {
					// Weekly
					if (originalTch.getGuaranteeHours().compareTo(HtgConstants.HOURS_24) >= 0) {
						BigDecimal dayGuarHours = originalTch.getGuaranteeHours().divide(new BigDecimal(originalTch.getGuaranteeDays()), 2, RoundingMode.HALF_UP);
						dayGuarHours = HtgServiceHelper.calculateHours(otRule, RATE_UNIT_DAY, dayGuarHours);
						
						BigDecimal dailyRate = originalTch.getNegotiationRate().divide(new BigDecimal(originalTch.getGuaranteeDays()), 6, RoundingMode.HALF_UP);
						
						if (originalTch.getGuaranteeHours().compareTo(otRule.getWeekOtAfter()) <= 0) {
							tch.setHourlyPayRate(dailyRate.divide(dayGuarHours, 6, RoundingMode.HALF_UP));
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
				if (tch.getRateUnit().equals(RATE_UNIT_DAY) && tch.getPayPremiumOTBasedOn().compareTo(BigDecimal.ZERO) > 0) {
					tch.setHourlyOTRate(tch.getNegotiationRate().divide(tch.getPayPremiumOTBasedOn(), 6, RoundingMode.HALF_UP));
				} else {
					tch.setHourlyOTRate(tch.getHourlyPayRate());
				}
			} else {
				if (htgDetails.getIsScaleOtIndicator() == 0 || (tcd.getHourlyOtRate().compareTo(BigDecimal.ZERO) == 0 && tch.getHourlyOTRate().compareTo(BigDecimal.ZERO) == 0)) {
					tch.setHourlyOTRate(tch.getHourlyPayRate());
				}
			}
		}

		if (htgDetails.getIsScaleOtIndicator() == 1 && tch.getHourlyPayRate().compareTo(BigDecimal.ZERO) > 0 
				&& tch.getHourlyPayRate().subtract(tch.getHourlyPayRate()).abs().compareTo(new BigDecimal("0.10")) > 0) {
			// Only use the entered project employee hourly rate for
			// overtime
			htgDetails.setHourlyOtCap(tch.getHourlyPayRate());
			htgDetails.setHourlyOtRate(tch.getHourlyPayRate());
		}
		
		boolean firstScaleRateChange = true;
		
		
		// Now check for any days with overridden rates and/or hours
		for (int j = i; j < timecardDayCount; j++) {
			if (tch.getTimecardDayList() != null && !tch.getTimecardDayList().isEmpty()) {
				HtgTimecardDayDto timecardDay = tch.getTimecardDayList().get(j);
				if (timecardDay != null) {
					// String dayGridDate = timecardDay.getGridDate(
					String dayGridDate = timecardDay.getGridDate();
					HtgCdRule dayCdRule = htgDetails.getCdRules().get(dayGridDate);
				// HtgOtRule dayOtRule = htgDetails.getOtRules().get(dayGridDate);
					if (dayCdRule != null) {
						BigDecimal scaleRate = BigDecimal.ZERO;
						BigDecimal scaleOTRate = BigDecimal.ZERO;
						boolean isHourlyRateCalculated = false;
						if (timecardDay.getHourlyScaleRate().compareTo(BigDecimal.ZERO) > 0) {
							scaleRate = timecardDay.getHourlyScaleRate();
						}
						if (timecardDay.getScaleOtRate().compareTo(BigDecimal.ZERO) > 0) {
							scaleOTRate = timecardDay.getScaleOtRate();
						}

						if ("SCALE".equalsIgnoreCase(dayCdRule.getPayRateSource())) {
							if (timecardDay.getHourlyScaleRate().compareTo(BigDecimal.ZERO) > 0) {
								timecardDay.setHourlyPayRate(timecardDay.getHourlyScaleRate());
							} else {
								timecardDay.setHourlyPayRate(tch.getHourlyScaleRate());
							}
						} else {
							boolean nonWorkDayWithSpecialWeeklyPayCode = false;

							if (!TC_STATUS_WORK.equalsIgnoreCase(timecardDay.getWorkStatus())
									&& !TC_STATUS_HOA.equalsIgnoreCase(timecardDay.getWorkStatus())
									&& StringUtils.isNotBlank(dayCdRule.getPayCode())
									&& ("WG/3".equalsIgnoreCase(dayCdRule.getPayCode())
									|| "WG/5".equalsIgnoreCase(dayCdRule.getPayCode())
									|| "WG/6".equalsIgnoreCase(dayCdRule.getPayCode())
									|| "WG/56".equalsIgnoreCase(dayCdRule.getPayCode())
									|| "WG/12".equalsIgnoreCase(dayCdRule.getPayCode()))) {

								nonWorkDayWithSpecialWeeklyPayCode = true;

								BigDecimal guarHours = originalTch.getGuaranteeHours();
								BigDecimal negotionRate = originalTch.getNegotiationRate();

								if (originalTch.getRateUnit().equals(RATE_UNIT_WEEK)) {
									// Check for weekly rates

									if ("DISTANT".equalsIgnoreCase(timecardDay.getWorkZone())) {
										guarHours = originalTch.getDistantGuaranteeHours().divide(new BigDecimal(originalTch.getDistantGuaranteeDays()), 2, RoundingMode.HALF_UP);
										negotionRate = originalTch.getDistantPayRate();
									} else {
										guarHours = originalTch.getGuaranteeHours().divide(new BigDecimal(originalTch.getGuaranteeDays()), 2, RoundingMode.HALF_UP);
									}
									timecardDay.setGuaranteeHours(guarHours);
								} else {
									timecardDay.setGuaranteeHours(originalTch.getTimecardDayList().get(j).getGuaranteeHours());
								}


								// timecardDay.setHourlyPayRate(tch.getNegotiationRate().divide(originalTch.getGuaranteeHours(), 6, RoundingMode.HALF_UP));

								BigDecimal dailyPayRate = timecardDay.getPayRate();
								if ("WG/3".equalsIgnoreCase(dayCdRule.getPayCode())) {
									dailyPayRate = negotionRate.divide(new BigDecimal("3"), 6, RoundingMode.HALF_UP);
								} else if ("WG/5".equalsIgnoreCase(dayCdRule.getPayCode())) {
									dailyPayRate = negotionRate.divide(new BigDecimal("5"), 6, RoundingMode.HALF_UP);
								} else if ("WG/6".equalsIgnoreCase(dayCdRule.getPayCode())) {
									dailyPayRate = negotionRate.divide(new BigDecimal("6"), 6, RoundingMode.HALF_UP);
								} else if ("WG/56".equalsIgnoreCase(dayCdRule.getPayCode())) {
									// Fifth plus a Sixth
									dailyPayRate = negotionRate.divide(new BigDecimal("5"), 6, RoundingMode.HALF_UP);
									dailyPayRate = dailyPayRate.add(tch.getNegotiationRate().divide(new BigDecimal("6"), 6, RoundingMode.HALF_UP));
								} else {
									dailyPayRate = negotionRate.divide(new BigDecimal("12"), 6, RoundingMode.HALF_UP);
								}

								timecardDay.setHourlyPayRate(dailyPayRate.divide(guarHours, 6, RoundingMode.HALF_UP));

							/*if (tch.getRateUnit().equals(RATE_UNIT_WEEK) && timecardDay.getGuaranteeHours().compareTo(new BigDecimal("8")) >= 0) {
								timecardDay.setPayRate(timecardDay.getPayRate().multiply(tch.getGuaranteeHours()));
								timecardDay.setGuaranteeHours(timecardDay.getGuaranteeHours().multiply(new BigDecimal(tch.getGuaranteeDays())));
							}*/

								isHourlyRateCalculated = true;
							} else if (!TC_STATUS_WORK.equalsIgnoreCase(timecardDay.getWorkStatus())
									&& !TC_STATUS_HOA.equalsIgnoreCase(timecardDay.getWorkStatus())
									&& StringUtils.isNotBlank(dayCdRule.getPayCode())
									&& (!originalTch.getRateUnit().equals(RATE_UNIT_WEEK))
									&& ("GUAR1".equalsIgnoreCase(dayCdRule.getPayCode())
									|| "MC1X".equalsIgnoreCase(dayCdRule.getPayCode()))) {
								//Check for CD rule - Pay Code - Guar1 & MC1X
								BigDecimal guarHours = originalTch.getGuaranteeHours();
								BigDecimal negotionRate = originalTch.getNegotiationRate();
								BigDecimal dailyPayRate = timecardDay.getPayRate();

								if (originalTch.getRateUnit().equals(RATE_UNIT_HOUR)) {
									dailyPayRate = negotionRate;
								} else if (originalTch.getRateUnit().equals(RATE_UNIT_DAY)) {
									dailyPayRate = negotionRate.divide(guarHours, 6, RoundingMode.HALF_UP);
								}

								timecardDay.setHourlyPayRate(dailyPayRate);

								isHourlyRateCalculated = true;
							}

							if (!isHourlyRateCalculated) {
								if ((timecardDay.getPayRate().compareTo(BigDecimal.ZERO) == 0 || tch.getNegotiationRate().compareTo(timecardDay.getPayRate()) == 0)
										&& (tch.getGuaranteeHours().compareTo(timecardDay.getGuaranteeHours()) == 0 || timecardDay.getGuaranteeHours().compareTo(BigDecimal.ZERO) == 0)) {
									// Same rate and hours
									timecardDay.setHourlyPayRate(tch.getHourlyPayRate());

									if (originalTch.getIsPayPremiumOt() == 1 && htgDetails.getPayPremiumOtType() == 0) {
										if (tch.getPayPremiumOTBasedOn().compareTo(timecardDay.getOtPremiumBasedOn()) == 0 || timecardDay.getOtPremiumBasedOn().compareTo(BigDecimal.ZERO) == 0) {
											timecardDay.setHourlyOtRate(tch.getHourlyOTRate());
										} else {
											timecardDay.setHourlyOtRate(tch.getNegotiationRate().divide(timecardDay.getOtPremiumBasedOn(), 6, RoundingMode.HALF_UP));
										}

										// if Day 6, 7, or a Holiday always use premium rate
										if (timecardDay.getIsHoliday() == 1 || timecardDay.getGridConsecutiveDay() == 6 || timecardDay.getGridConsecutiveDay() == 7) {
											timecardDay.setHourlyPayRate(timecardDay.getHourlyOtRate());
										}
									} else if (htgDetails.getIsScaleOtIndicator() == 0 || timecardDay.getHourlyOtRate().compareTo(BigDecimal.ZERO) == 0) {
										timecardDay.setHourlyOtRate(tch.getHourlyPayRate());
									}

								} else {
									if (!nonWorkDayWithSpecialWeeklyPayCode && htgDetails.getIsPayAtScaleRate() == 0 && htgDetails.getIsCommercialCard() == 0 && timecardDay.getPayRate().compareTo(BigDecimal.ZERO) > 0) {
										BigDecimal dailyPayRate = timecardDay.getPayRate();
										BigDecimal dayHours = originalTch.getGuaranteeHours();

										if (timecardDay.getGuaranteeHours().compareTo(BigDecimal.ZERO) > 0) {
											dayHours = timecardDay.getGuaranteeHours();
										}

										if (tch.getRateUnit().equals(RATE_UNIT_DAY)) {
											// hourly
											dayHours = HtgServiceHelper.calculateHours(otRule, tch.getRateUnit(), dayHours);
											dailyPayRate = timecardDay.getPayRate().divide(dayHours, 6, RoundingMode.HALF_UP);
										}
										timecardDay.setHourlyPayRate(dailyPayRate);
									} else {
										//Different Rate and/or Hours
										if (timecardDay.getGuaranteeHours().compareTo(tch.getGuaranteeHours()) != 0 && timecardDay.getGuaranteeHours().compareTo(BigDecimal.ZERO) != 0) {
											regHours = HtgServiceHelper.calculateHours(otRule, tch.getRateUnit(), timecardDay.getGuaranteeHours());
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

										if (tch.getRateUnit().equalsIgnoreCase(RATE_UNIT_HOUR)) {
											timecardDay.setHourlyPayRate(timecardDay.getPayRate());
										} else if (tch.getRateUnit().equalsIgnoreCase(RATE_UNIT_DAY)) {
											timecardDay.setHourlyPayRate(timecardDay.getPayRate().divide(regHours, 6, RoundingMode.HALF_UP));
										} else {
											// Weekly
											timecardDay.setHourlyPayRate(tch.getHourlyPayRate());
											timecardDay.setGuaranteeHours(tch.getGuaranteeHours().divide(new BigDecimal(tch.getGuaranteeDays()), 2, RoundingMode.HALF_UP));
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
											} else if (originalTch.getIsScaleOT() == 1 && timecardDay.getHourlyOtRate().compareTo(BigDecimal.ZERO) == 0) {
												timecardDay.setHourlyOtRate(timecardDay.getHourlyPayRate());
											} else {
												timecardDay.setHourlyOtRate(tch.getHourlyOTRate());
											}
										}

										regHours = savedRegHours;
									}
								}

							}

							if (RULE_CALCULATIOCN_SAG7D.equalsIgnoreCase(otRule.getWeekTotalCalcMethod())
									&& tch.getRateUnit().equals(RATE_UNIT_WEEK)
									&& (timecardDay.getIsHoliday() == 1 || timecardDay.getGridConsecutiveDay() == 6 || timecardDay.getGridConsecutiveDay() == 7)) {

							} else {
								// TODO: check functioanality of hourly premium day rate
							}
						}

						if (timecardDay.getGuaranteeHours().compareTo(BigDecimal.ZERO) == 0) {
							// Set Guar hours from header

							if (tch.getRateUnit().equals(RATE_UNIT_HOUR) || tch.getRateUnit().equals(RATE_UNIT_DAY)) {
								// Daily and hourly
								timecardDay.setGuaranteeHours(tch.getGuaranteeHours());
							} else {
								timecardDay.setGuaranteeHours(originalTch.getGuaranteeHours().divide(new BigDecimal(tch.getGuaranteeDays()), 2, RoundingMode.HALF_UP));
							}
						}

						if ((timecardDay.getHourlyPayRate().compareTo(scaleRate) < 0)
								&& (originalTch.getIsAllowPayBelowScale() == 0)
								&& (((timecardDay.getWorkStatus().equalsIgnoreCase(TC_STATUS_WORK))
								|| (timecardDay.getWorkStatus().equalsIgnoreCase(TC_STATUS_HOA)))        //Work or HOA
								|| (((originalTch.getClientType().equalsIgnoreCase(CLIENT_TYPE_COMMERCIAL)) || (originalTch.getClientType().equalsIgnoreCase(CLIENT_TYPE_FEATURE)))    //Commercial/Feature and Travel or Idle/Paid Idle, Holiday/Paid Holiday
								&& ((timecardDay.getWorkStatus().equalsIgnoreCase(TC_STATUS_TRAVEL))
								|| ((timecardDay.getWorkStatus().equalsIgnoreCase(TC_STATUS_IDLE)) && (!cdRule.getPayCode().equalsIgnoreCase(STR_NONE)))
								|| ((timecardDay.getWorkStatus().startsWith(TC_STATUS_HOL)) && (!cdRule.getPayCode().equalsIgnoreCase(STR_NONE))))))) {

							if (timecardDay.getIsRateLessThanScale() == 0) {
								originalTch.setIsCalcError(1);
								timecardDay.setIsRateLessThanScale(1);
								originalTch.getMessageList().add(new MessageDto(1, "Hourly Negotiated Rate (" + timecardDay.getHourlyPayRate().toString() + ") cannot be less than Scale Rate (" + scaleRate + ") on " + timecardDay.getGridDate()));
							}

							//return;
						}

						if ((timecardDay.getHourlyOtRate().compareTo(scaleOTRate) < 0)
								&& (originalTch.getIsAllowPayBelowScale() == 0)
								&& (originalTch.getIsScaleOT() == 1)
								&& (((timecardDay.getWorkStatus().equalsIgnoreCase(TC_STATUS_WORK))
								|| (timecardDay.getWorkStatus().equalsIgnoreCase(TC_STATUS_HOA)))        //Work or HOA
								|| (((originalTch.getClientType().equalsIgnoreCase(CLIENT_TYPE_COMMERCIAL)) || (originalTch.getClientType().equalsIgnoreCase(CLIENT_TYPE_FEATURE)))    //Commercial/Feature and Travel or Idle/Paid Idle, Holiday/Paid Holiday
								&& ((timecardDay.getWorkStatus().equalsIgnoreCase(TC_STATUS_TRAVEL))
								|| ((timecardDay.getWorkStatus().equalsIgnoreCase(TC_STATUS_IDLE)) && (!cdRule.getPayCode().equalsIgnoreCase(STR_NONE)))
								|| ((timecardDay.getWorkStatus().startsWith(TC_STATUS_HOL)) && (!cdRule.getPayCode().equalsIgnoreCase(STR_NONE))))))) {
							if (timecardDay.getIsRateLessThanScaleOt() == 0) {
								originalTch.setIsCalcError(1);
								timecardDay.setIsRateLessThanScaleOt(1);
								originalTch.getMessageList().add(new MessageDto(1, "Scale Rate (" + timecardDay.getHourlyOtRate().toString() + ") cannot be less than Scale OT Rate (" + scaleOTRate + ") on " + timecardDay.getGridDate()));
							}
						}

						if (timecardDay.getTimeIn().compareTo(BigDecimal.ZERO) > 0 || StringUtils.isNotBlank(timecardDay.getWorkStatus())) {

							if (originalTch.getIsNdbAllowed() == 0 && (timecardDay.getIsNdb() == 1 || timecardDay.getNdbTimeIn().compareTo(BigDecimal.ZERO) > 0 || timecardDay.getNdbTimeOut().compareTo(BigDecimal.ZERO) > 0)) {
								//Contract does not allow NDBs
								timecardDay.setNdbTimeIn(BigDecimal.ZERO);
								timecardDay.setNdbTimeOut(BigDecimal.ZERO);
								timecardDay.setIsNdb(0);
								originalTch.getTimecardDayList().get(j).setIsNdb(0);
								originalTch.getTimecardDayList().get(j).setNdbTimeIn(BigDecimal.ZERO);
								originalTch.getTimecardDayList().get(j).setNdbTimeOut(BigDecimal.ZERO);
								originalTch.getMessageList().add(new MessageDto(0, "NDB not allowed for this Contract and has been removed on " + timecardDay.getGridDate()));

							}
							// Load Minimum Wages
							String workState = StringUtils.isBlank(timecardDay.getWorkState()) ? originalTch.getWorkState() : timecardDay.getWorkState();
							Integer workLocationId = timecardDay.getLocationId() == null || timecardDay.getLocationId() < 1 ? originalTch.getLocationId() : timecardDay.getLocationId();

							List<HtgStateMinimumWage> minimumWages = htgCalculationDao.getStateMinimumWage(workLocationId, timecardDay.getGridDate(), workState);

							BigDecimal minimumFederalHourlyRate = BigDecimal.ZERO;
							BigDecimal minimumStateRate = BigDecimal.ZERO;
							BigDecimal dailyPayRate = BigDecimal.ZERO;
							Integer locationId = 0;
							String payType = "";

							if (minimumWages != null && !minimumWages.isEmpty()) {
								for (HtgStateMinimumWage htgStateMinimumWage : minimumWages) {

									if (htgStateMinimumWage.getStateCode().equalsIgnoreCase("FED")) {
										minimumFederalHourlyRate = htgStateMinimumWage.getMinimumWage();
									} else {
										minimumStateRate = htgStateMinimumWage.getMinimumWage();
										if (htgStateMinimumWage.getLocationId() > 0) {
											locationId = htgStateMinimumWage.getLocationId();
											break;
										}
									}
								}
								if (originalTch.getRateUnit().equals(HtgConstants.RATE_UNIT_DAY) || originalTch.getRateUnit().equals(HtgConstants.RATE_UNIT_WEEK)) {
									dailyPayRate = (timecardDay.getHourlyPayRate().compareTo(BigDecimal.ZERO) > 0) ? timecardDay.getHourlyPayRate() : originalTch.getHourlyPayRate();
									payType = (timecardDay.getHourlyPayRate().compareTo(BigDecimal.ZERO) > 0) ? "TD" : "TH";
								} else if (originalTch.getRateUnit().equals(HtgConstants.RATE_UNIT_HOUR)) {
									dailyPayRate = (timecardDay.getPayRate().compareTo(BigDecimal.ZERO) > 0) ? timecardDay.getPayRate() : originalTch.getNegotiationRate();
									payType = (timecardDay.getPayRate().compareTo(BigDecimal.ZERO) > 0) ? "TD" : "TH";
								}

								String scaleRateWarning = "This contract has conditions for employees being paid at scale. Please be sure to adhere to these conditions or reach out to System Support if needed.";
								Boolean isScaleRateWarning = false;
								if (("CREW".equalsIgnoreCase(tch.getTimecardType()) || "CREW2".equalsIgnoreCase(tch.getTimecardType())) && originalTch.getIsContractAtScale() == 1
										&& ((payType.equals("TD") && dailyPayRate.compareTo(timecardDay.getHourlyScaleRate()) == 0)
										|| (payType.equals("TH") && dailyPayRate.compareTo(originalTch.getHourlyScaleRate()) == 0))) {
									if (tch.getMessageList().size() > 0) {
										for (MessageDto msg : tch.getMessageList()) {
											if (!msg.getMessage().equalsIgnoreCase(scaleRateWarning)) {
												isScaleRateWarning = true;
											}
										}
									} else {
										isScaleRateWarning = true;
									}
								}
								if (isScaleRateWarning) {
									tch.getMessageList().add(new MessageDto(0, scaleRateWarning));
								}

								if (timecardDay.getIsRateLessThanStateMinWage() == 0) {
									if ((minimumStateRate.compareTo(minimumFederalHourlyRate) < 0) && (dailyPayRate.compareTo(minimumFederalHourlyRate) < 0)) {
										timecardDay.setIsRateLessThanStateMinWage(1);
										originalTch.setIsMinWageError(1);
										originalTch.getMessageList().add(new MessageDto(1, "Hourly Rate is less than Federal Minimum Wage of " + minimumFederalHourlyRate));
									} else if (dailyPayRate.compareTo(minimumStateRate) < 0) {
										timecardDay.setIsRateLessThanStateMinWage(1);
										originalTch.setIsMinWageError(1);
										if (locationId > 0) {
											originalTch.getMessageList().add(new MessageDto(1, "Rate is less than Location Minimum Wage of " + minimumStateRate));
										} else {
											originalTch.getMessageList().add(new MessageDto(1, "Rate is less than State Minimum Wage of " + minimumStateRate));
										}
									}
									//Checking Minimum Wage with Scale OT Rate field also
									if (originalTch.getIsScaleOT() == 1) {
										if ((minimumStateRate.compareTo(minimumFederalHourlyRate) < 0) && (timecardDay.getHourlyOtRate().compareTo(minimumFederalHourlyRate) < 0)) {
											timecardDay.setIsRateLessThanStateMinWage(1);
											originalTch.setIsMinWageError(1);
											originalTch.getMessageList().add(new MessageDto(1, "Scale Rate is less than Federal Minimum Wage of " + minimumFederalHourlyRate));
										} else if (timecardDay.getHourlyOtRate().compareTo(minimumStateRate) < 0) {
											timecardDay.setIsRateLessThanStateMinWage(1);
											originalTch.setIsMinWageError(1);
											if (locationId > 0) {
												originalTch.getMessageList().add(new MessageDto(1, "Scale Rate is less than Location Minimum Wage of " + minimumStateRate));
											} else {
												originalTch.getMessageList().add(new MessageDto(1, "Scale Rate is less than State Minimum Wage of " + minimumStateRate));
											}
										}
									}
								}
							}
						}
					}
				}
			}
		}
	}
	
	private HtgOtRule loadOtRule(CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails, CrewTimecardDayDto tcd) {
       commonDao.saveAPILog("loadOtRule", "CrewTimecardHtgService : loadOtRule method starts with ", "tch:"+tch.getTimecardHeaderId()+" "+ "tcd"+tcd.getTimecardDayId() , tcd.getUpdatedBy()+"");
		HtgOtRule otRule = new HtgOtRule();
		String dayType = EMPTY_STRING;
		String detailDayType = "5";
		if (tcd.getGridConsecutiveDay() == 6) {
			detailDayType = "6";
		} else if (tcd.getGridConsecutiveDay() == 7) {
			detailDayType = "7";
		}
		
		if (htgDetails.getIsSundayDay7() == 1) {
			Calendar cal = Calendar.getInstance();
			try {
				cal.setTime(DateUtil.parseDate(tcd.getGridDate()));
			} catch (ParseException e) {
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			}
			if (cal.get(Calendar.DAY_OF_WEEK) == 1) {
				// Sunday
				detailDayType = "7";
			} else if (cal.get(Calendar.DAY_OF_WEEK) == 7) {
				// Saturday
				detailDayType = "6";
			}
		}
		
		
		dayType = tcd.getWorkStatus().toUpperCase();
		
		if (TC_STATUS_HOL.equalsIgnoreCase(dayType) || TC_STATUS_HOL_NO_PAY.equalsIgnoreCase(dayType) || TC_STATUS_HOL_PAY.equalsIgnoreCase(dayType)) {
			dayType = TC_STATUS_HOL;
		}

		if ((TC_STATUS_HOL.equalsIgnoreCase(dayType) || TC_STATUS_HOL_NO_PAY.equalsIgnoreCase(dayType) || TC_STATUS_HOL_PAY.equalsIgnoreCase(dayType) || TC_STATUS_IDLE.equalsIgnoreCase(dayType)) 
				&& tcd.getTimeIn().compareTo(BigDecimal.ZERO) == 0 && tcd.getTimeOut().compareTo(BigDecimal.ZERO) == 0) {
			if (tcd.getIsHoliday() == 1) {
				dayType = TC_STATUS_HOL;
			} else {
				dayType = TC_STATUS_DOWN;
			}
		}

		String dayOfWeek = EMPTY_STRING;

		if (tcd.getIsHoliday() == 1) {
			dayOfWeek = "H";
			detailDayType = RATE_UNIT_HOUR;
		} else {
			Calendar cal = Calendar.getInstance();
			try {
				cal.setTime(DateUtil.parseDate(tcd.getGridDate()));
			} catch (ParseException e) {
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			}
			dayOfWeek = EMPTY_STRING + cal.get(Calendar.DAY_OF_WEEK);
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

		if (CommonUtil.nullCheck(tcd.getContractUnionScheduleOccupationId()) > 0) {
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

		boolean flag=false;
		try{
			//min wage
			if (tch.getRateUnit()!=null && tch.getRateUnit().equals(RATE_UNIT_HOUR) && (tcd.getWorkState()!=null && tcd.getWorkState().equals("NV")) ||
					((tcd.getWorkState()==null || tcd.getWorkState().isEmpty()) && tch.getWorkState()!=null && tch.getWorkState().equals("NV"))) {
				List<HtgStateMinimumWage> minimumWages = htgCalculationDao.getStateMinimumWage(tch.getLocationId(), tcd.getGridDate(), "NV");
				if (minimumWages != null && !minimumWages.isEmpty()) {
					HtgStateMinimumWage stateMinimumWage=minimumWages.stream().filter(data -> data.getStateCode() != null && data.getStateCode().equals("NV")).findFirst().orElse(null);
					if(stateMinimumWage!=null && stateMinimumWage.getMinimumWage()!=null){
						BigDecimal rate = (tcd.getPayRate() != null && tcd.getPayRate().compareTo(BigDecimal.ZERO) > 0)? tcd.getPayRate(): ((tcd.getPayRate() == null || tcd.getPayRate().compareTo(BigDecimal.ZERO) == 0) && tch.getNegotiationRate() != null && tch.getNegotiationRate().compareTo(BigDecimal.ZERO) > 0)? tch.getNegotiationRate(): BigDecimal.ZERO;
						if(rate.compareTo(stateMinimumWage.getMinimumWage().multiply(new BigDecimal("1.5")))>=0){
							params.put("hourlyPayRateFlag", "1");
							otRule = htgCalculationDao.getOtRule(params);
							flag=true;
						}else {
							params.put("hourlyPayRateFlag", "2");
							otRule = htgCalculationDao.getOtRule(params);
							flag=true;
						}
					}
				}
			}
		}catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		}
		if(otRule==null || !flag){
			params.put("hourlyPayRateFlag",null);
			otRule = htgCalculationDao.getOtRule(params);
		}
		
		if (otRule != null) {
			commonDao.saveAPILog("loadOtRule", "After Ot Rule is Picked", "Ot rule is successfully picked "+"tch:"+tch.getTimecardHeaderId()+" "+ "tcd:"+tcd.getTimecardDayId()+" "+ "otRule"+otRule.getOtRuleId() , tcd.getUpdatedBy()+"");
			if (otRule.getOtRuleLongDayId() != null && otRule.getOtRuleLongDayId() > 0) {
				// Long date rule.
				
				if (!dayOfWeek.equalsIgnoreCase(RATE_UNIT_HOUR) && Integer.parseInt(dayOfWeek) < 5) {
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
				otRule.setOtRuleMultiplierDetailListFor1to5(htgCalculationDao.getOtRuleMultiplierByDayTypeCode(otRule.getOtRuleHeaderId(), "5"));;
			}
			
			tcd.setOtRuleId(otRule.getOtRuleId());
			tcd.setOtRuleName(otRule.getRuleName());
		}else{
			commonDao.saveAPILog("loadOtRule", "After Ot Rule is Picked", "Ot rule pick up is failed "+"tch:"+tch.getTimecardHeaderId()+" "+ "tcd:"+tcd.getTimecardDayId() , tcd.getUpdatedBy()+"");
		}
		return otRule;
	}

	private void checkForProdFee(CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails, CrewTimecardDayDto tcd) {
		String dayOfWeek = EMPTY_STRING;

		if (tcd.getIsHoliday() == 1) {
			dayOfWeek = RATE_UNIT_HOUR;
		} else {
			Calendar cal = Calendar.getInstance();
			try {
				cal.setTime(DateUtil.parseDate(tcd.getGridDate()));
			} catch (ParseException e) {
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			}
			int intDOW = cal.get(Calendar.DAY_OF_WEEK);
			if (intDOW == 1 || intDOW == 7) {
				dayOfWeek = EMPTY_STRING + intDOW;
			}
		}

		Map<String, Object> params = new HashMap<String, Object>();

		params.put("dayNumber", tcd.getGridConsecutiveDay() + ApplicationConstants.EMPTY_STRING);
		params.put("dayOfWeek", dayOfWeek);
		params.put("contractId", tch.getContractId());
		params.put("unionId", tch.getUnionId());
		params.put("unionContractId", tch.getContractUnionId());
		params.put("scheduleId", tch.getScheduleId());

		if (CommonUtil.nullCheck(tcd.getContractUnionScheduleOccupationId()) > 0) {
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

	private HtgCodRule loadCodRuleDetails(CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails, CrewTimecardDayDto tcd, HtgOtRule otRule, boolean isCurrentDay, int currentIndex) {
		String dayOfWeek = EMPTY_STRING;

		String workStatus = tcd.getWorkStatus();
		String workStatusDesc = tcd.getWorkStatusDescription();

		if (tcd.getIsHoliday() == 1) {
			if (isCurrentDay) {
				// Current day is Holiday
				dayOfWeek = RATE_UNIT_HOUR;
			} else {
				// This Day is Prior to a Holiday
				dayOfWeek = "DPH";

				workStatus = tch.getTimecardDayList().get(currentIndex - 1).getWorkStatus();
				workStatusDesc = tch.getTimecardDayList().get(currentIndex - 1).getWorkStatusDescription();
			}

		} else {
			Calendar cal = Calendar.getInstance();
			try {
				cal.setTime(DateUtil.parseDate(tcd.getGridDate()));
			} catch (ParseException e) {
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			}
			int intDOW = cal.get(Calendar.DAY_OF_WEEK);
			if (intDOW == 1 || intDOW >= 5) {
				dayOfWeek = EMPTY_STRING + intDOW;
			}
		}

		Map<String, Object> params = new HashMap<String, Object>();

		params.put("dayNumber", tcd.getGridConsecutiveDay() + ApplicationConstants.EMPTY_STRING);
		params.put("dayOfWeek", dayOfWeek);
		params.put("contractId", tch.getContractId());
		params.put("unionId", tch.getUnionId());
		params.put("unionContractId", tch.getContractUnionId());
		params.put("scheduleId", tch.getScheduleId());

		if (CommonUtil.nullCheck(tcd.getContractUnionScheduleOccupationId()) > 0) {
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

		HtgCodRule codRule = htgCalculationDao.getCodRule(params);
		
		if (codRule != null && otRule != null 
				&& ("DAY6".equalsIgnoreCase(codRule.getProcessOption()) || "DAY7_Curr".equalsIgnoreCase(codRule.getProcessOption())
						|| "Default".equalsIgnoreCase(codRule.getProcessOption()) 
						|| "DAY7".equalsIgnoreCase(codRule.getProcessOption()) || "Holiday".equalsIgnoreCase(codRule.getProcessOption()))) {
			// Load OT multiplier
			
			// Load Day 6
			if ("DAY6".equalsIgnoreCase(codRule.getProcessOption())) {
				codRule.setOtRuleMultiplierDetailList(htgCalculationDao.getOtRuleMultiplierByDayTypeCode(otRule.getOtRuleHeaderId(), "6"));
			} else if ("DAY7".equalsIgnoreCase(codRule.getProcessOption())) {
				// Load Day 7
				codRule.setOtRuleMultiplierDetailList(htgCalculationDao.getOtRuleMultiplierByDayTypeCode(otRule.getOtRuleHeaderId(), "7"));
			} else if ("Holiday".equalsIgnoreCase(codRule.getProcessOption())) {
				// Load Day H
				codRule.setOtRuleMultiplierDetailList(htgCalculationDao.getOtRuleMultiplierByDayTypeCode(otRule.getOtRuleHeaderId(), RATE_UNIT_HOUR));
			} else if ("Default".equalsIgnoreCase(codRule.getProcessOption())) {
				// Load Default to Next day Grid
				if (tcd.getGridConsecutiveDay() < 5 || tcd.getGridConsecutiveDay() == 7) {
					codRule.setOtRuleMultiplierDetailList(htgCalculationDao.getOtRuleMultiplierByDayTypeCode(otRule.getOtRuleHeaderId(), "5"));
				} else if (tcd.getGridConsecutiveDay() == 5) {
					codRule.setOtRuleMultiplierDetailList(htgCalculationDao.getOtRuleMultiplierByDayTypeCode(otRule.getOtRuleHeaderId(), "6"));
				} else {
					codRule.setOtRuleMultiplierDetailList(htgCalculationDao.getOtRuleMultiplierByDayTypeCode(otRule.getOtRuleHeaderId(), "7"));
				} 
			}
		}
		
		return codRule;
	}

	private HtgRvRule loadRvRuleDetails(CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails, CrewTimecardDayDto tcd, BigDecimal elapsedHours) {
		HtgRvRule rvRule = null;

		if (((StringUtils.isBlank(tcd.getWorkStatus()) || TC_STATUS_WORK.equalsIgnoreCase(tcd.getWorkStatus()) || TC_STATUS_HOA.equalsIgnoreCase(tcd.getWorkStatus())) && (tcd.getTimeIn().compareTo(BigDecimal.ZERO) > 0 || tcd.getTimeOut().compareTo(BigDecimal.ZERO) > 0))) {

			String dayType = EMPTY_STRING;
			dayType = tcd.getWorkStatus().toUpperCase();
			if (!(TC_STATUS_WORK.equals(dayType) || TC_STATUS_IDLE.equals(dayType))) {
				if (TC_STATUS_HOL.equals(dayType) || TC_STATUS_HOL_NO_PAY.equals(dayType) || TC_STATUS_HOL_PAY.equals(dayType)) {
					dayType = TC_STATUS_HOL;
				}

				if (tcd.getTimeIn().compareTo(BigDecimal.ZERO) == 0 && tcd.getTimeOut().compareTo(BigDecimal.ZERO) == 0) {
					if (tcd.getIsHoliday() == 1) {
						dayType = TC_STATUS_HOL;
					} else {
						dayType = TC_STATUS_DOWN;
					}

				}
			}

			String dayOfWeek = EMPTY_STRING;

			if (tcd.getIsHoliday() == 1) {
				dayOfWeek = RATE_UNIT_HOUR;
			} else {
				Calendar cal = Calendar.getInstance();
				try {
					cal.setTime(DateUtil.parseDate(tcd.getGridDate()));
				} catch (ParseException e) {
					logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				}
				if (cal.get(Calendar.DAY_OF_WEEK) == 1 || cal.get(Calendar.DAY_OF_WEEK) == 7) {
					dayOfWeek = EMPTY_STRING + cal.get(Calendar.DAY_OF_WEEK);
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

			if (CommonUtil.nullCheck(tcd.getContractUnionScheduleOccupationId()) > 0) {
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
		rvRule.setRuleName(STR_NONE);
		rvRule.setInterval(0);
		rvRule.setRvMultipleCap(BigDecimal.ZERO);
		rvRule.setRvTotalCap(BigDecimal.ZERO);
		rvRule.setIsAllowOverrides(0);
		rvRule.setIsPortalToPortal(0);
		rvRule.setIsMultiBand(0);
		rvRule.setAmAdjustmentHours(BigDecimal.ZERO);
		rvRule.setPmAdjustmentHours(BigDecimal.ZERO);
		rvRule.setIsIncludeTravelAm(0);
		rvRule.setIsIncludeTravelPm(0);
		rvRule.setIsIncludeMakeupAm(0);
		rvRule.setIsIncludeMakeupPm(0);
		rvRule.setIsCalcOnElapsed(0);

		rvRule.setDailyBand1(NUMBER_99);
		rvRule.setPaymentDaily1(STR_NONE);
		rvRule.setDurationDaily1(ApplicationConstants.EMPTY_STRING);

		rvRule.setDailyBand2(BigDecimal.ZERO);
		rvRule.setPaymentDaily2(STR_NONE);
		rvRule.setDurationDaily2(ApplicationConstants.EMPTY_STRING);

		rvRule.setDailyBand3(BigDecimal.ZERO);
		rvRule.setPaymentDaily3(STR_NONE);
		rvRule.setDurationDaily3(ApplicationConstants.EMPTY_STRING);

		return rvRule;
	}

	private HtgNpRule loadNpRuleDetails(CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails, CrewTimecardDayDto tcd) {
		Map<String, Object> params = new HashMap<String, Object>();

		params.put("contractId", tch.getContractId());
		params.put("unionId", tch.getUnionId());
		params.put("unionContractId", tch.getContractUnionId());
		params.put("scheduleId", tch.getScheduleId());

		if (CommonUtil.nullCheck(tcd.getContractUnionScheduleOccupationId()) > 0) {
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

		if (CommonUtil.nullCheck(tcd.getContractUnionScheduleOccupationId()) > 0) {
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
			mpRule.setRuleName(STR_NONE);
		}

		tcd.setMpRuleId(mpRule.getMpRuleId());
		tcd.setMpRuleName(mpRule.getRuleName());
		return mpRule;
	}

	// Gets minimum call set up for the day
	private void getMinCallHours(CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails, CrewTimecardDayDto tcd) {
		String dayType = EMPTY_STRING;
		
		if (StringUtils.isNotBlank(tcd.getWorkStatus())) {
			dayType = tcd.getWorkStatus().toUpperCase();	
		}
		
		if (!(TC_STATUS_WORK.equals(dayType) || TC_STATUS_IDLE.equals(dayType))) {
			if (TC_STATUS_HOL.equals(dayType) || TC_STATUS_HOL_NO_PAY.equals(dayType) || TC_STATUS_HOL_PAY.equals(dayType)) {
				dayType = TC_STATUS_HOL;
			}

			if ((dayType == null || dayType.compareTo(EMPTY_STRING) <= 0) && tcd.getTimeIn().compareTo(BigDecimal.ZERO) == 0 && tcd.getTimeOut().compareTo(BigDecimal.ZERO) == 0) {
				if (tcd.getIsHoliday() == 1) {
					dayType = TC_STATUS_HOL;
				} else {
					dayType = TC_STATUS_DOWN;
				}

			}
		}

		String dayNumber = getDayNumberForMinCall(tch, htgDetails, tcd.getGridConsecutiveDay());
		String dayOfWeek = EMPTY_STRING;

		if (tcd.getIsHoliday() == 1) {
			dayOfWeek = RATE_UNIT_HOUR;
		} else {
			Calendar cal = Calendar.getInstance();
			try {
				cal.setTime(DateUtil.parseDate(tcd.getGridDate()));
			} catch (ParseException e) {
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			}
			int intDOW = cal.get(Calendar.DAY_OF_WEEK);
			if (intDOW == 1 || intDOW == 7) {
				dayOfWeek = EMPTY_STRING + intDOW;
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

		if (CommonUtil.nullCheck(tcd.getContractUnionScheduleOccupationId()) > 0) {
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

	public HtgCdRule getCdRule(CrewTimecardHeaderDto crewTimecardDto, CrewTimeCardHtgDetails htgDetails, CrewTimecardDayDto tcd, int i, int consecutiveDayNumber, int gridDayNumber, int firstDataEntryDay, boolean isDownDay, String gridDate) throws ParseException {

		String workStatus = tcd.getWorkStatus();
		String dayOfWeek = EMPTY_STRING;
		String dayNumber = EMPTY_STRING;

		if (isDownDay) {
			workStatus = TC_STATUS_DOWN;
		} else {
			if (StringUtils.isNotBlank(workStatus)) {
				workStatus = workStatus.toUpperCase();
			}

			if ((StringUtils.isBlank(workStatus) || TC_STATUS_HOL.equalsIgnoreCase(workStatus) || TC_STATUS_HOL_NO_PAY.equalsIgnoreCase(workStatus) || TC_STATUS_HOL_PAY.equalsIgnoreCase(workStatus) || tcd.getIsHoliday() == 1) 
					&& tcd.getTimeIn().compareTo(BigDecimal.ZERO) == 0 && tcd.getTimeOut().compareTo(BigDecimal.ZERO) == 0) {
				if (tcd.getIsHoliday() == 1) {
					if (StringUtils.isBlank(workStatus)) {
						workStatus = TC_STATUS_HOL;	
					}
					
				} else {
					workStatus = TC_STATUS_DOWN;
				}
			}
			
			dayNumber = getDayNumber(crewTimecardDto, htgDetails, i, consecutiveDayNumber, gridDayNumber, firstDataEntryDay == i ? 1 : 0);

			if (tcd.getIsHoliday() == 1) {
				dayOfWeek = RATE_UNIT_HOUR;
			} else {
				Calendar cal = Calendar.getInstance();
				try {
					cal.setTime(DateUtil.parseDate(gridDate));
				} catch (ParseException e) {
					logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				}

				if (cal.get(Calendar.DAY_OF_WEEK) == 1 || cal.get(Calendar.DAY_OF_WEEK) == 7) {
					dayOfWeek = EMPTY_STRING + cal.get(Calendar.DAY_OF_WEEK);
				}
			}
		}
		

		Map<String, Object> params = new HashMap<String, Object>();
		params.put("unWorkedDayType", workStatus);
		params.put("workStatusDesc", tcd.getWorkStatusDescription());
		params.put("dayNumber", dayNumber);
		params.put("dayOfWeek", dayOfWeek);

		Calendar cal = Calendar.getInstance();
		cal.setTime(DateUtil.parseDate(gridDate));
		int day = cal.get(Calendar.DAY_OF_WEEK);

		String dayType = EMPTY_STRING;
		
		if (i == 0 && !isDownDay) {
			if (htgDetails.getIsFirstWeek() == 1) {
				dayType = "1";
			} else {
				dayType = "2";
			}
		} else if (htgDetails.getIsFirstWeek() == 1 && gridDayNumber == 1
				&& ((TC_STATUS_IDLE.equalsIgnoreCase(tcd.getWorkStatus()) || TC_STATUS_TRAVEL.equalsIgnoreCase(tcd.getWorkStatus())))) {
			dayType = "1";
		} else if (isDownDay) {
			if (day == 1 && !TC_STATUS_WORK.equalsIgnoreCase(tcd.getWorkStatus())) {
				dayType = "4";
			} else {
				dayType = "3";
			}
		} else {
			if (htgDetails.getFirstDayToCount() == i) {
				if (htgDetails.getIsFirstWeek() == 1) {
					dayType = "1";
				} else {
					dayType = "2";
				}
			} else {
				if (day == 1 && !TC_STATUS_WORK.equalsIgnoreCase(tcd.getWorkStatus())) {
					dayType = "4";
				} else {
					dayType = "3";
				}
			}
		}
		params.put("dayType", dayType);

		params.put("contractId", crewTimecardDto.getContractId());
		params.put("unionId", crewTimecardDto.getUnionId());
		params.put("unionContractId", crewTimecardDto.getContractUnionId());
		params.put("scheduleId", crewTimecardDto.getScheduleId());

		if (CommonUtil.nullCheck(tcd.getContractUnionScheduleOccupationId()) > 0) {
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
		params.put("effectiveDate", gridDate);

		HtgCdRule cdRule = htgCalculationDao.getCdRule(params);

		if (cdRule != null) {
			// TODO: Reset First Data Entry Day subscript for unpaid Holiday
		} else {
			cdRule = new HtgCdRule();
			cdRule.setIsAnyIdleDayBreakWeek(0);
			cdRule.setIsDay1To5(0);
			cdRule.setRoundingMinutes(BigDecimal.ZERO);
			cdRule.setMustWorkAfter(0);
			cdRule.setMustWorkBefore(0);
			cdRule.setPayHours(BigDecimal.ZERO);
			cdRule.setOtPremium(BigDecimal.ZERO);
			cdRule.setConsecutiveDayPayBandId(null);

			if (TC_STATUS_WORK.equalsIgnoreCase(workStatus)) {

				cdRule.setPensionCode("PAID");
				cdRule.setRuleName("Work Default - GUAR / Neg / Pension - PAID");
				cdRule.setPayCode(PAY_CODE_GUAR);
				cdRule.setIsCountsToConsecIdle(0);
				cdRule.setIsCountsToConsec(1);
				cdRule.setIsCountsToWorkWeek(1);
				cdRule.setPayRateSource("NEG");

				cdRule.setRoundingMinutes(BigDecimal.ZERO);
				cdRule.setIsIncludeInWeeklyOt(1);
				cdRule.setIsIncludeDayInWeeklyGuar(1);
			} else {
				// Assume Basic TC_STATUS_DOWN Day

				cdRule = new HtgCdRule();
				cdRule.setPensionCode(STR_NONE);
				cdRule.setRuleName(STR_NONE);
				cdRule.setIsCountsToConsecIdle(1);
				cdRule.setIsCountsToConsec(0);
				cdRule.setIsIncludeInWeeklyOt(0);
				cdRule.setIsIncludeDayInWeeklyGuar(0);
				cdRule.setPayRateSource(EMPTY_STRING);
				cdRule.setPayCode(EMPTY_STRING);
				cdRule.setIsAnyIdleDayBreakWeek(1);

				if (i == 0 && !isDownDay && htgDetails.getIsFirstWeek() == 1 && StringUtils.isBlank(tcd.getWorkStatus())) {
					cdRule.setIsCountsToWorkWeek(0);
				} else {
					cdRule.setIsCountsToWorkWeek(1);
				}

				if (!TC_STATUS_DOWN.equalsIgnoreCase(workStatus)) {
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

		String dayNumber = EMPTY_STRING;

		if ((consecutiveDayNumber > 7) || (gridDayNumber > 7)) {
			dayNumber = "5";
		} else {
			if (consecutiveDayNumber + incr <= 5) {
				dayNumber = "5";
			} else {
				dayNumber = EMPTY_STRING + (consecutiveDayNumber);
			}
		}
		return dayNumber;
	}

	public String getDayNumberForMinCall(CrewTimecardHeaderDto crewTimecardDto, CrewTimeCardHtgDetails htgDetails, int gridDayNumber) {

		String dayNumber = EMPTY_STRING;

		if (gridDayNumber > 7) {
			dayNumber = "5";
		} else {
			if (gridDayNumber <= 5) {
				dayNumber = "5";
			} else {
				dayNumber = EMPTY_STRING + (gridDayNumber);
			}
		}
		return dayNumber;
	}

	private int determineStartOfWeek(CrewTimecardHeaderDto crewTimecardDto, CrewTimeCardHtgDetails htgDetails, int dayInd) throws ParseException {
		
		SimpleDateFormat sdf = new SimpleDateFormat(DATE_FORMAT);
		int dateDifference = 0;
		// Get previous time cards gross amount
		CrewTimecardDayDto tcd = crewTimecardDto.getTimecardDayList().get(dayInd);
		Map<String, Object> params = new HashMap<String, Object>();
		
		int timecardDayCount = 0;
		
		if (crewTimecardDto.getTimecardTypeId().equals(1) || htgDetails.getTimecardTypeId() == 1) {
			timecardDayCount = crewTimecardDto.getTimecardDayList().size();
		} else {
			timecardDayCount = 7;
		}
		
		if (crewTimecardDto.getTimecardHeaderId() != null) {
			params.put("timecardHeaderId", crewTimecardDto.getTimecardHeaderId());	
		} else {
			params.put("timecardHeaderId", null);	
		}
		
		params.put("projectEmployeeId", crewTimecardDto.getProjectEmployeeId());
		params.put("startOfWeek", tcd.getGridDate());

		BigDecimal previousTimecardGross = htgCalculationDao.getPreviousTimecardGross(params);
		htgDetails.setPreviousGross(previousTimecardGross);

		if (htgDetails.getPreviousGross().compareTo(BigDecimal.ZERO) > 0) {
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
		if (previousTimecardDetails == null || previousTimecardDetails.isEmpty() || (htgDetails.getIsOneIdleDayBreakWeek() == 1 && previousTimecardDetails.get(0).getDayGap() < 0)) {
			htgDetails.setPrevDistantDays(0);
			htgDetails.setIsPreviousDayIdle(1);
			htgDetails.setConsecutiveIdleDays(1);
			htgDetails.setIdleDays(1);
			
			// Clear day number and consecutive day counter
			for (int i = 0; i < timecardDayCount; i++) {
				CrewTimecardDayDto t = crewTimecardDto.getTimecardDayList().get(i);
				if (htgDetails.getIsSundayDay7() == 0) {
					t.setGridDayNumber(0);
					t.setGridConsecutiveDay(0);
				}
			}
			if (htgDetails.getIsSundayDay7() == 0) {
				tcd.setGridDayNumber(0);
				tcd.setGridConsecutiveDay(0);
			}
			return 0;
		} else {
			// There are overlapping time cards

			htgDetails.setConsecutiveIdleDays(0);

			HtgPreviousTcDayDetails prevTcd = previousTimecardDetails.get(0);

			// Idle Day counts across TCs
			if (prevTcd.getDayGap() == -1) {
				// One day Gap
				// Check CD rule for down day
				
				String gridDate = tcd.getGridDate();
				Calendar cal = Calendar.getInstance();
				try {
					cal.setTime(DateUtil.parseDate(tcd.getGridDate()));
					cal.add(Calendar.DATE, -1); 
					gridDate = DateUtil.getFormatDate(cal.getTime());
				} catch (ParseException e) {
					logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				}
				
				if (sdf.parse(tcd.getGridDate()).after(previousTimecardDetails.get(0).getGridDate()) && previousTimecardDetails.get(0).getTchStartOfWeek().equals(crewTimecardDto.getStartOfWeek())) {
					dateDifference = (int) (((sdf.parse(tcd.getGridDate()).getTime() - previousTimecardDetails.get(0).getGridDate().getTime()) / (1000 * 60 * 60 * 24))) == 2 ? 1 : 0;
				}
				
				// If first day, previous time cards last day is down or idle, check cd rule whether to count number or not
				if (dayInd == 0 && htgDetails.getIsSundayDay7() == 0) {
					HtgCdRule downCdRule = getCdRule(crewTimecardDto, htgDetails, tcd, dayInd, prevTcd.getConsecutiveDayNum(), prevTcd.getWorkDayNum(), dayInd, true, gridDate);
					if (downCdRule.getIsCountsToConsec() == 1) {
						tcd.setGridConsecutiveDay(prevTcd.getConsecutiveDayNum() + 1);
					} else {
						tcd.setGridConsecutiveDay(prevTcd.getConsecutiveDayNum());
					}
					
					if (downCdRule.getIsCountsToWorkWeek() == 1) {
						tcd.setGridDayNumber(prevTcd.getWorkDayNum() + 1);
					} else {
						tcd.setGridDayNumber(prevTcd.getWorkDayNum());
					}
				} else if (htgDetails.getIsSundayDay7() == 0) {
					tcd.setGridDayNumber(prevTcd.getWorkDayNum() + dateDifference);
					tcd.setGridConsecutiveDay(prevTcd.getConsecutiveDayNum());
				}
				
			} else if (prevTcd.getDayGap() == 0 && htgDetails.getIsSundayDay7() == 0) {
				// No Gap between days
				tcd.setGridDayNumber(prevTcd.getWorkDayNum());
				tcd.setGridConsecutiveDay(prevTcd.getConsecutiveDayNum());
				if (StringUtils.isBlank(prevTcd.getPrevWorkStatus()) || TC_STATUS_IDLE.equalsIgnoreCase(prevTcd.getPrevWorkStatus())) {
					htgDetails.setConsecutiveIdleDays(1);
					htgDetails.setIdleDays(1);
					
					// Previous 2 days are Idle
					if (previousTimecardDetails.size() > 1
							&& (StringUtils.isBlank(previousTimecardDetails.get(1).getPrevWorkStatus()) || TC_STATUS_IDLE.equalsIgnoreCase(previousTimecardDetails.get(1).getPrevWorkStatus()))) {
						tcd.setGridDayNumber(0);
						tcd.setGridConsecutiveDay(0);
					} 
				} else if (previousTimecardDetails.size() == 1 && TC_STATUS_TRAVEL.equalsIgnoreCase(prevTcd.getPrevWorkStatus())) {
					// if previous day is travel 
					htgDetails.setIsFirstWeek(1);
					
				}
				
			} else if (prevTcd.getDayGap() <= -2) {
				// Two day gap - Always break the week
				if (htgDetails.getIsSundayDay7() == 0) {
					tcd.setGridDayNumber(0);
					tcd.setGridConsecutiveDay(0);
				}
				htgDetails.setConsecutiveIdleDays(prevTcd.getDayGap() * -1);
				htgDetails.setIdleDays(prevTcd.getDayGap() * -1);
			}
			
			
			// Previous day multiplier
			if (prevTcd.getDayGap() <= 0) {
				HtgPreviousTcDayDetails prevMultipliers = htgCalculationDao.getPreviousDayMultiplier(prevTcd.getTimecardDayId());
				if (prevMultipliers != null) {
					htgDetails.setPreviousDayTimeOut(prevMultipliers.getPrevTimeOut());
					htgDetails.setPreviousDayMultiplier(prevMultipliers.getPrevMultiplier());
					htgDetails.setPreviousDayRate(prevMultipliers.getPrevRate());	
					htgDetails.setPrevWorkDate(prevMultipliers.getGridDate());
					htgDetails.setConsecutiveDayNum(prevTcd.getConsecutiveDayNum());
				}
			}
			
			if (tcd.getGridDayNumber() > 0 && tcd.getGridDayNumber() != 7) {
				// Get previous week total worked hours 
				HtgPreviousTcDayDetails prevTotalHours = htgCalculationDao.getPreviousTotalHours(crewTimecardDto.getProjectEmployeeId(), crewTimecardDto.getTimecardHeaderId(),
						tcd.getGridDayNumber(), crewTimecardDto.getTimecardDayList().get(0).getGridDate());
				
				if (prevTotalHours != null) {
					htgDetails.setPreviousWeekHours(prevTotalHours.getTotalHours());
					htgDetails.setPrevious1xWeekHours(prevTotalHours.getTotal1xHours());
					htgDetails.setPrevious1xWeekWorkHours(prevTotalHours.getTotalWorked1xHours());
					htgDetails.setPreviousWeekWorkHours(prevTotalHours.getTotalWorkedHours());
					htgDetails.setHasPriorTcHours(1);
				}
			}
			
			if (prevTcd.getTchStartOfWeek().equals(crewTimecardDto.getStartOfWeek())) {
				return 1;
			} 
 			return 0;
		}
	}

	private void checkForRestViolations(CrewTimeCardHtgDetails crewTimeCardHtgDetails, CrewTimecardHeaderDto tch, CrewTimecardDayDto tcd, int i) {

		BigDecimal elapsedHours = BigDecimal.ZERO;
		BigDecimal prevDayTimeout = BigDecimal.ZERO;
		CrewTimecardDayDto prevTcd = null;
		BigDecimal prevDayMultiplier = BigDecimal.ZERO;
		BigDecimal prevDayRate = BigDecimal.ZERO;
		BigDecimal rvOverrideBand1 = BigDecimal.ZERO;
		SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
		
		additionalMultiplier = BigDecimal.ZERO;
		subtractMultiplier = BigDecimal.ZERO;
		increment = BigDecimal.ZERO;
		int previousConsecutiveDay = 0;
		BigDecimal previousDayMultiplier = BigDecimal.ZERO;
		BigDecimal previousDayRate = BigDecimal.ZERO;
		if (i == 0) {
			
			Map<String, Object> params = new HashMap<String, Object>();
			if (tcd.getTimecardHeaderId() != null) {
				params.put("timecardHeaderId", tcd.getTimecardHeaderId());	
			} else {
				params.put("timecardHeaderId", null);	
			}
			params.put("projectEmployeeId", tch.getProjectEmployeeId());
			params.put("startOfWeek", tcd.getGridDate());
			params.put("startOfWeek2", "2014-01-01");
			params.put("effectiveDate", tcd.getGridDate());

			List<HtgPreviousTcDayDetails> previousTimecardDetails = htgCalculationDao.getPreviousTimecardDetails(params);
			if(previousTimecardDetails != null && !previousTimecardDetails.isEmpty()) {
				HtgPreviousTcDayDetails prevTcDay = previousTimecardDetails.get(0);
				if (prevTcDay.getDayGap() <= 0) {
					HtgPreviousTcDayDetails prevMultipliers = htgCalculationDao.getPreviousDayMultiplier(prevTcDay.getTimecardDayId());
					if (prevMultipliers != null) {
						prevDayTimeout = prevMultipliers.getPrevTimeOut();
						prevDayMultiplier = prevMultipliers.getPrevMultiplier();
						prevDayRate = prevMultipliers.getPrevRate();
						crewTimeCardHtgDetails.setPrevWorkDate(prevMultipliers.getGridDate());
						crewTimeCardHtgDetails.setConsecutiveDayNum(prevTcDay.getConsecutiveDayNum());
					}
				}
			}
		} else {
			int j = 1;
			while (j<= i && prevDayTimeout.compareTo(BigDecimal.ZERO) == 0 ) {
				prevTcd = tch.getTimecardDayList().get(i - j);
				prevDayTimeout = prevTcd.getTimeOut();
				j++;
			}
			if(prevDayTimeout.compareTo(BigDecimal.ZERO) == 0 && crewTimeCardHtgDetails.getPreviousDayTimeOut().compareTo(BigDecimal.ZERO) > 0) {
				prevDayTimeout = crewTimeCardHtgDetails.getPreviousDayTimeOut();
				prevDayMultiplier = crewTimeCardHtgDetails.getPreviousDayMultiplier();
				prevDayRate = crewTimeCardHtgDetails.getPreviousDayRate();
			}
			if(prevTcd.getTimeOut().compareTo(BigDecimal.ZERO) > 0) {
				try {
					crewTimeCardHtgDetails.setPrevWorkDate(new SimpleDateFormat("yyyy-MM-dd").parse(prevTcd.getGridDate()));
					crewTimeCardHtgDetails.setConsecutiveDayNum(prevTcd.getGridConsecutiveDay());
				} catch (ParseException e) {
					logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				}
				if (prevTcd.getTravelFromArrive().compareTo(BigDecimal.ZERO) > 0 && prevTcd.getTravelFromArrive().compareTo(prevDayTimeout) > 0) {
					prevDayTimeout =prevTcd.getTravelFromArrive();
				}

				prevDayMultiplier = prevTcd.getLastUsedMultiplier();
				prevDayRate = prevTcd.getLastUsedRate();


				if (i > 0 && TC_STATUS_HOA.equalsIgnoreCase(prevTcd.getWorkStatus())) {
					elapsedHours = prevTcd.getTimeOut().subtract(prevTcd.getTimeIn());
				}
			}
	}
		HtgOtRule otRule = crewTimeCardHtgDetails.getOtRules().get(tcd.getGridDate());
		
		//Loading RV rule details

		HtgRvRule rvRule = loadRvRuleDetails(tch, crewTimeCardHtgDetails, tcd, elapsedHours);
		
		
		
		
		if (STR_NONE.equalsIgnoreCase(rvRule.getRuleName())) {
			return;
		}

		BigDecimal inTime = tcd.getTimeIn();
		//BigDecimal inTime = tcd.getTimeIn().compareTo(HOURS_12)<0 ? tcd.getTimeIn() : tcd.getTimeIn().subtract(HOURS_12);
		BigDecimal restTime = BigDecimal.ZERO;
		restTime = HOURS_24.subtract(prevDayTimeout); 
		//restTime = prevDayTimeout.compareTo(HOURS_12)>0 ? HOURS_24.subtract(prevDayTimeout) : HOURS_12.subtract(prevDayTimeout); 
		additionalGross = BigDecimal.ZERO;
		BigDecimal invadedGross = BigDecimal.ZERO;
		

		if ((rvRule.getIsPortalToPortal() == 1 || rvRule.getIsIncludeTravelAm() == 1)) {
			if (tcd.getTravelToLeave().compareTo(BigDecimal.ZERO) > 0) {
				inTime = tcd.getTravelToLeave();
			} else if (tcd.getSagMakeUpWardToIn().compareTo(BigDecimal.ZERO) > 0) {
				inTime = tcd.getSagMakeUpWardToIn();
			}
		}

		// Make any AM/PM adjustments. This is used on some of the DGA contracts
		if (rvRule.getPmAdjustmentHours().compareTo(BigDecimal.ZERO) > 0) {
			restTime = restTime.add(rvRule.getPmAdjustmentHours());
			//commonDao.saveAPILog("checkForRestViolations", "Adjustment Hrs - "+tcd.getTimecardDayId(),restTime+"", "45482");
		}

		if (rvRule.getAmAdjustmentHours().compareTo(BigDecimal.ZERO) > 0) {
			inTime = inTime.subtract(rvRule.getAmAdjustmentHours());
			//commonDao.saveAPILog("checkForRestViolations", "Adjustment Hrs - "+tcd.getTimecardDayId(),restTime+"", "45482");
		}


		// total rest time >= RV rules rest time
		restTime = restTime.add(inTime);
		//commonDao.saveAPILog("checkForRestViolations", "Adding inTime - "+tcd.getTimecardDayId(),restTime+"", "45482");
		Date currentWorkDate = new Date();
		try {
			sdf.setTimeZone(TimeZone.getDefault());
			currentWorkDate = sdf.parse(tcd.getGridDate());
		} catch (ParseException e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		} 
		if(crewTimeCardHtgDetails.getPrevWorkDate()!= null) {
			Calendar currentCal = Calendar.getInstance();
			currentCal.setTime(currentWorkDate);
			Calendar prevCal = Calendar.getInstance();
			prevCal.setTime(crewTimeCardHtgDetails.getPrevWorkDate());
			int diff=currentCal.get(Calendar.DATE) - prevCal.get(Calendar.DATE);
			diff--;
			restTime = restTime.add(BigDecimal.valueOf(diff*24));
		}
		boolean isWeeklyBandApplied = false;
		//Check week start date and weekly band setup available then get weekly band details from below method
		CrewTimecardDayDto currentDayDto = tch.getTimecardDayList().get(i);
		Map<String, String> weeklyBandDetails = null;
		if(currentDayDto.getGridDate() != null ){
			if(!(currentDayDto.getGridDate().equals(tcd.getStartOfWeek())) || (prevDayTimeout.compareTo(BigDecimal.ZERO) != 0
					|| prevDayMultiplier.compareTo(BigDecimal.ZERO) != 0
					|| prevDayRate.compareTo(BigDecimal.ZERO) != 0)) {
				if(tcd.getGridConsecutiveDay() == 1 && prevDayTimeout.compareTo(BigDecimal.ZERO) != 0) {
					previousConsecutiveDay = crewTimeCardHtgDetails.getConsecutiveDayNum();		
				} 
			}
		}
		CrewTimecardDayDto dto = null;
		int dayCnt=0;
		if(currentDayDto.getGridConsecutiveDay()==1 && prevTcd!=null && prevTcd.getGridConsecutiveDay()==0) {
			for(int j=0; j<tch.getTimecardDayList().size(); j++) {
				dto=tch.getTimecardDayList().get(j);
				if(!"".equalsIgnoreCase(dto.getWorkStatus()) && dto.getWorkStatus().length()>0
						&& dto.getActaulHours().compareTo(BigDecimal.ZERO)>0) {
					if(dayCnt>0 && dto.getGridConsecutiveDay()==1) {
						Integer day = htgCalculationDao.getPrevWeekMaxConsecDay(tch.getBatchId(), tch.getProjectEmployeeId(), tch.getStartOfWeek());
						previousConsecutiveDay = day==null ? 0 : day;
						break;
					}
					break;
				}else {
					dayCnt++;
				}
			}
			
		}
		if(currentDayDto.getGridDate() != null && ( tcd.getGridConsecutiveDay() == 1 
				|| (tcd.getGridConsecutiveDay()==6 && tcd.getGridDayNumber()==7))) {
			
			if(previousConsecutiveDay == 5  || previousConsecutiveDay == 7 ) {
				weeklyBandDetails =  this.getWeeklyBandDetails(rvRule, crewTimeCardHtgDetails, previousConsecutiveDay, restTime, tch, tcd);
			
			}else if (previousConsecutiveDay == 6 || tcd.getGridConsecutiveDay()==6 && tcd.getGridDayNumber()==7) {
				//weekly 5 day band 2 
				CrewTimecardDayDto prevDayTcd = null;
				if(tcd.getGridDayNumber()==7) {
					if(tch.getTimecardDayList().indexOf(tcd)>1) {
						prevDayTcd=tch.getTimecardDayList().get(tch.getTimecardDayList().indexOf(tcd)-1);
						if(prevDayTcd.getGridConsecutiveDay()==0) {
							//commonDao.saveAPILog("checkForRestViolations", "Calc rest time - "+tcd.getTimecardDayId(), restTime+"", "45482");
							weeklyBandDetails =  this.getWeeklyBandDetails(rvRule, crewTimeCardHtgDetails, prevDayTcd.getGridConsecutiveDay(), restTime, tch, tcd);
						}
					}else {
						List<CrewTimecardDayDto> prevWeekDetails=htgCalculationDao.getPrevWeekTcDetials(tcd.getTimecardHeaderId());
						Calendar cal = Calendar.getInstance();
						try {
							cal.setTime(sdf.parse(tcd.getStartOfWeek()));
						}catch (ParseException e) {
							logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
						}
						cal.add(cal.DAY_OF_MONTH, -1);
						String prevWeekLastDay=sdf.format(cal.getTime());
						for(CrewTimecardDayDto crewTimecardDayDto : prevWeekDetails) {
							if( crewTimecardDayDto.getGridDate().compareTo(prevWeekLastDay)==0) {
								prevDayTcd=crewTimecardDayDto;
							}
						}
						if(prevDayTcd!=null)
							weeklyBandDetails =  this.getWeeklyBandDetails(rvRule, crewTimeCardHtgDetails, prevDayTcd.getGridConsecutiveDay(), restTime, tch, tcd);
					}
				}else {
					//weekly 6 day
					final int prevConsecDay=previousConsecutiveDay;
					CrewTimecardDayDto temp = tch.getTimecardDayList().stream().filter(e -> e.getGridConsecutiveDay()==prevConsecDay).findAny().orElse(null);
					if(temp!=null && tch.getTimecardDayList().indexOf(temp)>-1) {
						int index = tch.getTimecardDayList().indexOf(temp)-1==-1 ? 0 : tch.getTimecardDayList().indexOf(temp)-1; 
						CrewTimecardDayDto tempDay=tch.getTimecardDayList().get(index);
						if(tempDay.getGridConsecutiveDay()==5) {
							weeklyBandDetails =  this.getWeeklyBandDetails(rvRule, crewTimeCardHtgDetails, previousConsecutiveDay, restTime, tch, tcd);
						}
					}else {
						
					}
				}
			}
			if(weeklyBandDetails != null && !weeklyBandDetails.isEmpty()) {
				isWeeklyBandApplied = true;
			} else if (restTime.compareTo(rvRule.getDailyBand1()) >= 0) {
				return;
			}
		} else if (restTime.compareTo(rvRule.getDailyBand1()) >= 0) {
			return;
		}
		
		BigDecimal invadedHours = BigDecimal.ZERO;
		if(!isWeeklyBandApplied) {
			if(rvRule.getIsMultiBand()==1) {
				
			}else {
				if (rvRule.getDailyBand3().compareTo(BigDecimal.ZERO) > 0 && restTime.compareTo(rvRule.getDailyBand3()) < 0) {
					ruleDurationDaily = rvRule.getDurationDaily3();
					rulePaymentDaily = rvRule.getPaymentDaily3();
					flat="flat3";
					//invadedHours = rvRule.getDailyBand3().subtract(restTime);
					band = "dailyBand3";
					//increment=
				} else if (rvRule.getDailyBand2().compareTo(BigDecimal.ZERO) > 0 && restTime.compareTo(rvRule.getDailyBand2()) < 0) {
					ruleDurationDaily = rvRule.getDurationDaily2();
					rulePaymentDaily = rvRule.getPaymentDaily2();
					flat="flat2";
					//invadedHours = rvRule.getDailyBand2().subtract(restTime);
					band = "dailyBand2";
				} else if(rvRule.getDailyBand1().compareTo(BigDecimal.ZERO) > 0 && restTime.compareTo(rvRule.getDailyBand1()) < 0){
					ruleDurationDaily = rvRule.getDurationDaily1();
					rulePaymentDaily = rvRule.getPaymentDaily1();
					flat="flat1";
					//invadedHours = rvRule.getDailyBand1().subtract(restTime);
					band = "dailyBand1";
				}
			}
			
			// If rule says no penalty
			if (STR_NONE.equalsIgnoreCase(ruleDurationDaily) || "N/A".equalsIgnoreCase(ruleDurationDaily)) {
				return;
			}
			
			invadedHours = rvRule.getDailyBand1().subtract(restTime);	
		}
		
		// calculate RV
		/*
		 * if(!("REST".equalsIgnoreCase(ruleDurationDaily) ||
		 * "REST DIFF".equalsIgnoreCase(ruleDurationDaily))) {
		 * tcd.setRvCalculatedGross(invadedGross); }
		 */
		
		
		BigDecimal weeklyDuration = BigDecimal.ZERO;
		if(isWeeklyBandApplied && weeklyBandDetails != null) {
			ruleDurationDaily = weeklyBandDetails.get("PENALTY_DUR");
			rulePaymentDaily = weeklyBandDetails.get("PAYMENT");
			flat=weeklyBandDetails.get("FLAT");
			weeklyBandLegth = new BigDecimal(weeklyBandDetails.get("REST"));
			weeklyDuration = new BigDecimal(weeklyBandDetails.get("DURATION"));
			invadedHours = weeklyDuration.subtract(restTime);
			if (rvRule.getIsAllowOverrides() == 1) {
				tcd.setRvHoursOverride(weeklyDuration);
			} else {
				tcd.setRvHoursOverride(BigDecimal.ZERO);
			}
			if (tcd.getRvHoursOverride().compareTo(BigDecimal.ZERO) > 0) {
				invadedHours = invadedHours.add(tcd.getRvHoursOverride().subtract(weeklyDuration));
			}
		} else {
			if (tcd.getRvHoursOverride().compareTo(BigDecimal.ZERO) > 0 && tcd.getRvHoursOverride().compareTo(rvRule.getDailyBand1()) != 0) {
				// RV Band override
				rvOverrideBand1 = tcd.getRvHoursOverride();
			} else {
				rvOverrideBand1 = rvRule.getDailyBand1();

				if (rvRule.getIsAllowOverrides() == 1) {
					tcd.setRvHoursOverride(rvRule.getDailyBand1());
				} else {
					tcd.setRvHoursOverride(BigDecimal.ZERO);
				}
			}

			if (tcd.getRvHoursOverride().compareTo(BigDecimal.ZERO) > 0) {
				invadedHours = invadedHours.add(tcd.getRvHoursOverride().subtract(rvRule.getDailyBand1()));
			}
		}
		
		// Determine rate, multiplier
		getRvBandDetails(tch, crewTimeCardHtgDetails, tcd, rvRule, otRule, ruleDurationDaily, rulePaymentDaily, flat, prevDayMultiplier, prevDayRate, i);
		crewTimeCardHtgDetails.setWeeklyBandApplied(isWeeklyBandApplied);
		

		int bandNum=isWeeklyBandApplied ? 0 : Integer.parseInt(band.substring(9));
		
		if (ruleDurationDaily.equalsIgnoreCase("INVADED") || ruleDurationDaily.equalsIgnoreCase("INVADED R") 
				|| ruleDurationDaily.equalsIgnoreCase("INVADEDD R") || ruleDurationDaily.equalsIgnoreCase("INVADEDDIF")) {
			// INVADED - Penalty calculated on Invaded time
			// INVADED R - Penalty calculated on Invaded time rounded to full
			// hour
			// INVADEDDIF - Penalty calculated on Invaded time minus any paid
			// gross
			// INVADEDD R - Penalty calculated on Invaded time rounded to full
			// hour minus any paid gross

			if(tcd.getRvCalculatedGross().compareTo(BigDecimal.ZERO)==0) {
				if (ruleDurationDaily.equalsIgnoreCase("INVADED R") || ruleDurationDaily.equalsIgnoreCase("INVADEDD R")) {
					invadedHours = invadedHours.setScale(0, RoundingMode.UP);
				}

				// Calculate Additional Gross using Grid
				if (additionalMultiplier.compareTo(new BigDecimal("-1")) == 0) {
					BigDecimal tempHours = invadedHours;
					BigDecimal tempGross = BigDecimal.ZERO;

					// Look-up Multiplier for Day
					List<OtRuleMultiplierDetailDto> otRuleMultiplierList = otRule.getOtRuleMultiplierDetailList();

					if (otRuleMultiplierList != null && !otRuleMultiplierList.isEmpty()) {
						int j = 0;
						OtRuleMultiplierDetailDto otRuleMultiplier = otRuleMultiplierList.get(j);

						while (tempHours.compareTo(BigDecimal.ZERO) > 0) {
							BigDecimal tempMult = otRuleMultiplier.getRuleMultiplier();

							if (rvRule.getRvMultipleCap().compareTo(BigDecimal.ZERO) > 0 && tempMult.compareTo(rvRule.getRvMultipleCap()) > 0) {
								// Cap Multiplier
								tempMult = rvRule.getRvMultipleCap();
								tch.getMessageList().add(new MessageDto(0, "Rest Violation occurred, but penalty multiplier capped on" + tcd.getGridDate()));
							}

							if (otRuleMultiplier.getRuleHours().compareTo(tempHours) >= 0) {
								tempGross = tempHours.multiply(tcd.getHourlyPayRate().multiply(tempMult).divide(NUMBER_100, 6, RoundingMode.HALF_UP));
								additionalGross = additionalGross.add(tempGross);
								break;
							} else {
								tempGross = otRuleMultiplier.getRuleHours().multiply(tcd.getHourlyPayRate().multiply(tempMult).divide(NUMBER_100, 6, RoundingMode.HALF_UP));
								additionalGross = additionalGross.add(tempGross);
								tempHours = tempHours.subtract(otRuleMultiplier.getRuleHours());

								otRuleMultiplier = otRuleMultiplierList.get(++j);
							}
						}
					}

				} else {
					// Use first rate of current day and rule's additional
					// multiplier

					if (additionalMultiplier.compareTo(BigDecimal.ZERO) > 0) {
						additionalGross = invadedHours.multiply(tcd.getTimecardGrossList().get(0).getCalcPayRate()).multiply(additionalMultiplier);
					} else {
						additionalGross = BigDecimal.ZERO;
					}
				}

				if (increment.compareTo(BigDecimal.ONE) != 0 || rvRule.getIsMultiBand() == 1) {
					// Loop through in increments to calculate RV gross
					if(isWeeklyBandApplied && additionalGross.compareTo(BigDecimal.ZERO)==0) {
						invadedGross = calcRvGrossWeekly(invadedHours, tch, crewTimeCardHtgDetails, tcd, rvRule, otRule, weeklyBandDetails,
								ruleDurationDaily, rulePaymentDaily, flat, invadedHours, weeklyDuration, prevDayMultiplier, prevDayRate, i);
					}else {
						invadedGross = calcRvGross(tch, crewTimeCardHtgDetails, tcd, otRule, rvRule, prevDayMultiplier, prevDayRate, i, invadedHours);
					}
					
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
					BigDecimal hourCount = BigDecimal.ZERO;
					BigDecimal grossDiff = BigDecimal.ZERO;
					BigDecimal multCap = BigDecimal.ZERO;
					BigDecimal temp = BigDecimal.ZERO;

					List<TimecardGrossDto> timecardGrossList = tcd.getTimecardGrossList();

					if (timecardGrossList != null && !timecardGrossList.isEmpty()) {
						for (TimecardGrossDto timecardGrossDto : timecardGrossList) {
							if (timecardGrossDto.getPayTypeCode().equalsIgnoreCase(PAY_TYPE_REG_CODE) || timecardGrossDto.getPayTypeCode().equalsIgnoreCase(PAY_TYPE_OREG_CODE)) {
								if (hourCount.add(timecardGrossDto.getHours()).compareTo(invadedHours) >= 0) {
									temp = invadedHours.subtract(hourCount);

									if (rvRule.getRvMultipleCap().compareTo(BigDecimal.ZERO) > 0 
											&& timecardGrossDto.getMultiplier().compareTo(rvRule.getRvMultipleCap()) >= 0) {
										multCap = rvRule.getRvMultipleCap();
									} else {
										multCap = timecardGrossDto.getMultiplier();
									}

									temp = temp.multiply(multCap);
									temp = temp.multiply(timecardGrossDto.getCalcPayRate());
									temp = temp.divide(NUMBER_100).setScale(4, RoundingMode.HALF_UP);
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

					if (invadedGross.compareTo(BigDecimal.ZERO) < 0) {
						invadedGross = BigDecimal.ZERO;
					}

				} else {
					invadedGross = invadedGross.setScale(2, RoundingMode.HALF_UP);
				}
			}else {
				invadedGross=tcd.getRvCalculatedGross();
				invadedHours=tcd.getRvCalculatedHours();
			}
		} else {
			// REST - Penalty calculated on time until a rest period is received
			// REST DIFF - Penalty calculated on time until a rest period is
			// received minus any paid gross
			
			//checkRestBand(bandNum, rvRule, restTime);

			if (!ruleDurationDaily.equalsIgnoreCase("REST") && !ruleDurationDaily.equalsIgnoreCase("REST DIFF")) {
				tch.getMessageList().add(new MessageDto(1, "Invalid Rest Violation Rule, contact System Support - No RV Penalty applied on " + tcd.getGridDate()));
				return;
			}
			if (rvRule.getInterval() > 0 || rvRule.getIsMultiBand() == 1) {
				// Interval specified, calculate based on increments
				if(rvRule.getIsInterval3()==1 && rvRule.getInterval3()>0 && band.contentEquals("dailyBand3")) {
					increment = new BigDecimal(rvRule.getInterval3()).divide(MINUTES_IN_HOUR, 4, RoundingMode.HALF_UP);
					
				}else if (rvRule.getIsInterval2()==1 && rvRule.getInterval2()>0 && band.contentEquals("dailyBand2")) {
					increment = new BigDecimal(rvRule.getInterval2()).divide(MINUTES_IN_HOUR, 4, RoundingMode.HALF_UP);
					
				}else if (rvRule.getIsInterval1()==1 && rvRule.getInterval1()>0 && band.contentEquals("dailyBand1")) {
					increment = new BigDecimal(rvRule.getInterval1()).divide(MINUTES_IN_HOUR, 4, RoundingMode.HALF_UP);
					
				}else if (rvRule.getInterval() > 0) {
					increment = new BigDecimal(rvRule.getInterval()).divide(MINUTES_IN_HOUR, 4, RoundingMode.HALF_UP);
					
				}else {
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
				
				if(isWeeklyBandApplied) {
					invadedGross = calcRvGrossWeekly(invadedHours, tch, crewTimeCardHtgDetails, tcd, rvRule, otRule, weeklyBandDetails,
							ruleDurationDaily, rulePaymentDaily, flat, invadedHours, weeklyDuration, prevDayMultiplier, prevDayRate, i);
				}else {
					invadedGross = calcRvGross(tch, crewTimeCardHtgDetails, tcd, otRule, rvRule, prevDayMultiplier, prevDayRate, i, invadedHours);
				}
				
				if (ruleDurationDaily.equalsIgnoreCase("REST DIFF")) {
					// Only difference
				//	invadedGross = invadedGross.subtract(tcd.getNpAmount().subtract(tcd.getMpAmount()).subtract(tcd.getLongDayAmount()));
					BigDecimal tempGrss = tcd.getTotalGross().subtract(tcd.getNpAmount());
					tempGrss = tempGrss.subtract(tcd.getMpAmount());
					tempGrss = tempGrss.subtract(tcd.getLongDayAmount());

					invadedGross = invadedGross.subtract(tempGrss);
					if (invadedGross.compareTo(BigDecimal.ZERO) < 0) {
						invadedGross = BigDecimal.ZERO;
					}
				}
				if(tcd.getRvCalculatedGross().compareTo(BigDecimal.ZERO)==0) {
					tcd.setRvCalculatedGross(invadedGross);
					tcd.setRvCalculatedHours(invadedHours);
				}
				// Loop through following days until a qualifying "break" in
				// work is found
				for (int j = i + 1; j < 7; j++) {
					CrewTimecardDayDto nextDay = tch.getTimecardDayList().get(j);
					CrewTimecardDayDto previousTcdDay = tch.getTimecardDayList().get(j-1);
					HtgPreviousTcDayDetails previousMultipliers = htgCalculationDao.getPreviousDayMultiplier(previousTcdDay.getTimecardDayId());
					if (previousMultipliers != null) {
						previousDayMultiplier = previousMultipliers.getPrevMultiplier();
						previousDayRate = previousMultipliers.getPrevRate();
					}
					if(nextDay.getRvCalculatedGross().compareTo(BigDecimal.ZERO)==0) {
						BigDecimal nextRestTime = BigDecimal.ZERO;
						BigDecimal nextInTime = nextDay.getTimeIn();
						BigDecimal restPeriod=BigDecimal.ZERO;
						BigDecimal nextOutTime = nextDay.getTimeOut();
						if(nextInTime.compareTo(BigDecimal.ZERO)==0 && nextOutTime.compareTo(BigDecimal.ZERO)==0)
							break;
						nextRestTime = HOURS_24.subtract(tch.getTimecardDayList().get(j-1).getTimeOut());
						
						if ((rvRule.getIsPortalToPortal() == 1 || rvRule.getIsIncludeTravelAm() == 1)) {
							if (nextDay.getTravelToLeave().compareTo(BigDecimal.ZERO) > 0) {
								nextInTime = nextDay.getTravelToLeave();
							} else if (nextDay.getSagMakeUpWardToIn().compareTo(BigDecimal.ZERO) > 0) {
								nextInTime = tch.getTimecardDayList().get(j-1).getSagMakeUpWardToIn();
							}
						}
						if (rvRule.getPmAdjustmentHours().compareTo(BigDecimal.ZERO) > 0) {
							nextRestTime = nextRestTime.add(rvRule.getPmAdjustmentHours());
						}
						if (rvRule.getAmAdjustmentHours().compareTo(BigDecimal.ZERO) > 0) {
							nextInTime = nextInTime.subtract(rvRule.getAmAdjustmentHours());
						}
						nextRestTime = nextRestTime.add(nextInTime);
						restPeriod = checkRestBand(bandNum, rvRule, nextRestTime);
						
						//Rest defined is attained
						if(restPeriod.compareTo(BigDecimal.ZERO)>=0 && nextRestTime.compareTo(restPeriod)>=0) {
							break;
						}
						
						if (!((StringUtils.isBlank(nextDay.getWorkStatus()) || nextDay.getWorkStatus().equalsIgnoreCase(TC_STATUS_WORK) || nextDay.getWorkStatus().contentEquals(TC_STATUS_HOA)) 
								&& nextDay.getTimeOut().compareTo(BigDecimal.ZERO) != 0) && restPeriod.compareTo(BigDecimal.ZERO)==0) {
							// If next day is not actual day.
							break;
						}

						BigDecimal temp = tch.getTimecardDayList().get(j - 1).getTimeOut().add(rvOverrideBand1);
						temp = temp.subtract(HtgConstants.HOURS_24);

						if (temp.compareTo(nextDay.getTimeIn()) <= 0) {
							// OK Break Found
							break;
						}
						
						if (rvRule.getIsCalcOnElapsed() == 0) {
							// Actual Hours, but not including any Deficit time added to
							// reach guarantee
							invadedHours = nextDay.getActaulHours().subtract(nextDay.getDeficitHours());
						} else {
							// Used in DGA contracts
							invadedHours = nextDay.getElapsedHours();
						}

						BigDecimal tempInvadedGross = BigDecimal.ZERO;
						if(isWeeklyBandApplied) {
							tempInvadedGross = calcRvGrossWeekly(invadedHours, tch, crewTimeCardHtgDetails, tcd, rvRule, otRule, weeklyBandDetails,
									ruleDurationDaily, rulePaymentDaily, flat, invadedHours, weeklyDuration, previousDayMultiplier, previousDayRate, i);
						}else {
							tempInvadedGross = calcRvGross(tch, crewTimeCardHtgDetails, tcd, otRule, rvRule, previousDayMultiplier, previousDayRate, i, invadedHours);
						}
						
						if (ruleDurationDaily.equalsIgnoreCase("REST DIFF")) {
							// Only difference
							temp = nextDay.getTotalGross().subtract(nextDay.getNpAmount());
							temp = temp.subtract(nextDay.getMpAmount());
							temp = temp.subtract(nextDay.getLongDayAmount());

							tempInvadedGross = tempInvadedGross.subtract(temp);
						}
						
						if (tempInvadedGross.compareTo(BigDecimal.ZERO) > 0) {
							nextDay.setForceAlreadyProcessed(1);

							invadedHours = invadedHours.setScale(4, RoundingMode.HALF_UP);
							tempInvadedGross = tempInvadedGross.setScale(2, RoundingMode.HALF_UP);
							
							nextDay.setRvCalculatedGross(tempInvadedGross);
							nextDay.setRvCalculatedHours(invadedHours);
							tch.getTimecardDayList().get(j).setRvCalculatedGross(nextDay.getRvCalculatedGross());
							tch.getTimecardDayList().get(j).setRvCalculatedHours(nextDay.getRvCalculatedHours());
						}
					}
				}
			} else {
				// No Interval specified, calculate based on complete days
				invadedHours = tcd.getActaulHours();
				
				BigDecimal gaurHours = tch.getGuaranteeHours();
				
				if (tcd.getGuaranteeHours().compareTo(BigDecimal.ZERO) > 0) {
					gaurHours = tcd.getGuaranteeHours(); 
				}
				
				// If guar hours are more than worked hours
				if (gaurHours.compareTo(BigDecimal.ZERO) > 0 && gaurHours.compareTo(invadedHours) > 0) {
					invadedHours = gaurHours;
				}

				if(tcd.getRvCalculatedGross().compareTo(BigDecimal.ZERO)==0) {
					invadedGross = invadedHours.multiply(rate);

					if (additionalMultiplier.compareTo(BigDecimal.ZERO) <= 0) {
						invadedGross = invadedGross.multiply(multiplier).setScale(2, RoundingMode.HALF_UP);
					} else {
						multiplier = multiplier.add(additionalMultiplier);
						invadedGross = invadedGross.multiply(multiplier).setScale(2, RoundingMode.HALF_UP);
					}
					
					if (ruleDurationDaily.equalsIgnoreCase("REST DIFF")) {
						// Only difference
						BigDecimal temp = tcd.getTotalGross().subtract(tcd.getMpAmount());
						temp  = temp.subtract(tcd.getNpAmount());
						temp  = temp.subtract(tcd.getLongDayAmount());
						invadedGross = invadedGross.subtract(temp);

						if (invadedGross.compareTo(BigDecimal.ZERO) < 0) {
							invadedGross = BigDecimal.ZERO;
						}else{
							tcd.setRvCalculatedGross(invadedGross);
							tcd.setRvCalculatedHours(invadedHours);
						}
					}
				}else {
					invadedGross=tcd.getRvCalculatedGross();
				}
				

				// Loop through following days until a qualifying "break" in
				// work is found
				for (int j = i + 1; j < 7; j++) {
					CrewTimecardDayDto nextDay = tch.getTimecardDayList().get(j);
					CrewTimecardDayDto previousDayDto = tch.getTimecardDayList().get(j-1);
					HtgPreviousTcDayDetails previousMultipliers = htgCalculationDao.getPreviousDayMultiplier(previousDayDto.getTimecardDayId());
					if(previousMultipliers!=null){
						previousDayMultiplier = previousMultipliers.getPrevMultiplier();
						previousDayRate = previousMultipliers.getPrevRate();
					}
					getRvBandDetails(tch, crewTimeCardHtgDetails, nextDay, rvRule, otRule, ruleDurationDaily, rulePaymentDaily, flat, previousDayMultiplier, previousDayRate, i);
					if (additionalMultiplier.compareTo(BigDecimal.ZERO) >= 0) {
						multiplier=multiplier.add(additionalMultiplier);
					}
					if(nextDay.getRvCalculatedGross().compareTo(BigDecimal.ZERO)==0) {
						BigDecimal nextRestTime = BigDecimal.ZERO;
						BigDecimal nextInTime = nextDay.getTimeIn();
						BigDecimal restPeriod=BigDecimal.ZERO;
						BigDecimal nextOutTime = nextDay.getTimeOut();
						if(nextInTime.compareTo(BigDecimal.ZERO)==0 && nextOutTime.compareTo(BigDecimal.ZERO)==0)
							break;
						nextRestTime = HOURS_24.subtract(tch.getTimecardDayList().get(j-1).getTimeOut());
						
						if ((rvRule.getIsPortalToPortal() == 1 || rvRule.getIsIncludeTravelAm() == 1)) {
							if (nextDay.getTravelToLeave().compareTo(BigDecimal.ZERO) > 0) {
								nextInTime = nextDay.getTravelToLeave();
							} else if (nextDay.getSagMakeUpWardToIn().compareTo(BigDecimal.ZERO) > 0) {
								nextInTime = tch.getTimecardDayList().get(j-1).getSagMakeUpWardToIn();
							}
						}
						if (rvRule.getPmAdjustmentHours().compareTo(BigDecimal.ZERO) > 0) {
							nextRestTime = nextRestTime.add(rvRule.getPmAdjustmentHours());
						}
						if (rvRule.getAmAdjustmentHours().compareTo(BigDecimal.ZERO) > 0) {
							nextInTime = nextInTime.subtract(rvRule.getAmAdjustmentHours());
						}
						nextRestTime = nextRestTime.add(nextInTime);
						restPeriod = checkRestBand(bandNum, rvRule, nextRestTime);
						
						if (!((StringUtils.isBlank(nextDay.getWorkStatus()) || nextDay.getWorkStatus().equalsIgnoreCase(TC_STATUS_WORK) || nextDay.getWorkStatus().contentEquals(TC_STATUS_HOA)) 
								&& nextDay.getTimeOut().compareTo(BigDecimal.ZERO) != 0) || restPeriod.compareTo(BigDecimal.ZERO)==0) {
							// If next day is not actual day.
							break;
						}

						BigDecimal temp = tch.getTimecardDayList().get(j - 1).getTimeOut().add(rvOverrideBand1);
						temp = temp.subtract(HtgConstants.HOURS_24);

						if (temp.compareTo(nextDay.getTimeIn()) <= 0) {
							// OK Break Found
							break;
						}

						BigDecimal invadedHours2 = nextDay.getActaulHours();
						BigDecimal nextDayGuarHours = nextDay.getGuaranteeHours().compareTo(BigDecimal.ZERO) > 0 ? nextDay.getGuaranteeHours() : tch.getGuaranteeHours();
						
						if (invadedHours2.compareTo(nextDayGuarHours) < 0) {
							invadedHours2 = nextDayGuarHours;
						}
						
						BigDecimal invadedGross2 = invadedHours2;

						invadedGross2 = invadedGross2.multiply(rate);
						invadedGross2 = invadedGross2.multiply(multiplier).setScale(2, RoundingMode.HALF_UP);

						if (ruleDurationDaily.equalsIgnoreCase("REST DIFF")) {
							// Only difference
							temp = nextDay.getTotalGross().subtract(nextDay.getNpAmount());
							temp = temp.subtract(nextDay.getMpAmount());
							temp = temp.subtract(nextDay.getLongDayAmount());
							
							invadedGross2 = invadedGross2.subtract(temp);
						}

						if (invadedGross2.compareTo(BigDecimal.ZERO) > 0) {
							nextDay.setForceAlreadyProcessed(1);

							invadedHours2 = invadedHours2.setScale(4, RoundingMode.HALF_UP);
							nextDay.setRvCalculatedHours(invadedHours2);
							
							nextDay.setRvHours(invadedHours2);

							invadedGross2 = invadedGross2.setScale(2, RoundingMode.HALF_UP);

							if (rvRule.getRvTotalCap().compareTo(BigDecimal.ZERO) == 0 || rvRule.getRvTotalCap().compareTo(invadedGross2) >= 0) {
								nextDay.setRvCalculatedGross(invadedGross2);
							} else {
								nextDay.setRvCalculatedGross(rvRule.getRvTotalCap());
							}
						}
						tch.getTimecardDayList().get(j).setRvCalculatedGross(nextDay.getRvCalculatedGross());
						tch.getTimecardDayList().get(j).setRvCalculatedHours(nextDay.getRvCalculatedHours());
					}
				}
			}
		}
		
		if (invadedGross.compareTo(BigDecimal.ZERO) > 0) {
			if(("REST".equalsIgnoreCase(ruleDurationDaily) || "REST DIFF".equalsIgnoreCase(ruleDurationDaily))
					&& tcd.getRvCalculatedGross().compareTo(BigDecimal.ZERO)>0) {
				tcd.getRvCalculatedGross().setScale(4, RoundingMode.HALF_UP);
				tcd.getRvCalculatedHours().setScale(4, RoundingMode.HALF_UP);
			}else {
				invadedHours = invadedHours.setScale(4, RoundingMode.HALF_UP);
				invadedGross = invadedGross.setScale(2, RoundingMode.HALF_UP);

				tcd.setRvCalculatedHours(invadedHours);
			}			
			if (rvRule.getRvTotalCap().compareTo(BigDecimal.ZERO) == 0 || rvRule.getRvTotalCap().compareTo(invadedGross) >= 0) {
				if(("REST".equalsIgnoreCase(ruleDurationDaily) || "REST DIFF".equalsIgnoreCase(ruleDurationDaily))
				) {
					if(tcd.getRvCalculatedGross().compareTo(BigDecimal.ZERO)==0) {
						tcd.setRvCalculatedGross(invadedGross);
					}
				}else {
					tcd.setRvCalculatedGross(invadedGross);
				}
			} else {
				tcd.setRvCalculatedGross(rvRule.getRvTotalCap());
				tch.getMessageList().add(new MessageDto(0, "Rest Violation occurred, but penalty capped on " + tcd.getGridDate()));
			}
			
			if (rvRule.getIsAllowOverrides() == 1) {
				if (tcd.getRvHoursOverride().compareTo(BigDecimal.ZERO) == 0) {
					tcd.setRvHoursOverride(rvRule.getDailyBand1());
				}
			}
			if(isWeeklyBandApplied) {
				tcd.setRvHours(crewTimeCardHtgDetails.getWeeklyDuration());
				tcd.setRvCalculatedHours(crewTimeCardHtgDetails.getWeeklyDuration());
			} else {
				BigDecimal rvHours = band.equalsIgnoreCase("dailyBand3") ? rvRule.getDailyBand3() :(
						band.equalsIgnoreCase("dailyBand2") ? rvRule.getDailyBand2() : rvRule.getDailyBand1());
				tcd.setRvHours(rvHours);
			}

		} else {
			tch.getMessageList().add(new MessageDto(0, "Rest Violation occurred, but penalty calculated to zero or less on " + tcd.getGridDate()));
			return;
		}
	}
	
	private BigDecimal checkRestBand(Integer bandNum, HtgRvRule rvRule, BigDecimal restTime) {
		BigDecimal restPeriod=BigDecimal.ZERO;
		BigDecimal refBandHrs;
		if(bandNum-1==2) {
			refBandHrs=rvRule.getDailyBand3();
			restPeriod=rvRule.getRestPeriod3();
		}else if (bandNum-1==1) {
			refBandHrs=rvRule.getDailyBand2();
			restPeriod=rvRule.getRestPeriod2();
		}else {
			refBandHrs=rvRule.getDailyBand1();
			restPeriod=rvRule.getRestPeriod1();
		}
		
		if((restTime.compareTo(refBandHrs)>=0 && restTime.compareTo(restPeriod)<0)) {
			switch (bandNum) {
			case 2:
				if(rvRule.getRestPeriod2().compareTo(BigDecimal.ZERO)>0 && restTime.compareTo(rvRule.getRestPeriod2())<0
						&& restTime.compareTo(rvRule.getDailyBand1())<0){
					ruleDurationDaily = rvRule.getDurationDaily2();
					rulePaymentDaily = rvRule.getPaymentDaily2();
					flat="flat2";
					//invadedHours = rvRule.getDailyBand2().subtract(restTime);
					restPeriod=rvRule.getRestPeriod2();
					band = "dailyBand2";
				}
				break;	
				
			case 3:
				if(rvRule.getRestPeriod3().compareTo(BigDecimal.ZERO)>0 && restTime.compareTo(rvRule.getRestPeriod3())<0
						&& restTime.compareTo(rvRule.getDailyBand1())<0) {
					ruleDurationDaily = rvRule.getDurationDaily3();
					rulePaymentDaily = rvRule.getPaymentDaily3();
					flat="flat3";
					//invadedHours = rvRule.getDailyBand2().subtract(restTime);
					restPeriod=rvRule.getRestPeriod3();
					band = "dailyBand3";
				}
				break;
			}
		}else {
			restPeriod=BigDecimal.ZERO;
		}
		
		return restPeriod;
	}

	private BigDecimal calcRvGrossWeekly(BigDecimal invadedHours,CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails, CrewTimecardDayDto tcd,  HtgRvRule rvRule, HtgOtRule otRule, 
				Map<String, String> weeklyBandDetails, String ruleDurationDaily2, String rulePaymentDaily2, String flat2, BigDecimal weeklyBandLegth2, BigDecimal weeklyDuration, 
				BigDecimal previousDayMultiplier, BigDecimal previousDayRate, int i) {
		
		BigDecimal tempHours = invadedHours;
		BigDecimal invadedGross = BigDecimal.ZERO;
		weeklyDuration = htgDetails.getWorkedHours();
		//commonDao.saveAPILog("calcRvGrossWeekly", "invadedHours - "+tcd.getTimecardDayId(), tempHours+"", "45482");
		if (tempHours.compareTo(BigDecimal.ZERO) > 0) {
			
			while (tempHours.compareTo(BigDecimal.ZERO) > 0) {
				//getRvBandDetails(tch, htgDetails, tcd, rvRule, otRule, ruleDurationDaily, rulePaymentDaily, flat, previousDayMultiplier, previousDayRate, i);
				tempHours = tempHours.subtract(increment);
				BigDecimal temp = increment.multiply(rate);
				
				if (additionalMultiplier.compareTo(BigDecimal.ZERO) > 0) {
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
		//commonDao.saveAPILog("calcRvGrossWeekly", "gross caluculated - "+tcd.getTimecardDayId(), invadedGross+"|"+multiplier, "45482");
		return invadedGross.setScale(2, RoundingMode.HALF_UP);
		/*********************************************
		
		
		if(weeklyBandLegth.compareTo(BigDecimal.ZERO) > 0) {
			
			if(weeklyDuration.compareTo(weeklyBandLegth) > 0) {
				invadedGross = weeklyBandLegth.multiply( multiplier).multiply(rate);
				weeklyDuration = weeklyBandLegth;
			} else {
				invadedGross = htgDetails.getWorkedHours().multiply( multiplier).multiply(rate);
			}
			
		} else {
			invadedGross = htgDetails.getWorkedHours().multiply(multiplier).multiply(rate);
		}
		htgDetails.setWeeklyDuration(weeklyDuration);
		----------------------
		BigDecimal runningTotal = BigDecimal.ZERO;
		BigDecimal bandHours = BigDecimal.ZERO;
		BigDecimal invadedGross = BigDecimal.ZERO;

		if (rvRule.getDailyBand1().compareTo(BigDecimal.ZERO) != 0
				&& rvRule.getDailyBand2().compareTo(new BigDecimal("99.00")) != 0
				&& rvRule.getDailyBand2().compareTo(rvRule.getDailyBand1()) < 0 && rvRule.getIsMultiBand() == 1) {
			bandHours = rvRule.getDailyBand1().subtract(rvRule.getDailyBand2());
			System.out.println(increment); ;//= new BigDecimal(rvRule.getInterval2()).divide(MINUTES_IN_HOUR, 4, RoundingMode.HALF_UP);
		}

		if (tempHours.compareTo(BigDecimal.ZERO) > 0) {
			// Loop through invaded time in penalty increments, i.e. 30 minutes

			while (tempHours.compareTo(BigDecimal.ZERO) > 0) {
				if (rvRule.getIsMultiBand() == 1 && bandHours.compareTo(BigDecimal.ZERO) > 0) {
					runningTotal = runningTotal.add(increment);

					if (runningTotal.compareTo(bandHours) > 0) {
						if (rvRule.getDailyBand3().compareTo(BigDecimal.ZERO) != 0 
								&& rvRule.getDailyBand3().compareTo(NUMBER_99) != 0 
								&& rvRule.getDailyBand3().compareTo(rvRule.getDailyBand1()) < 0 
								&& rvRule.getDailyBand1().subtract(rvRule.getDailyBand3()).compareTo(bandHours) > 0) {
							bandHours = rvRule.getDailyBand1().subtract(rvRule.getDailyBand3());

							if (rvRule.getDailyBand2().compareTo(BigDecimal.ZERO) != 0 && rvRule.getDailyBand2().compareTo(NUMBER_99) != 0) {
								rulePaymentDaily = rvRule.getPaymentDaily2();
								ruleDurationDaily = rvRule.getDurationDaily2();
							} else {
								rulePaymentDaily = rvRule.getPaymentDaily1();
								ruleDurationDaily = rvRule.getDurationDaily1();
							}
						} else {
							bandHours = NUMBER_999;

							if (rvRule.getDailyBand3().compareTo(BigDecimal.ZERO) != 0 && rvRule.getDailyBand3().compareTo(NUMBER_99) != 0) {
								rulePaymentDaily = rvRule.getPaymentDaily3();
								ruleDurationDaily = rvRule.getDurationDaily3();
							} else if (rvRule.getDailyBand2().compareTo(BigDecimal.ZERO) != 0 && rvRule.getDailyBand2().compareTo(NUMBER_99) != 0) {
								rulePaymentDaily = rvRule.getPaymentDaily2();
								ruleDurationDaily = rvRule.getDurationDaily2();
							} else {
								rulePaymentDaily = rvRule.getPaymentDaily1();
								ruleDurationDaily = rvRule.getDurationDaily1();
							}
						}

						// reset multiplier/rate when band change
						getRvBandDetails(tch, htgDetails, tcd, rvRule, otRule, ruleDurationDaily, rulePaymentDaily, flat, previousDayMultiplier, previousDayRate, i);
					}
				}

				
		}
		
		//********************************************/
		
		
	}

	private Map<String, String> getWeeklyBandDetails(HtgRvRule rvRule, CrewTimeCardHtgDetails crewTimeCardHtgDetails,
			int consecutiveDay, BigDecimal restTime, CrewTimecardHeaderDto tch, CrewTimecardDayDto tcd) {
		Map<String, String> detailsMap = new HashMap<String, String>();
		BigDecimal weekly7Duration = BigDecimal.ZERO;
		BigDecimal weekly6Duration = BigDecimal.ZERO;
		BigDecimal weekly5Duration2 = BigDecimal.ZERO;
		BigDecimal weekly5Duration1 = BigDecimal.ZERO;
		if(rvRule.getWeekly7DayBandDuration() != null && !rvRule.getWeekly7DayBandDuration().isEmpty()) {
			weekly7Duration = new BigDecimal(rvRule.getWeekly7DayBandDuration());
		}
		if(rvRule.getWeekly6DayBandDuration() != null && !rvRule.getWeekly6DayBandDuration().isEmpty()) {
			weekly6Duration = new BigDecimal(rvRule.getWeekly6DayBandDuration());
		}
		if(rvRule.getWeekly5DayBand2Duration() != null && !rvRule.getWeekly5DayBand2Duration().isEmpty()) {
			weekly5Duration2 = new BigDecimal(rvRule.getWeekly5DayBand2Duration());
		}	
		if(rvRule.getWeekly5DayBand1Duration() != null && !rvRule.getWeekly5DayBand1Duration().isEmpty()) {
			weekly5Duration1 =   new BigDecimal(rvRule.getWeekly5DayBand1Duration());
		}
		int limit=0;
		if(consecutiveDay==5) {
			for(CrewTimecardDayDto dto : tch.getTimecardDayList()) {
				if(!"".equalsIgnoreCase(dto.getWorkStatus()) && dto.getWorkStatus().length()>0) {
					if(dto.getGridConsecutiveDay()==1) {
						limit=consecutiveDay;
					}else {
						limit=tch.getTimecardDayList().get(0).getGridConsecutiveDay()-1;
					}
					break;
				}
			}
		}
				
		Integer consecDaycnt=htgCalculationDao.getConsecutiveDaysCount(tch.getTimecardHeaderId(), tch.getProjectEmployeeId(), limit);
		consecDaycnt=CommonUtil.nullCheck(consecDaycnt);
		SimpleDateFormat sdf = new SimpleDateFormat(DATE_FORMAT);
		Date currentDate;
		try {			
			currentDate = sdf.parse(tcd.getGridDate());
			for(CrewTimecardDayDto day : tch.getTimecardDayList()) {
				if(sdf.parse(day.getGridDate()).compareTo(currentDate) < 0) {
					if(day.getGridDayNumber()!=0) {
						consecDaycnt=consecDaycnt+day.getGridDayNumber();
					}else {
						break;
					}
				}
			}
		} catch (ParseException e1) {
			// TODO Auto-generated catch block
			ExceptionUtils.getStackTrace(e1);
		}
		
		
		if(consecutiveDay == 7 && weekly7Duration.compareTo(restTime) > 0 && consecDaycnt==28) {
			detailsMap.put("DURATION", String.valueOf(rvRule.getWeekly7DayBandDuration()));
			detailsMap.put("PENALTY_DUR", rvRule.getWeekly7DayPenaltyDur());
			detailsMap.put("PAYMENT", String.valueOf(rvRule.getWeekly7DayBandPayment()));
			detailsMap.put("REST", String.valueOf(rvRule.getWeekly7DayBandLength()));
			detailsMap.put("FLAT", "weeklyflat4");
		} else if(consecutiveDay == 6 && weekly6Duration.compareTo(restTime) > 0 && consecDaycnt==21) {
			detailsMap.put("DURATION", String.valueOf(rvRule.getWeekly6DayBandDuration()));
			detailsMap.put("PENALTY_DUR", rvRule.getWeekly6DayPenaltyDur());
			detailsMap.put("PAYMENT", String.valueOf(rvRule.getWeekly6DayBandPayment()));
			detailsMap.put("REST", String.valueOf(rvRule.getWeekly6DayBandLength()));
			detailsMap.put("FLAT", "weeklyflat3");
		} else if((consecutiveDay == 0 && tcd.getGridConsecutiveDay()==6)&& weekly5Duration2.compareTo(restTime) > 0 && consecDaycnt==15) {
			detailsMap.put("DURATION", String.valueOf(rvRule.getWeekly5DayBand2Duration()));
			detailsMap.put("PENALTY_DUR", rvRule.getWeekly5Day2PenaltyDur());
			detailsMap.put("PAYMENT", String.valueOf(rvRule.getWeekly5DayBand2Payment()));
			detailsMap.put("REST", String.valueOf(rvRule.getWeekly5DayBand2Length()));
			detailsMap.put("FLAT", "weeklyflat2");
		} else if(consecutiveDay == 5 && weekly5Duration2.compareTo(restTime) > 0 && consecDaycnt==15) {
			detailsMap.put("DURATION", String.valueOf(rvRule.getWeekly5DayBand2Duration()));
			detailsMap.put("PENALTY_DUR", rvRule.getWeekly5Day2PenaltyDur());
			detailsMap.put("PAYMENT", String.valueOf(rvRule.getWeekly5DayBand2Payment()));
			detailsMap.put("REST", String.valueOf(rvRule.getWeekly5DayBand2Length()));
			detailsMap.put("FLAT", "weeklyflat2");
		} else if(consecutiveDay == 5 && weekly5Duration1.compareTo(restTime) > 0 && consecDaycnt==15){
			detailsMap.put("DURATION", String.valueOf(rvRule.getWeekly5DayBand1Duration()));
			detailsMap.put("PENALTY_DUR", rvRule.getWeekly5Day1PenaltyDur());
			detailsMap.put("PAYMENT", String.valueOf(rvRule.getWeekly5DayBand1Payment()));
			detailsMap.put("REST", String.valueOf(rvRule.getWeekly5DayBand1Length()));
			detailsMap.put("FLAT", "weeklyflat1");
		}
		return detailsMap;
	}

	private BigDecimal calcRvGross(CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails, CrewTimecardDayDto tcd,
			HtgOtRule otRule, HtgRvRule rvRule, BigDecimal previousDayMultiplier, BigDecimal previousDayRate, int i,
			BigDecimal invadedHours) {

		BigDecimal tempHours = invadedHours;
		BigDecimal runningTotal = BigDecimal.ZERO;
		BigDecimal bandHours = BigDecimal.ZERO;
		BigDecimal invadedGross = BigDecimal.ZERO;

		if (rvRule.getDailyBand1().compareTo(BigDecimal.ZERO) != 0
				&& rvRule.getDailyBand2().compareTo(new BigDecimal("99.00")) != 0
				&& rvRule.getDailyBand2().compareTo(rvRule.getDailyBand1()) < 0 && rvRule.getIsMultiBand() == 1) {
			bandHours = rvRule.getDailyBand1().subtract(rvRule.getDailyBand2());
			System.out.println(increment); ;//= new BigDecimal(rvRule.getInterval2()).divide(MINUTES_IN_HOUR, 4, RoundingMode.HALF_UP);
		}

		if (tempHours.compareTo(BigDecimal.ZERO) > 0) {
			// Loop through invaded time in penalty increments, i.e. 30 minutes

			while (tempHours.compareTo(BigDecimal.ZERO) > 0) {
				if (rvRule.getIsMultiBand() == 1 && bandHours.compareTo(BigDecimal.ZERO) > 0) {
					runningTotal = runningTotal.add(increment);

					if (runningTotal.compareTo(bandHours) > 0) {
						if (rvRule.getDailyBand3().compareTo(BigDecimal.ZERO) != 0 
								&& rvRule.getDailyBand3().compareTo(NUMBER_99) != 0 
								&& rvRule.getDailyBand3().compareTo(rvRule.getDailyBand1()) < 0 
								&& rvRule.getDailyBand1().subtract(rvRule.getDailyBand3()).compareTo(bandHours) > 0) {
							bandHours = rvRule.getDailyBand1().subtract(rvRule.getDailyBand3());

							if (rvRule.getDailyBand2().compareTo(BigDecimal.ZERO) != 0 && rvRule.getDailyBand2().compareTo(NUMBER_99) != 0) {
								rulePaymentDaily = rvRule.getPaymentDaily2();
								ruleDurationDaily = rvRule.getDurationDaily2();
							} else {
								rulePaymentDaily = rvRule.getPaymentDaily1();
								ruleDurationDaily = rvRule.getDurationDaily1();
							}
						} else {
							bandHours = NUMBER_999;

							if (rvRule.getDailyBand3().compareTo(BigDecimal.ZERO) != 0 && rvRule.getDailyBand3().compareTo(NUMBER_99) != 0) {
								rulePaymentDaily = rvRule.getPaymentDaily3();
								ruleDurationDaily = rvRule.getDurationDaily3();
							} else if (rvRule.getDailyBand2().compareTo(BigDecimal.ZERO) != 0 && rvRule.getDailyBand2().compareTo(NUMBER_99) != 0) {
								rulePaymentDaily = rvRule.getPaymentDaily2();
								ruleDurationDaily = rvRule.getDurationDaily2();
							} else {
								rulePaymentDaily = rvRule.getPaymentDaily1();
								ruleDurationDaily = rvRule.getDurationDaily1();
							}
						}

						// reset multiplier/rate when band change
						getRvBandDetails(tch, htgDetails, tcd, rvRule, otRule, ruleDurationDaily, rulePaymentDaily, flat, previousDayMultiplier, previousDayRate, i);
					}
				}

				tempHours = tempHours.subtract(increment);
				BigDecimal temp = increment.multiply(rate);

				if (additionalMultiplier.compareTo(BigDecimal.ZERO) > 0) {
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
	
	
	

	private void getRvBandDetails(CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails, CrewTimecardDayDto tcd,
			HtgRvRule rvRule, HtgOtRule otRule, String ruleDurationDaily, String rulePaymentDaily, String flat,
			BigDecimal previousDayMultiplier, BigDecimal previousDayRate, int i) {

		if ((rulePaymentDaily.endsWith("X") || rulePaymentDaily.endsWith("x")) && !rulePaymentDaily.startsWith(RULE_PAYMENT_DAILY_PREV)) {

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
					
					if (tch.getRateUnit().equals("W") && tch.getGuaranteeDays() > 0) {
						rate = tch.getNegotiationRate().divide(new BigDecimal(tch.getGuaranteeDays()));
					}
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
				
				if (tcd.getHourlyScaleRate().compareTo(BigDecimal.ZERO) > 0 || tch.getHourlyScaleRate().compareTo(BigDecimal.ZERO) > 0) {
					if (tcd.getHourlyScaleRate().compareTo(BigDecimal.ZERO) > 0) {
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
				multiplier = new BigDecimal(rulePaymentDaily.substring(3, rulePaymentDaily.length() - 1)).divide(NUMBER_100, 4, RoundingMode.HALF_UP);

				getRatesForRestViolations(tch, htgDetails, tcd, i, true);
				// TODO: Get functionality of getting rate
			} else if (rulePaymentDaily.length() > 4 && rulePaymentDaily.substring(0, 3).equals("NEG")) {
				multiplier = new BigDecimal(rulePaymentDaily.substring(4, rulePaymentDaily.length() - 1)).divide(NUMBER_100, 4, RoundingMode.HALF_UP);
				getRatesForRestViolations(tch, htgDetails, tcd, i, false);
			} else if (rulePaymentDaily.length() > 3 && rulePaymentDaily.substring(0, 2).equals("SC")) {
				multiplier = new BigDecimal(rulePaymentDaily.substring(3, rulePaymentDaily.length() - 1)).divide(NUMBER_100, 4, RoundingMode.HALF_UP);
                rate = tcd.getScaleRate();
			} else {

				// TODO - Invalid Rest Violation Rule, contact System Support -
				// No RV Penalty applied on
				return;
			}
		} else if (rulePaymentDaily.equals("flat")) {
			// Penality is flat
			multiplier = new BigDecimal("1.00");
			
			if (!flat.isEmpty() && flat.equals("flat1")) {
				rate = rvRule.getFlat1();
			}
			if (!flat.isEmpty() && flat.equals("flat2")) {
				rate = rvRule.getFlat2();
			}
			if (!flat.isEmpty() && flat.equals("flat3")) {
				rate = rvRule.getFlat3();
			}
			
			
			if (!flat.isEmpty() && flat.equals("weeklyflat1")) {
				rate = rvRule.getWeeklyflat1();
			}
			if (!flat.isEmpty() && flat.equals("weeklyflat2")) {
				rate = rvRule.getWeeklyflat2();
			}
			if (!flat.isEmpty() && flat.equals("weeklyflat3")) {
				rate = rvRule.getWeeklyflat3();
			}
			if (!flat.isEmpty() && flat.equals("weeklyflat4")) {
				rate = rvRule.getWeeklyflat4();
			}

		}  else if (rulePaymentDaily.startsWith(RULE_PAYMENT_DAILY_PREV)) {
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
				if (htgDetails.getPreviousGross().compareTo(BigDecimal.ZERO) > 0) {
					multiplier = htgDetails.getPreviousDayMultiplier();
					rate = htgDetails.getPreviousDayRate();
				}
			} else {
				multiplier = previousDayMultiplier;
				rate = previousDayRate;
			}

			// Get extended Multiplier
			multiplier = getPremiumOTMultiplierExtended(htgDetails, tcd, multiplier.divide(NUMBER_100, 4, RoundingMode.HALF_UP), i);

			if (subtractMultiplier.compareTo(BigDecimal.ZERO) != 0 && multiplier.compareTo(BigDecimal.ONE) > 0) {
				multiplier = multiplier.subtract(subtractMultiplier);
			}

			if (rulePaymentDaily.startsWith("PREVXGRD+")) {
				// Use first multiplier of current day.
				multiplier = multiplier.multiply(tcd.getTimecardGrossList().get(0).getMultiplier().divide(NUMBER_100, 4, RoundingMode.HALF_UP));
				multiplier = multiplier.add(additionalMultiplier);
				additionalMultiplier = BigDecimal.ZERO;

			}
		} else {
			// TODO: Error message
			return;
		}

		// Get interval information
		if(rvRule.getIsInterval3()==1 && rvRule.getInterval3()>0 && band.contentEquals("dailyBand3")) {
			increment = new BigDecimal(rvRule.getInterval3()).divide(new BigDecimal("60.00"), 4, RoundingMode.HALF_UP);
		}else if (rvRule.getIsInterval2()==1 && rvRule.getInterval2()>0 && band.contentEquals("dailyBand2")) {
			increment = new BigDecimal(rvRule.getInterval2()).divide(new BigDecimal("60.00"), 4, RoundingMode.HALF_UP);
		}else if (rvRule.getIsInterval1()==1 && rvRule.getInterval1()>0 && band.contentEquals("dailyBand1")) {
			increment = new BigDecimal(rvRule.getInterval1()).divide(new BigDecimal("60.00"), 4, RoundingMode.HALF_UP);
		}else if (new BigDecimal(rvRule.getInterval()).compareTo(BigDecimal.ZERO) > 0) {
			increment = new BigDecimal(rvRule.getInterval()).divide(new BigDecimal("60.00"), 4, RoundingMode.HALF_UP);
		}
		if (increment.compareTo(BigDecimal.ZERO) != 0) {
			if (increment.compareTo(BigDecimal.ONE) != 0 && !(rulePaymentDaily.endsWith("X")
					&& !rulePaymentDaily.startsWith(RULE_PAYMENT_DAILY_PREV) && rulePaymentDaily.length() > 3
					&& rulePaymentDaily.substring(0, 2).equalsIgnoreCase("OT"))) {
				// e.g. if the increment is 30 mins, the multiplier will be
				// doubled
				// if the increment is 120 mins, the multiplier will be halved

				multiplier = multiplier.multiply(BigDecimal.ONE.divide(increment, 10, RoundingMode.HALF_UP));
				if (additionalMultiplier.compareTo(BigDecimal.ZERO) > 0) {

					additionalMultiplier = additionalMultiplier.multiply(BigDecimal.ONE.divide(increment, 4, RoundingMode.HALF_UP));
				}
			}
		} else {
			increment = BigDecimal.ONE;
		}

		// Check RV rule multiplier Cap

		if (rvRule.getRvMultipleCap().compareTo(BigDecimal.ZERO) > 0) {
			BigDecimal multCap = rvRule.getRvMultipleCap().divide(NUMBER_100, 6, RoundingMode.HALF_UP);

			if (multiplier.compareTo(multCap) >= 0) {
				multiplier = multCap;
				additionalMultiplier = BigDecimal.ZERO;
				// TODO - Error message Rest Violation occurred, but penalty
				// multiplier capped on
			} else if (multiplier.add(additionalMultiplier).compareTo(multCap) > 0) {
				additionalMultiplier = multCap.subtract(multiplier);
				// TODO -
				// tcd.setG_Message("Rest Violation occurred, but penalty multiplier capped on "
				// + sdfmdy.format(tcd.getG_Date(i)), EMPTY_STRING, "Info", -1);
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
	public List<OverlapingDaysDto> getOverlappingDays(final Long timecardHeaderId, final Integer projectEmployeeId, final Long timecardHeaderAdjustFromId, final Long batchId, final String startOfWeek, int dayRange, int employeeId) {
		return htgCalculationDao.getOverlappingDays(timecardHeaderId, projectEmployeeId, timecardHeaderAdjustFromId, batchId, startOfWeek, dayRange, employeeId);
	}

	private void getRatesForRestViolations(CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails, CrewTimecardDayDto tcd, int i, boolean useMc) {
	
		if (useMc) {
			//When using MC, always use Scale Rate
			if (tcd.getHourlyScaleRate().compareTo(BigDecimal.ZERO) != 0) {
				rate = tcd.getHourlyScaleRate();
			} else {
				rate = htgDetails.getHourlyScaleRate();
			}
			
		} else {
			if (tcd.getPayRate().compareTo(BigDecimal.ZERO) != 0) {
				rate = tcd.getPayRate();
			} else {
				rate = tch.getNegotiationRate();
			}
			
		}
		
		if (tch.getRateUnit().equals(RATE_UNIT_WEEK) && !useMc) {
			// TODO: check functionality
			if (tch.getGuaranteeDays() != 0) {
				rate = rate.divide(new BigDecimal(tch.getGuaranteeDays()), 6, RoundingMode.HALF_UP);
			} else {
				// Assume 5 days
				rate = rate.divide(new BigDecimal(5), 6, RoundingMode.HALF_UP);
			}
		} else if (tch.getRateUnit().equals(RATE_UNIT_HOUR) || useMc) {
			BigDecimal hours = BigDecimal.ZERO;
			if (useMc) {
				if (tcd.getMinimumCallHours().compareTo(BigDecimal.ZERO) > 0) {
					hours = tcd.getMinimumCallHours();
				} else {
					hours = tch.getMinCallHours();
				}
			} else {
				if (tcd.getGuaranteeHours().compareTo(BigDecimal.ZERO) > 0) {
					hours = tcd.getGuaranteeHours();
				} else {
					hours = tch.getGuaranteeHours();
				}
			}
			
			BigDecimal dayRate = BigDecimal.ZERO;
			BigDecimal priorHours = BigDecimal.ZERO;
			BigDecimal tempRate = rate;
			
			if (tch.getRateUnit().equals(RATE_UNIT_HOUR) || (useMc && hours.compareTo(BigDecimal.ZERO) > 0)) {
				// Calculate Daily Rate using OT Grid
				HtgOtRule otRule = htgDetails.getOtRules().get(tcd.getGridDate());
				List<OtRuleMultiplierDetailDto> otMultipliers = otRule.getOtRuleMultiplierDetailListFor1to5();
				
				if (otMultipliers == null || otMultipliers.isEmpty()) {
					otMultipliers = otRule.getOtRuleMultiplierDetailList();
				}
				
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
					if (hours.compareTo(BigDecimal.ZERO) == 0) {
						tch.getMessageList().add(new MessageDto(0, "Rest Violation Rule uses MC, but MC has not been set on " + tcd.getGridDate()));
					} 
					
					if (rate.compareTo(BigDecimal.ZERO) == 0) {
						tch.getMessageList().add(new MessageDto(0, "Rest Violation Rule uses Scale Rate, but Scale Rate has not been set on " + tcd.getGridDate()));
					}
				} else {
					if (tcd.getPayRate().compareTo(BigDecimal.ZERO) == 0) {
						rate = tcd.getPayRate();
					} else {
						rate = tch.getNegotiationRate();
					}
					
				}
			}
			
		}
	}
	
	private HtgSohRule loadSohRule(CrewTimecardHeaderDto tch, CrewTimeCardHtgDetails htgDetails, CrewTimecardDayDto tcd) {
  		HtgSohRule sohRule = null;
		Integer locationId = null;
		String workState = null;
		boolean isSOHApplies = contractDao.isSOHAppliesForContract(tch.getContractId());
		if(isSOHApplies) {
			Map<String, Object> params = new HashMap<>();
			params.put("effectiveDate", tcd.getGridDate());
			
			if (StringUtils.isNotBlank(tcd.getWorkState())) {
				locationId = tcd.getLocationId();
				workState = tcd.getWorkState();
			} else {
				locationId = tch.getLocationId();
				workState = tch.getWorkState();
			}
			if(workState != null && workState.contains("-")) {
				workState = workState.split("-")[0];
			}
			params.put("locationId", locationId);
			params.put("locationCode", workState);
			
			if(locationId != null) {
				sohRule = htgCalculationDao.getSohRuleByContract(params);
				if(sohRule == null) {
					sohRule = htgCalculationDao.getSohRuleByContractForFED(params);
				}
				return sohRule;
			} else {
				return null;
			}
		}
		return null;
	}

	private BigDecimal getStateMinCallHours(Integer unionLocalId, Integer locationId,String workState, String workDate) {
		BigDecimal stateMinCallhours = htgCalculationDao.getStateminCallhours(unionLocalId, locationId, workState, workDate);
		return CommonUtil.nullCheck(stateMinCallhours);
	}

	public void setHtgService(HtgService htgService) {
		this.htgService = htgService;
	}
}
