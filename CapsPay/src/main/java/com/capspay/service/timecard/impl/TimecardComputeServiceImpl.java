package com.capspay.service.timecard.impl;

import static com.capspay.utils.ApplicationConstants.ZERO;
import static com.capspay.utils.HtgConstants.HOURS_24;
import static com.capspay.utils.HtgConstants.MULTIPLIER_100X;
import static com.capspay.utils.HtgConstants.PAY_TYPE_REG;
import static com.capspay.utils.HtgConstants.PAY_TYPE_REG_CODE;
import static com.capspay.utils.HtgConstants.RATE_UNIT_DAY;
import static com.capspay.utils.HtgConstants.RATE_UNIT_WEEK;
import static com.capspay.utils.HtgConstants.TC_STATUS_HOA;
import static com.capspay.utils.HtgConstants.TC_STATUS_WORK;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.List;

import com.capspay.dto.htg.HtgOtRule;
import com.capspay.dto.htg.HtgRvRule;
import com.capspay.dto.timecard.CrewTimeCardHtgDetails;
import com.capspay.dto.timecard.CrewTimecardDayDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.TimecardDayDto;
import com.capspay.dto.timecard.TimecardGrossDto;

public class TimecardComputeServiceImpl {
	
	private BigDecimal multiplier = ZERO;
	private BigDecimal additionalMultiplier = ZERO;
	private BigDecimal rate = ZERO;
	private BigDecimal subtractMultiplier = ZERO;
	private BigDecimal increment = ZERO; 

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
		
		for (CrewTimecardDayDto timecardDay : timecard.getTimecardDayList()) {
			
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
}
