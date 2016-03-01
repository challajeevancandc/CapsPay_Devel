package com.capspay.service.timecard.impl;

import static com.capspay.utils.ApplicationConstants.ZERO;
import static com.capspay.utils.HtgConstants.MULTIPLIER_100X;
import static com.capspay.utils.HtgConstants.PAY_TYPE_REG;
import static com.capspay.utils.HtgConstants.PAY_TYPE_REG_CODE;
import static com.capspay.utils.HtgConstants.RATE_UNIT_DAY;
import static com.capspay.utils.HtgConstants.RATE_UNIT_WEEK;
import static com.capspay.utils.HtgConstants.TC_STATUS_HOA;
import static com.capspay.utils.HtgConstants.TC_STATUS_WORK;
import static com.capspay.utils.HtgConstants.HOURS_24;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

import com.capspay.dto.htg.HtgOtRule;
import com.capspay.dto.htg.HtgRvRule;
import com.capspay.dto.timecard.CrewTimeCardHtgDetails;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.TimecardDayDto;
import com.capspay.dto.timecard.TimecardGrossDto;

public class TimecardComputeServiceImpl {

	public void computeCrewTimecard(CrewTimecardHeaderDto timecard) {
		
		// Get contract schedule information
		
		Integer isExemptOt = 0;
		
		if (isExemptOt == 0) {

			
		} else {
			processExemptTimecard(timecard);
		}

	}
	
	private void processExemptTimecard(CrewTimecardHeaderDto timecard) {
	
		// iterate each time card day
		
		List<TimecardGrossDto> timecardGrossList = new ArrayList<TimecardGrossDto>();
		
		for (TimecardDayDto timecardDay : timecard.getTimecardDayList()) {
			
			BigDecimal hourlyRate = ZERO;
			BigDecimal workedHours = ZERO;
			BigDecimal guaranteeHours = timecardDay.getGuaranteeHours() != null && timecardDay.getGuaranteeHours().compareTo(ZERO) > 0 ? timecardDay.getGuaranteeHours() : timecard.getGuaranteeHours();
			
			// Find hourly rate & worked hours
			if (RATE_UNIT_DAY.equals(timecard.getRateUnit())) {
				hourlyRate = timecardDay.getPayRate() != null && timecardDay.getPayRate().compareTo(ZERO) > 0 ? timecardDay.getPayRate().divide(guaranteeHours) : timecard.getNegotiationRate().divide(guaranteeHours);
				workedHours = guaranteeHours;
			} else if (RATE_UNIT_WEEK.equals(timecard.getRateUnit())) {
				hourlyRate = timecardDay.getPayRate() != null && timecardDay.getPayRate().compareTo(ZERO) > 0 ? timecardDay.getPayRate().divide(guaranteeHours) : timecard.getNegotiationRate().divide(guaranteeHours);
				
				workedHours = guaranteeHours.divide(new BigDecimal(timecard.getGuaranteeDays()));
			} else {
				// Assuming hourly rate
				hourlyRate = timecardDay.getPayRate() != null && timecardDay.getPayRate().compareTo(ZERO) > 0 ? timecardDay.getPayRate() : timecard.getNegotiationRate();
				workedHours = guaranteeHours;
			}
			
			TimecardGrossDto timecardGross = new TimecardGrossDto();
			
			timecardGross.setTimecardDayId(timecardDay.getTimecardDayId());
			timecardGross.setTimecardHeaderId(timecard.getTimecardHeaderId());
			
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
			timecardGross.setMultiplier(MULTIPLIER_100X);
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
	
	private void processTimecard(CrewTimecardHeaderDto timecard) {
		// Get information about previous time card for weekly OT & CD Rule
		
		// Determine day numbering
		
		// Load minimum Call set up
		
		// Iterate throw each day 
		
		// Check for Invalid OT rule if scale rate is specified
		
		// Check against minimum wages 
		
		// Check against scale rate for Unions
		
		// Load OT rule for
		
		// Load MP rule
		
		// CAll HTG Service
		
		
		// Check RV for all Days
		
		// Check for rest violation rule
		
		
	}
	
	private void checkForRestViolations(CrewTimeCardHtgDetails crewTimeCardHtgDetails, TimecardDayDto tcd, HtgRvRule rvRule, HtgOtRule otRule, BigDecimal prevTimeout) {
		
		// Check RV rule only when user enter the time and work status - should be work/hoa
		if (tcd.getTimeOut().compareTo(ZERO) != 0 && (TC_STATUS_HOA.equalsIgnoreCase(tcd.getWorkStatus()) || TC_STATUS_WORK.equalsIgnoreCase(tcd.getWorkStatus()))) {
			BigDecimal prevTimeOut = crewTimeCardHtgDetails.getPreviousDayTimeOut();
			BigDecimal inTime = tcd.getTimeIn();
			BigDecimal temp = HOURS_24.subtract(prevTimeout);   // 24 - prev time out + today's in time =>  rest time
			

			if ((rvRule.getIsPortalToPortal() == 1 || rvRule.getIsIncludeTravelAm() == 1)) {
				if (tcd.getTravelToLeave().compareTo(ZERO) > 0) {
					inTime = tcd.getTravelToLeave();
				} else if (tcd.getSagMakeUpWardToIn().compareTo(ZERO) > 0) {
					inTime = tcd.getSagMakeUpWardToIn();
				}
			}
			
			//Make any AM/PM adjustments. This is used on some of the DGA contracts
			if (rvRule.getPmAdjustmentHours().compareTo(ZERO) > 0) {
				temp = temp.add(rvRule.getPmAdjustmentHours()); 
				prevTimeOut = temp;
			}
			
			if (rvRule.getAmAdjustmentHours().compareTo(ZERO) > 0) {
				inTime = inTime.subtract(rvRule.getAmAdjustmentHours()); 
			}
			
			//prevTimeOut = prevTimeOut.add(rvRule.get)
	
		}
	}
	
	
}
