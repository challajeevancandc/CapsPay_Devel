package com.capspay.service.gtn.impl;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;

import com.capspay.dao.gtn.GtnBillingDao;
import com.capspay.dao.gtn.InvoiceMessageDao;
import com.capspay.dto.gtn.GtnBillingFeeDto;
import com.capspay.dto.gtn.GtnTimecardBillingDto;
import com.capspay.model.gtn.InvoiceMessage;
import com.capspay.utils.ApplicationConstants;

public class GtnBillingServiceImpl {

private static final Logger logger = LoggerFactory.getLogger(GtnBillingServiceImpl.class);
	
	@Autowired
	GtnBillingDao gtnBillingDao;
	
	@Autowired
	InvoiceMessageDao invoiceMessageDao;
	
	List<GtnTimecardBillingDto> feesableGrossNonFlatList = new ArrayList<GtnTimecardBillingDto>();
	
	Integer clientPayrollWeeks = 0;
	BigDecimal clientTotalGross = new BigDecimal("0.00");
	
	long previousEorEmployeeId = -1;
	long previousInvoiceSheetId = -1;
	long previousTimecardHeaderId = -1;
	Integer previousFeeTypeId = -1;
	Integer previousScheduleOccupationId = null;
	Integer previousWorkPeriod = -1;
	
	String previousStartOfWeek = ApplicationConstants.EMPTY_STRING;
	String previousWorkStartDate = ApplicationConstants.EMPTY_STRING;
	String previousWorkState   = ApplicationConstants.EMPTY_STRING;
	String previousState       = ApplicationConstants.EMPTY_STRING;
	String previousTk1         = ApplicationConstants.EMPTY_STRING;
	String previousTk2         = ApplicationConstants.EMPTY_STRING;
	String previousTk3         = ApplicationConstants.EMPTY_STRING;
	String previousTk4         = ApplicationConstants.EMPTY_STRING;
	String previousTk5         = ApplicationConstants.EMPTY_STRING;
	String previousTk6         = ApplicationConstants.EMPTY_STRING;
	String previousTk7         = ApplicationConstants.EMPTY_STRING;
	String previousTk8         = ApplicationConstants.EMPTY_STRING;
	String previousTk9         = ApplicationConstants.EMPTY_STRING;
	String previousTk10        = ApplicationConstants.EMPTY_STRING;
	String previousRateType    = ApplicationConstants.EMPTY_STRING;
	
	InvoiceMessage invoiceMessage = new InvoiceMessage();
	
	public void processFeeOnGross(Long invoiceGroupId, Integer clientId, Integer eorId, String payDate, Integer lastYtdFeeForEmployee, Integer maximumYtdFeeForEmployee, Integer updateUser) {
		logger.info("GtnBillingServiceImpl -> processFeeOnGross");
		
		//Load Client Payroll Weeks
		clientPayrollWeeks =  this.gtnBillingDao.getClientPayrollWeeks(clientId);
		
		// Non Flat List
		feesableGrossNonFlatList = this.gtnBillingDao.getFeesableGrossNonFlatList(invoiceGroupId);
		
		if (feesableGrossNonFlatList != null && !feesableGrossNonFlatList.isEmpty()) {
			
			for (GtnTimecardBillingDto gtnTimecardBillingListDto : feesableGrossNonFlatList) {
				
				GtnTimecardBillingDto gtnTimecardBillingDto = new GtnTimecardBillingDto();
				
				BeanUtils.copyProperties(gtnTimecardBillingListDto, gtnTimecardBillingDto);
				previousEorEmployeeId = gtnTimecardBillingListDto.getEorEmployeeId();
				
				// Load YTD amounts for Employee
				List<GtnBillingFeeDto> billingFeesYTDList = this.gtnBillingDao.getBillingFeesYTDList(eorId, invoiceGroupId, gtnTimecardBillingListDto.getEorEmployeeId(), payDate);
				gtnTimecardBillingDto.setLastYtdFeeForEmployee(-1);
				
				if (billingFeesYTDList != null && !billingFeesYTDList.isEmpty()) {
					
					for (GtnBillingFeeDto gtnBillingFeeDto : billingFeesYTDList) {
						
						gtnTimecardBillingDto.setLastYtdFeeForEmployee(gtnTimecardBillingDto.getLastYtdFeeForEmployee() + 1);
						gtnTimecardBillingDto.setCountryFee(gtnBillingFeeDto.getCountry());
						gtnTimecardBillingDto.setStateFee(gtnBillingFeeDto.getState());
						gtnTimecardBillingDto.setFeeTypeId(gtnBillingFeeDto.getFeeTypeId());
						gtnTimecardBillingDto.setAmountFee(gtnBillingFeeDto.getAmount());
						gtnTimecardBillingDto.setAmountBilledOnFees(gtnBillingFeeDto.getAmountBilledOn()); // calculatedOn
					}
				}
				
				gtnTimecardBillingDto.setFeeTypePersonFee(new BigDecimal("0.00"));
				gtnTimecardBillingDto.setFeeTypePersonPeriodFee(new BigDecimal("0.00"));
				gtnTimecardBillingDto.setFeeTypePersonDayFee(new BigDecimal("0.00"));
				
				logger.info("===================================================");
				logger.info("Fees for Employee #: " + gtnTimecardBillingListDto.getSsn());
				logger.info("===================================================");
				
				if (gtnTimecardBillingListDto.getEorEmployeeId() == previousEorEmployeeId) {
					
					gtnTimecardBillingDto.setFeesable(new BigDecimal("0"));
					gtnTimecardBillingDto.setCalculatedOn(new BigDecimal("0"));
					
					//if the fee needs the total client gross, fetch it.
					if((clientTotalGross.compareTo(new BigDecimal("0.00")) == 0) && gtnTimecardBillingListDto.getNotBeforeClientTotalGross().compareTo(new BigDecimal("0.00")) > 0) {
						
						clientTotalGross = this.gtnBillingDao.getClientTotalGross(clientId);
						//gtnTimecardBillingDto.setSumFeesableAmount(clientTotalGross);
					}
					
					if ((clientPayrollWeeks >= gtnTimecardBillingListDto.getNotBeforeClientPayrollWeeks()) && 
							(clientTotalGross.add(gtnTimecardBillingListDto.getSumFeesableAmount()).compareTo(gtnTimecardBillingListDto.getNotBeforeClientTotalGross()) >= 0)) {
						
						if (gtnTimecardBillingListDto.getRateType().equalsIgnoreCase("PERCENT")) {
							
							gtnTimecardBillingDto.setFeesable(gtnTimecardBillingListDto.getSumFeesableAmount().multiply(gtnTimecardBillingListDto.getFeeRate()).divide(new BigDecimal("100.00"), 2, RoundingMode.HALF_UP));
							gtnTimecardBillingDto.setCalculatedOn(gtnTimecardBillingListDto.getSumFeesableAmount());
							
						} else if (gtnTimecardBillingListDto.getRateType().equalsIgnoreCase("FLAT AMOUNT")) {
							
							if (!previousFeeTypeId.equals(gtnTimecardBillingListDto.getFeeTypeId())) {
								gtnTimecardBillingDto.setFeesable(gtnTimecardBillingListDto.getFeeRate().setScale(2, RoundingMode.HALF_UP));
								gtnTimecardBillingDto.setCalculatedOn(new BigDecimal("0"));
							}
						} else if (gtnTimecardBillingListDto.getRateType().equalsIgnoreCase("PER PAID DAY") || gtnTimecardBillingListDto.getRateType().equalsIgnoreCase("PER PAYCHECK")) {
							
							if (!gtnTimecardBillingListDto.getWorkStartDate().equals(previousWorkStartDate) || !previousFeeTypeId.equals(gtnTimecardBillingListDto.getFeeTypeId())) {
								
								gtnTimecardBillingDto.setFeesable(gtnTimecardBillingListDto.getFeeRate().setScale(2, RoundingMode.HALF_UP));
								gtnTimecardBillingDto.setCalculatedOn(gtnTimecardBillingListDto.getSumFeesableAmount());
								
							}
						} else if (gtnTimecardBillingListDto.getRateType().equalsIgnoreCase("PER TIMECARD")) {
							
							if (!gtnTimecardBillingListDto.getWorkPeriod().equals(previousWorkPeriod) || !previousFeeTypeId.equals(gtnTimecardBillingListDto.getFeeTypeId())) {
								
								gtnTimecardBillingDto.setFeesable(gtnTimecardBillingListDto.getFeeRate().setScale(2, RoundingMode.HALF_UP));
								gtnTimecardBillingDto.setCalculatedOn(gtnTimecardBillingListDto.getSumFeesableAmount());
							}
							
						} else {
							
							//Insert Error Message into InvoiceMessages
							invoiceMessage.setInvoiceGroupId(invoiceGroupId);
							invoiceMessage.setSeverity(ApplicationConstants.ERROR);
							invoiceMessage.setMessage("Employee - " + gtnTimecardBillingListDto.getSsn() + " - " + gtnTimecardBillingListDto.getLastName() + " - " + gtnTimecardBillingListDto.getFirstName() + " - Unknown Fee Rate Type " + gtnTimecardBillingListDto.getRateType());
							invoiceMessage.setMessageType("GTN-FEEGRS");
							invoiceMessage.setDeleted(0);
							invoiceMessage.setCreatedUser(updateUser);
							invoiceMessage.setCreatedDatetime(new Date());
							this.invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
						}
					}
					
					if (clientTotalGross.compareTo(gtnTimecardBillingListDto.getNotBeforeClientTotalGross()) < 0) {
						
						BigDecimal originalAmountCalculatedOn = gtnTimecardBillingListDto.getCalculatedOn();
						gtnTimecardBillingDto.setCalculatedOn(gtnTimecardBillingListDto.getNotBeforeClientTotalGross().subtract(clientTotalGross));
						gtnTimecardBillingDto.setFeesable(gtnTimecardBillingListDto.getFeesable().multiply(gtnTimecardBillingListDto.getCalculatedOn()).divide(originalAmountCalculatedOn, 2, RoundingMode.HALF_UP));
					}
					
					if (gtnTimecardBillingListDto.getFeesable().compareTo(new BigDecimal("0.00")) < 0) {
						//If Annual Limit specified, check YTD
						BigDecimal ytdFeesCalculatedOn = this.getYTDFeesCalculatedOn("US", gtnTimecardBillingListDto.getState(), gtnTimecardBillingListDto.getWcCodeId());
						
						if (ytdFeesCalculatedOn.compareTo(gtnTimecardBillingListDto.getFeeLimit()) >= 0) {
							gtnTimecardBillingDto.setFeesable(new BigDecimal("0.00"));
						} else if (ytdFeesCalculatedOn.add(gtnTimecardBillingListDto.getCalculatedOn()).compareTo(gtnTimecardBillingListDto.getFeeLimit()) > 0) {
							BigDecimal originalCalculatedOn = gtnTimecardBillingListDto.getCalculatedOn();
							gtnTimecardBillingDto.setCalculatedOn(gtnTimecardBillingListDto.getFeeLimit().subtract(ytdFeesCalculatedOn));
							gtnTimecardBillingDto.setFeesable(gtnTimecardBillingListDto.getFeeLimit().multiply(gtnTimecardBillingListDto.getCalculatedOn()).divide(originalCalculatedOn, 2, RoundingMode.HALF_UP));
						}
					}
					
					previousInvoiceSheetId = gtnTimecardBillingListDto.getInvoiceSheetId();
					previousTimecardHeaderId = gtnTimecardBillingListDto.getTimecardHeaderId();
					previousFeeTypeId = gtnTimecardBillingListDto.getFeeTypeId();
					previousScheduleOccupationId = gtnTimecardBillingListDto.getContractUnionScheduleOccupationId();
					previousWorkPeriod = gtnTimecardBillingListDto.getWorkPeriod();
					previousStartOfWeek = gtnTimecardBillingListDto.getStartOfWeek();
					previousWorkStartDate = gtnTimecardBillingListDto.getWorkStartDate();
					//gtnTimecardBillingListDto.getState();
					
					clientTotalGross = clientTotalGross.add(gtnTimecardBillingListDto.getSumFeesableAmount());
					
					if (gtnTimecardBillingListDto.getFeeTypeId() != previousFeeTypeId) {
						
						//Fee changed
						if (gtnTimecardBillingListDto.getFeesable().compareTo(new BigDecimal("0.00")) > 0) {
							
							gtnTimecardBillingListDto.setIsFeeChange(true);
							gtnTimecardBillingListDto.setIsPersonChange(true);
							gtnTimecardBillingListDto.setIsPeriodChange(true);
							gtnTimecardBillingListDto.setIsDayChange(true);
							gtnTimecardBillingListDto.setIsBatchFee(false);
							adjustInvoiceTotalsWhenNecessary(gtnTimecardBillingListDto);
						}
						
						gtnTimecardBillingDto.setFeeTypePersonFee(new BigDecimal("0.00"));
						gtnTimecardBillingDto.setFeeTypePersonPeriodFee(new BigDecimal("0.00"));
						gtnTimecardBillingDto.setFeeTypePersonDayFee(new BigDecimal("0.00"));
						
					} else if (gtnTimecardBillingListDto.getEorEmployeeId() != previousEorEmployeeId) {
						//Employee changed
						if (gtnTimecardBillingListDto.getFeesable().compareTo(new BigDecimal("0.0")) > 0) {
							
							gtnTimecardBillingListDto.setIsFeeChange(false);
							gtnTimecardBillingListDto.setIsPersonChange(true);
							gtnTimecardBillingListDto.setIsPeriodChange(true);
							gtnTimecardBillingListDto.setIsDayChange(true);
							gtnTimecardBillingListDto.setIsBatchFee(false);
							
							adjustInvoiceTotalsWhenNecessary(gtnTimecardBillingListDto);
							
							gtnTimecardBillingDto.setFeeTypePersonFee(new BigDecimal("0.00"));
							gtnTimecardBillingDto.setFeeTypePersonPeriodFee(new BigDecimal("0.00"));
							gtnTimecardBillingDto.setFeeTypePersonDayFee(new BigDecimal("0.00"));
							
						}
					} else if (gtnTimecardBillingListDto.getWorkPeriod() != previousWorkPeriod) {
						//Period changed
						if (gtnTimecardBillingListDto.getFeesable().compareTo(new BigDecimal("0.0")) > 0) {
							
							gtnTimecardBillingListDto.setIsFeeChange(false);
							gtnTimecardBillingListDto.setIsPersonChange(false);
							gtnTimecardBillingListDto.setIsPeriodChange(true);
							gtnTimecardBillingListDto.setIsDayChange(true);
							gtnTimecardBillingListDto.setIsBatchFee(false);
							
							adjustInvoiceTotalsWhenNecessary(gtnTimecardBillingListDto);
							
							gtnTimecardBillingDto.setFeeTypePersonPeriodFee(new BigDecimal("0.00"));
							gtnTimecardBillingDto.setFeeTypePersonDayFee(new BigDecimal("0.00"));
							
						}
					} else if (gtnTimecardBillingListDto.getWorkStartDate() != previousWorkStartDate) {
						//Day changed
						if (gtnTimecardBillingListDto.getFeesable().compareTo(new BigDecimal("0.0")) > 0) {
							
							gtnTimecardBillingListDto.setIsFeeChange(false);
							gtnTimecardBillingListDto.setIsPersonChange(false);
							gtnTimecardBillingListDto.setIsPeriodChange(false);
							gtnTimecardBillingListDto.setIsDayChange(true);
							gtnTimecardBillingListDto.setIsBatchFee(false);
							
							adjustInvoiceTotalsWhenNecessary(gtnTimecardBillingListDto);
							
							gtnTimecardBillingDto.setFeeTypePersonDayFee(new BigDecimal("0.00"));
						}
						
					} else if (gtnTimecardBillingListDto.getFeesable().compareTo(new BigDecimal("0.0")) > 0) {
						
						adjustInvoiceTotalsWhenNecessary(gtnTimecardBillingListDto);
					}
				}
			}
		}
	}
	
	private void adjustInvoiceTotalsWhenNecessary(GtnTimecardBillingDto gtnTimecardBillingDto) {
		if (!gtnTimecardBillingDto.getIsBatchFee()) {
			//adjustPersonTotalsWhenNecessary(pcd, personChange, periodChange, dayChange);
		}
		if (gtnTimecardBillingDto.getIsFeeChange()) {
			if (
					(gtnTimecardBillingDto.getPreviousMinimumInvoiceAmount().compareTo(new BigDecimal("0.00")) > 0) &&
					(gtnTimecardBillingDto.getPreviousMinimumInvoiceAmount().compareTo(new BigDecimal("0.00")) > 0)) {
				
			}
		}
		
	}
	
	private BigDecimal getYTDFeesCalculatedOn(String country, String state, Integer wcCodeId) {

		BigDecimal amount = new BigDecimal("0.00");

		/*for (int i = 0; i <= lastYTDFeesForEmployee; i++) {
			if ((countryFees[i].equals(country)) 
			  && (stateFees[i].equals(state)) 
			  && (this.wcCodeId[i].equals(wcCodeId))) {
				return calculatedOnFees[i];
			}
		}*/
		
		return amount;
		
	}
	
	
}
