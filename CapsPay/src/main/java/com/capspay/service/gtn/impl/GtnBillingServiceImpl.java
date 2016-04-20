package com.capspay.service.gtn.impl;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.BeansException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.AdjustBillingDao;
import com.capspay.dao.gtn.GtnBillingDao;
import com.capspay.dao.gtn.InvoiceMessageDao;
import com.capspay.dto.gtn.GtnBillingFeeDto;
import com.capspay.dto.gtn.GtnTimecardBillingDto;
import com.capspay.model.eor.BillingFee;
import com.capspay.model.eor.BillingFringe;
import com.capspay.model.eor.BillingTax;
import com.capspay.model.eor.BillingWorkersComp;
import com.capspay.model.gtn.BatchBillingFee;
import com.capspay.model.gtn.InvoiceMessage;
import com.capspay.service.gtn.GtnBillingService;
import com.capspay.utils.ApplicationConstants;

@Service(value = "gtnBillingService")
@Transactional
public class GtnBillingServiceImpl implements GtnBillingService {

private static final Logger logger = LoggerFactory.getLogger(GtnBillingServiceImpl.class);
	
	@Autowired
	GtnBillingDao gtnBillingDao;
	
	@Autowired
	AdjustBillingDao billingDao;
	
	@Autowired
	InvoiceMessageDao invoiceMessageDao;
	
	HashMap<Integer, BigDecimal> feeTypeInvoiceFee = new HashMap<Integer, BigDecimal>();
	
	long previousEorEmployeeId = -1;
	long previousInvoiceSheetId = -1;
	long previousTimecardHeaderId = -1;
	Integer previousFeeTypeId = -1;
	Integer previousScheduleOccupationId = null;
	Integer previousWorkPeriod = -1;
	Integer lastYTDFeesForEmployee =-1;
	Integer previousFringeRuleLineId = -1;
	Integer previousContractUnionScheduleOccupationId = -1;
	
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
	
	public void processFeeOnGross(Long invoiceGroupId, Integer clientId, Integer eorId, String payDate, Integer updateUser) {
		logger.info("GtnBillingServiceImpl -> processFeeOnGross");
		try {
			
			Integer clientPayrollWeeks = 0;
			
			BigDecimal clientTotalGross = new BigDecimal("0.00");
			List<GtnTimecardBillingDto> feesableGrossNonFlatList = new ArrayList<GtnTimecardBillingDto>();
			BillingFee billingFee = new BillingFee();
			
			//Load Client Payroll Weeks
			clientPayrollWeeks =  this.gtnBillingDao.getClientPayrollWeeks(clientId); // all the time it is coming 0 in Existing
			
			// Non Flat List
			feesableGrossNonFlatList = this.gtnBillingDao.getFeesableGrossNonFlatList(invoiceGroupId);
			
			Integer i = 0 ;
			if (feesableGrossNonFlatList != null && !feesableGrossNonFlatList.isEmpty()) {
				
				while (i < feesableGrossNonFlatList.size()) {
					
					GtnTimecardBillingDto gtnTimecardBillingListDto = new GtnTimecardBillingDto();
					GtnTimecardBillingDto gtnTimecardBillingDto = new GtnTimecardBillingDto();
					
					gtnTimecardBillingListDto = feesableGrossNonFlatList.get(i);
					
					BeanUtils.copyProperties(gtnTimecardBillingListDto, gtnTimecardBillingDto);
					
					//previousEorEmployeeId = gtnTimecardBillingListDto.getEorEmployeeId();
					
					// Load YTD amounts for Employee
					List<GtnBillingFeeDto> billingFeesYTDList = this.gtnBillingDao.getBillingFeesYTDList(eorId, invoiceGroupId, gtnTimecardBillingListDto.getEorEmployeeId(), payDate);
					gtnTimecardBillingDto.setLastYtdFeeForEmployee(-1);
					boolean isFirstRowForEmployee = true;
					previousEorEmployeeId = gtnTimecardBillingDto.getEorEmployeeId();
					if (billingFeesYTDList != null && !billingFeesYTDList.isEmpty()) {
						
						for (GtnBillingFeeDto gtnBillingFeeDto : billingFeesYTDList) {
							
							gtnTimecardBillingDto.setLastYtdFeeForEmployee(gtnTimecardBillingDto.getLastYtdFeeForEmployee() + 1);
							gtnTimecardBillingDto.setCountryFee(gtnBillingFeeDto.getCountry());
							gtnTimecardBillingDto.setStateFee(gtnBillingFeeDto.getState());
							gtnTimecardBillingDto.setFeeTypeId(gtnBillingFeeDto.getFeeTypeId());
							gtnTimecardBillingDto.setAmountFee(gtnBillingFeeDto.getAmount());
							gtnTimecardBillingDto.setAmountBilledOnFees(gtnBillingFeeDto.getAmountBilledOn()); // setCalculatedOnFees
						}
						System.out.println(gtnTimecardBillingDto.getLastYtdFeeForEmployee());
					}
					
					gtnTimecardBillingDto.setFeeTypePersonFee(new BigDecimal("0.00"));
					gtnTimecardBillingDto.setFeeTypePersonPeriodFee(new BigDecimal("0.00"));
					gtnTimecardBillingDto.setFeeTypePersonDayFee(new BigDecimal("0.00"));
					
					logger.info("===================================================");
					logger.info("Fees for Employee #: " + gtnTimecardBillingListDto.getSsn());
					logger.info("===================================================");
					
					if (gtnTimecardBillingDto.getEorEmployeeId() == previousEorEmployeeId) {
						
						if (previousFeeTypeId != gtnTimecardBillingListDto.getFeeTypeId()) {
							
							logger.info("");
							logger.info("===================================================");
							logger.info("Gross Fees - Fee Type ID: " + gtnTimecardBillingListDto.getFeeTypeId());
							logger.info("===================================================");
       		            	
							gtnTimecardBillingDto.setFeeTypePersonFee(new BigDecimal("0.00"));
							gtnTimecardBillingDto.setFeeTypePersonPeriodFee(new BigDecimal("0.00"));
							gtnTimecardBillingDto.setFeeTypePersonDayFee(new BigDecimal("0.00"));
						}
						
						/*gtnTimecardBillingDto.setFeesable(new BigDecimal("0"));
						gtnTimecardBillingDto.setCalculatedOn(new BigDecimal("0"));*/
						
						//if the fee needs the total client gross, fetch it.
						if ((clientTotalGross.compareTo(new BigDecimal("0.00")) == 0) && gtnTimecardBillingListDto.getNotBeforeClientTotalGross().compareTo(new BigDecimal("0.00")) > 0) {
							
							clientTotalGross = this.gtnBillingDao.getClientTotalGross(clientId);
							//gtnTimecardBillingDto.setSumFeesableAmount(clientTotalGross);
						}
						
						if ((clientPayrollWeeks >= gtnTimecardBillingListDto.getNotBeforeClientPayrollWeeks()) && 
								(clientTotalGross.add(gtnTimecardBillingListDto.getSumFeesableAmount()).compareTo(gtnTimecardBillingListDto.getNotBeforeClientTotalGross()) >= 0)) {
							
							if (gtnTimecardBillingListDto.getRateType().equalsIgnoreCase("PERCENT")) {
								
								gtnTimecardBillingDto.setFeesable(gtnTimecardBillingListDto.getSumFeesableAmount().multiply(gtnTimecardBillingListDto.getFeeRate()).divide(new BigDecimal("100.00"), 2, RoundingMode.HALF_UP));
								gtnTimecardBillingDto.setCalculatedOn(gtnTimecardBillingListDto.getSumFeesableAmount());
								
							} else if (gtnTimecardBillingListDto.getRateType().equalsIgnoreCase("FLAT AMOUNT")) {
								
								if (!previousFeeTypeId.equals(gtnTimecardBillingListDto.getFeeTypeId()) || isFirstRowForEmployee) {
									gtnTimecardBillingDto.setFeesable(gtnTimecardBillingListDto.getFeeRate().setScale(2, RoundingMode.HALF_UP));
									gtnTimecardBillingDto.setCalculatedOn(new BigDecimal("0"));
								}
							} else if (gtnTimecardBillingListDto.getRateType().equalsIgnoreCase("PER PAID DAY")) {
								
								if (!gtnTimecardBillingDto.getWorkStartDate().equals(previousWorkStartDate) || !previousFeeTypeId.equals(gtnTimecardBillingListDto.getFeeTypeId())) {
									
									gtnTimecardBillingDto.setFeesable(gtnTimecardBillingListDto.getFeeRate().setScale(2, RoundingMode.HALF_UP));
									gtnTimecardBillingDto.setCalculatedOn(gtnTimecardBillingListDto.getSumFeesableAmount());
									
								}
							} else if (gtnTimecardBillingListDto.getRateType().equalsIgnoreCase("PER PAYCHECK")) {
								
								if (isFirstRowForEmployee || !previousFeeTypeId.equals(gtnTimecardBillingListDto.getFeeTypeId())) {
									
									gtnTimecardBillingDto.setFeesable(gtnTimecardBillingListDto.getFeeRate().setScale(2, RoundingMode.HALF_UP));
									gtnTimecardBillingDto.setCalculatedOn(gtnTimecardBillingListDto.getSumFeesableAmount());
								}
							} else if (gtnTimecardBillingListDto.getRateType().equalsIgnoreCase("PER TIMECARD")) {
								
								if (!gtnTimecardBillingListDto.getWorkPeriod().equals(previousWorkPeriod) || !previousFeeTypeId.equals(gtnTimecardBillingListDto.getFeeTypeId())) {
									
									gtnTimecardBillingDto.setFeesable(gtnTimecardBillingListDto.getFeeRate().setScale(2, RoundingMode.HALF_UP));
									gtnTimecardBillingDto.setCalculatedOn(gtnTimecardBillingListDto.getSumFeesableAmount());
								}
								
							} else {
								gtnTimecardBillingDto.setFeesable(new BigDecimal("0.00"));
								gtnTimecardBillingDto.setCalculatedOn(new BigDecimal("0.00"));
								
								//Insert Error Message into InvoiceMessages
								invoiceMessage.setInvoiceGroupId(invoiceGroupId);
								invoiceMessage.setSeverity(ApplicationConstants.ERROR);
								invoiceMessage.setMessage("Employee - " + gtnTimecardBillingDto.getSsn() + " - " + gtnTimecardBillingDto.getLastName() + " - " + gtnTimecardBillingDto.getFirstName() + " - Unknown Fee Rate Type " + gtnTimecardBillingDto.getRateType());
								invoiceMessage.setMessageType("GTN-FEEGRS");
								invoiceMessage.setDeleted(0);
								invoiceMessage.setCreatedUser(updateUser);
								invoiceMessage.setCreatedDatetime(new Date());
								this.invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
							}
						}
						
						if (clientTotalGross.compareTo(gtnTimecardBillingListDto.getNotBeforeClientTotalGross()) < 0) {
							
							BigDecimal originalAmountCalculatedOn = gtnTimecardBillingDto.getCalculatedOn();
							gtnTimecardBillingDto.setCalculatedOn(gtnTimecardBillingListDto.getNotBeforeClientTotalGross().subtract(clientTotalGross));
							gtnTimecardBillingDto.setFeesable(gtnTimecardBillingDto.getFeesable().multiply(gtnTimecardBillingDto.getCalculatedOn()).divide(originalAmountCalculatedOn, 2, RoundingMode.HALF_UP));
						}
						
						if (gtnTimecardBillingDto.getFeesable().compareTo(new BigDecimal("0.00")) > 0) {
							//If Annual Limit specified, check YTD
							
							if (gtnTimecardBillingListDto.getFeeLimit() != null && gtnTimecardBillingDto.getFeeLimit().compareTo(new BigDecimal("0.00")) > 0) {
								
								BigDecimal ytdFeesCalculatedOn = this.getYTDFeesCalculatedOn("US", gtnTimecardBillingDto.getState(), gtnTimecardBillingDto.getFeeTypeId());
								
								if (ytdFeesCalculatedOn.compareTo(gtnTimecardBillingDto.getFeeLimit()) >= 0) {
									gtnTimecardBillingDto.setFeesable(new BigDecimal("0.00"));
								} else if (ytdFeesCalculatedOn.add(gtnTimecardBillingDto.getCalculatedOn()).compareTo(gtnTimecardBillingDto.getFeeLimit()) > 0) {
									BigDecimal originalCalculatedOn = gtnTimecardBillingDto.getCalculatedOn();
									gtnTimecardBillingDto.setCalculatedOn(gtnTimecardBillingDto.getFeeLimit().subtract(ytdFeesCalculatedOn));
									gtnTimecardBillingDto.setFeesable(gtnTimecardBillingDto.getFeeLimit().multiply(gtnTimecardBillingDto.getCalculatedOn()).divide(originalCalculatedOn, 2, RoundingMode.HALF_UP));
								}
							}
						}
						
						previousInvoiceSheetId = gtnTimecardBillingListDto.getInvoiceSheetId();
						previousTimecardHeaderId = gtnTimecardBillingListDto.getTimecardHeaderId();
						previousFeeTypeId = gtnTimecardBillingListDto.getFeeTypeId();
						previousScheduleOccupationId = gtnTimecardBillingListDto.getContractUnionScheduleOccupationId();
						previousWorkPeriod = gtnTimecardBillingListDto.getWorkPeriod();
						previousStartOfWeek = gtnTimecardBillingListDto.getStartOfWeek();
						previousWorkStartDate = gtnTimecardBillingListDto.getWorkStartDate();
						previousRateType = gtnTimecardBillingListDto.getRateType();
						
						
						
						gtnTimecardBillingDto.setPreviousRate(gtnTimecardBillingListDto.getFeeRate());
						gtnTimecardBillingDto.setPreviousDescription(gtnTimecardBillingListDto.getDescription());
						gtnTimecardBillingDto.setPreviousCapTotalInvoiceAmount(gtnTimecardBillingListDto.getCapTotalInvoiceAmount());
						gtnTimecardBillingDto.setPreviousMinimumInvoiceAmount(gtnTimecardBillingListDto.getMinimumInvoiceAmount());
						gtnTimecardBillingDto.setPreviousCapPersonInvoiceAmount(gtnTimecardBillingListDto.getCapPersonInvoiceAmount());
						gtnTimecardBillingDto.setPreviousPersonMinimumInvoiceAmount(gtnTimecardBillingListDto.getMinimumPersonInvoiceAmount());
						gtnTimecardBillingDto.setPreviousCapPersonPeriodInvoiceAmount(gtnTimecardBillingListDto.getCapPersonPeriodInvoiceAmount());
						gtnTimecardBillingDto.setPreviousMinimumPersonPeriodInvoiceAmount(gtnTimecardBillingListDto.getMinimumPersonPeriodInvoiceAmount());
						gtnTimecardBillingDto.setPreviousCapPersonDayInvoiceAmount(gtnTimecardBillingListDto.getCapPersonDayInvoiceAmount());
						gtnTimecardBillingDto.setPreviousMinimumPersonDayInvoiceAmount(gtnTimecardBillingListDto.getMinimumPersonDayInvoiceAmount());
						gtnTimecardBillingDto.setPreviousDistribution(gtnTimecardBillingListDto.getDistribution());
						gtnTimecardBillingDto.setTaxTypeId(gtnTimecardBillingListDto.getTaxTypeId());
						
						//gtnTimecardBillingDto.getState();
						
						clientTotalGross = clientTotalGross.add(gtnTimecardBillingListDto.getSumFeesableAmount()); // check sumFEesable amnt frm SP
						
						isFirstRowForEmployee = false;
						i = i + 1;
						if (i < feesableGrossNonFlatList.size()) {
							
							gtnTimecardBillingListDto = feesableGrossNonFlatList.get(i);
							
							/*gtnTimecardBillingListDto.setPreviousMinimumPersonDayInvoiceAmount(new BigDecimal("0.00"));
							gtnTimecardBillingListDto.setPreviousRate(new BigDecimal("0.00"));
							gtnTimecardBillingListDto.setPreviousDistribution(new BigDecimal("0.00"));
							gtnTimecardBillingListDto.setPreviousCapTotalInvoiceAmount(new BigDecimal("0.00"));
							gtnTimecardBillingListDto.setPreviousCapPersonInvoiceAmount(new BigDecimal("0.00"));
							
							gtnTimecardBillingListDto.setPreviousMinimumPersonDayInvoiceAmount(new BigDecimal("0.00"));
							gtnTimecardBillingListDto.setPreviousMinimumPersonPeriodInvoiceAmount(new BigDecimal("0.00"));
							gtnTimecardBillingListDto.setPreviousCapPersonDayInvoiceAmount(new BigDecimal("0.00"));
							gtnTimecardBillingListDto.setPreviousRate(gtnTimecardBillingDto.getFeeRate());
							gtnTimecardBillingListDto.setPreviousDistribution(gtnTimecardBillingDto.getDistribution());
							gtnTimecardBillingListDto.setPreviousDescription(gtnTimecardBillingDto.getDescription());
							gtnTimecardBillingListDto.setPreviousCapTotalInvoiceAmount(gtnTimecardBillingDto.getCapTotalInvoiceAmount());
							gtnTimecardBillingListDto.setPreviousMinimumInvoiceAmount(gtnTimecardBillingDto.getMinimumInvoiceAmount());
							gtnTimecardBillingListDto.setPreviousCapPersonInvoiceAmount(gtnTimecardBillingDto.getCapPersonInvoiceAmount());
							gtnTimecardBillingListDto.setPreviousPersonMinimumInvoiceAmount(gtnTimecardBillingDto.getMinimumPersonInvoiceAmount());
							gtnTimecardBillingListDto.setPreviousCapPersonPeriodInvoiceAmount(gtnTimecardBillingDto.getCapPersonPeriodInvoiceAmount());
							gtnTimecardBillingListDto.setPreviousMinimumPersonPeriodInvoiceAmount(gtnTimecardBillingDto.getMinimumPersonPeriodInvoiceAmount());
							gtnTimecardBillingListDto.setPreviousCapPersonDayInvoiceAmount(gtnTimecardBillingDto.getCapPersonDayInvoiceAmount());
							gtnTimecardBillingListDto.setPreviousMinimumPersonDayInvoiceAmount(gtnTimecardBillingDto.getMinimumPersonDayInvoiceAmount());*/
							
							if (gtnTimecardBillingListDto != null) {
								
								gtnTimecardBillingListDto.setFeesable(gtnTimecardBillingDto.getFeesable());
								if (!gtnTimecardBillingListDto.getFeeTypeId().equals(previousFeeTypeId)) {
									
									/*gtnTimecardBillingListDto.setFeesable(new BigDecimal("0.00"));
									gtnTimecardBillingListDto.setCalculatedOn(new BigDecimal("0.00"));*/
									
									//Fee changed
									if (gtnTimecardBillingDto.getFeesable().compareTo(new BigDecimal("0.00")) > 0) {
										
										gtnTimecardBillingDto.setIsFeeChange(true);
										gtnTimecardBillingDto.setIsPersonChange(true);
										gtnTimecardBillingDto.setIsPeriodChange(true);
										gtnTimecardBillingDto.setIsDayChange(true);
										gtnTimecardBillingDto.setIsBatchFee(false);
										adjustInvoiceTotalsWhenNecessary(gtnTimecardBillingDto);
									}
									
									gtnTimecardBillingDto.setFeeTypePersonFee(new BigDecimal("0.00"));
									gtnTimecardBillingDto.setFeeTypePersonPeriodFee(new BigDecimal("0.00"));
									gtnTimecardBillingDto.setFeeTypePersonDayFee(new BigDecimal("0.00"));
									
								} else if (gtnTimecardBillingListDto.getEorEmployeeId() != previousEorEmployeeId) {
									//Employee changed
									if (gtnTimecardBillingDto.getFeesable().compareTo(new BigDecimal("0.0")) > 0) {
										
										gtnTimecardBillingDto.setIsFeeChange(false);
										gtnTimecardBillingDto.setIsPersonChange(true);
										gtnTimecardBillingDto.setIsPeriodChange(true);
										gtnTimecardBillingDto.setIsDayChange(true);
										gtnTimecardBillingDto.setIsBatchFee(false);
										
										adjustInvoiceTotalsWhenNecessary(gtnTimecardBillingDto);
										
										gtnTimecardBillingDto.setFeeTypePersonFee(new BigDecimal("0.00"));
										gtnTimecardBillingDto.setFeeTypePersonPeriodFee(new BigDecimal("0.00"));
										gtnTimecardBillingDto.setFeeTypePersonDayFee(new BigDecimal("0.00"));
										
									}
								} else if (gtnTimecardBillingListDto.getWorkPeriod() != previousWorkPeriod) {
									//Period changed
									if (gtnTimecardBillingDto.getFeesable().compareTo(new BigDecimal("0.0")) > 0) {
										
										gtnTimecardBillingDto.setIsFeeChange(false);
										gtnTimecardBillingDto.setIsPersonChange(false);
										gtnTimecardBillingDto.setIsPeriodChange(true);
										gtnTimecardBillingDto.setIsDayChange(true);
										gtnTimecardBillingDto.setIsBatchFee(false);
										
										adjustInvoiceTotalsWhenNecessary(gtnTimecardBillingDto);
										
										gtnTimecardBillingDto.setFeeTypePersonPeriodFee(new BigDecimal("0.00"));
										gtnTimecardBillingDto.setFeeTypePersonDayFee(new BigDecimal("0.00"));
										
									}
								} else if (gtnTimecardBillingListDto.getWorkStartDate() != previousWorkStartDate) {
									//Day changed
									if (gtnTimecardBillingDto.getFeesable().compareTo(new BigDecimal("0.0")) > 0) {
										
										gtnTimecardBillingDto.setIsFeeChange(false);
										gtnTimecardBillingDto.setIsPersonChange(false);
										gtnTimecardBillingDto.setIsPeriodChange(false);
										gtnTimecardBillingDto.setIsDayChange(true);
										gtnTimecardBillingDto.setIsBatchFee(false);
										
										adjustInvoiceTotalsWhenNecessary(gtnTimecardBillingDto);
										
										gtnTimecardBillingDto.setFeeTypePersonDayFee(new BigDecimal("0.00"));
									}
									
								} else if (gtnTimecardBillingListDto.getFeesable().compareTo(new BigDecimal("0.0")) > 0) {
									
									gtnTimecardBillingListDto.setIsFeeChange(false);
									gtnTimecardBillingListDto.setIsPersonChange(false);
									gtnTimecardBillingListDto.setIsPeriodChange(false);
									gtnTimecardBillingListDto.setIsDayChange(false);
									gtnTimecardBillingListDto.setIsBatchFee(false);
									
									adjustInvoiceTotalsWhenNecessary(gtnTimecardBillingListDto);
								}
							}
						} else if (gtnTimecardBillingListDto.getFeesable().compareTo(new BigDecimal("0.0")) > 0) {
							
							gtnTimecardBillingDto.setIsFeeChange(true);
							gtnTimecardBillingDto.setIsPersonChange(true);
							gtnTimecardBillingDto.setIsPeriodChange(true);
							gtnTimecardBillingDto.setIsDayChange(true);
							gtnTimecardBillingDto.setIsBatchFee(false);
							
							adjustInvoiceTotalsWhenNecessary(gtnTimecardBillingDto);
						}
					}
						
						
					if (gtnTimecardBillingDto.getFeesable().compareTo(new BigDecimal("0.00")) > 0 || gtnTimecardBillingDto.getCalculatedOn().compareTo(new BigDecimal("0.00")) > 0) {
						
						// Save Info
						gtnTimecardBillingDto.setBillingFeeId(null);
						gtnTimecardBillingDto.setFeeTypeId(previousFeeTypeId);
						BeanUtils.copyProperties(gtnTimecardBillingDto, billingFee);
						
						String rateType = gtnTimecardBillingDto.getRateType();
						
						if (rateType.equalsIgnoreCase("PERCENT")) {
							rateType = "%";
						} else if (rateType.equalsIgnoreCase("FLAT AMOUNT")) {
							rateType = "FLAT";
							
						} else if (rateType.equalsIgnoreCase("PER PAID DAY")) {
							rateType = "FLATD";
							
						} else if (rateType.equalsIgnoreCase("PER PAYCHECK")) {
							rateType = "FLATC";
							
						} else if (rateType.equalsIgnoreCase("PER TIMECARD")) {
							rateType = "FLATT";
							
						} else {
							rateType = "?";
							
						} 
						
						// To avoid Data truncation - change 
						if (gtnTimecardBillingDto.getDescription() != null && gtnTimecardBillingDto.getDescription().length() > 50) {
							billingFee.setDescription(gtnTimecardBillingDto.getDescription().substring(0, 49));
						}
						
						billingFee.setAmountBilledOn(gtnTimecardBillingDto.getCalculatedOn());
						billingFee.setAmount(gtnTimecardBillingDto.getFeesable());
						billingFee.setCalculateBy(rateType);
						billingFee.setUpdateDatetime(new Date());
						billingFee.setUpdateUser(updateUser);
						billingFee.setDeleted(0);
						billingFee.setCreateDatetime(new Date());
						billingFee.setUpdateCount(0);
						billingFee.setBillingFeeId(null);
						billingFee.setIsFlat(0);
						billingFee.setCountry("US");
						billingFee.setWorkDate(gtnTimecardBillingDto.getWorkStartDate());
						billingFee.setTaxableAmount(new BigDecimal("0.00"));
						
						billingFee.setTk1Value(billingFee.getTk1Value() == null || billingFee.getTk1Value() == "" ? null : billingFee.getTk1Value());
						billingFee.setTk2Value(billingFee.getTk2Value() == null || billingFee.getTk2Value() == "" ? null : billingFee.getTk2Value());
						billingFee.setTk3Value(billingFee.getTk3Value() == null || billingFee.getTk3Value() == "" ? null : billingFee.getTk3Value());
						billingFee.setTk4Value(billingFee.getTk4Value() == null || billingFee.getTk4Value() == "" ? null : billingFee.getTk4Value());
						billingFee.setTk5Value(billingFee.getTk5Value() == null || billingFee.getTk5Value() == "" ? null : billingFee.getTk5Value());
						billingFee.setTk6Value(billingFee.getTk6Value() == null || billingFee.getTk6Value() == "" ? null : billingFee.getTk6Value());
						billingFee.setTk7Value(billingFee.getTk7Value() == null || billingFee.getTk7Value() == "" ? null : billingFee.getTk7Value());
						billingFee.setTk8Value(billingFee.getTk8Value() == null || billingFee.getTk8Value() == "" ? null : billingFee.getTk8Value());
						billingFee.setTk9Value(billingFee.getTk9Value() == null || billingFee.getTk9Value() == "" ? null : billingFee.getTk9Value());
						billingFee.setTk10Value(billingFee.getTk10Value() == null || billingFee.getTk10Value() == "" ? null : billingFee.getTk10Value());
						
						billingDao.saveOrUpdateBillingFee(billingFee);
						
						// UpdateYtdFees
						updateYTDFees(billingFeesYTDList, "US", previousWorkState, previousFeeTypeId, gtnTimecardBillingDto.getFeesable(), gtnTimecardBillingDto.getCalculatedOn());
					}
				}
			}
			
		} catch (BeansException e) {
			e.printStackTrace();
		}
	}
	

	private void adjustInvoiceTotalsWhenNecessary(GtnTimecardBillingDto gtnTimecardBillingDto) {
		logger.info("GtnBillingServiceImpl -> adjustInvoiceTotalsWhenNecessary");
		if (!gtnTimecardBillingDto.getIsBatchFee()) {
			adjustPersonTotalsWhenNecessary(gtnTimecardBillingDto);
		}
		if (gtnTimecardBillingDto.getIsFeeChange()) {
			if ((gtnTimecardBillingDto.getPreviousMinimumInvoiceAmount().compareTo(new BigDecimal("0.00")) > 0) && (gtnTimecardBillingDto.getPreviousMinimumInvoiceAmount().compareTo(new BigDecimal("0.00")) > 0)) {
				gtnTimecardBillingDto.setFeesable(gtnTimecardBillingDto.getFeesable().add(gtnTimecardBillingDto.getPreviousMinimumInvoiceAmount().subtract(feeTypeInvoiceFee.get(previousFeeTypeId).add(gtnTimecardBillingDto.getFeesable()))));
			}
		}
		
		if (gtnTimecardBillingDto.getPreviousCapTotalInvoiceAmount().compareTo(new BigDecimal("0.00")) > 0) {
			if (gtnTimecardBillingDto.getPreviousCapTotalInvoiceAmount().compareTo(feeTypeInvoiceFee.get(previousFeeTypeId)) <= 0) {
				gtnTimecardBillingDto.setFeesable(new BigDecimal("0.00"));
			} else if (gtnTimecardBillingDto.getPreviousCapTotalInvoiceAmount().compareTo(feeTypeInvoiceFee.get(previousFeeTypeId).add(gtnTimecardBillingDto.getFeesable())) < 0) {
				gtnTimecardBillingDto.setFeesable(gtnTimecardBillingDto.getCapTotalInvoiceAmount().subtract(feeTypeInvoiceFee.get(previousFeeTypeId)));
			} else {
				feeTypeInvoiceFee.put(previousFeeTypeId, gtnTimecardBillingDto.getFeesable());
			}
		} else {
			feeTypeInvoiceFee.put(previousFeeTypeId, gtnTimecardBillingDto.getFeesable());
		}
	}
	
	private void adjustPersonTotalsWhenNecessary(GtnTimecardBillingDto gtnTimecardBillingDto) {
		logger.info("GtnBillingServiceImpl -> adjustPersonTotalsWhenNecessary");
		adjustPersonPeriodTotalsWhenNecessary(gtnTimecardBillingDto);
		
		if (gtnTimecardBillingDto.getIsPersonChange()) {
			if ((gtnTimecardBillingDto.getPreviousMinimumInvoiceAmount().compareTo(new BigDecimal("0.00")) > 0) &&
					(gtnTimecardBillingDto.getPreviousPersonMinimumInvoiceAmount().compareTo(gtnTimecardBillingDto.getFeeTypePersonFee().add(gtnTimecardBillingDto.getFeesable())) > 0) &&
					(gtnTimecardBillingDto.getPreviousRate().compareTo(new BigDecimal("0.00")) > 0)
					) {
				gtnTimecardBillingDto.setFeesable(gtnTimecardBillingDto.getFeesable().add(gtnTimecardBillingDto.getPreviousPersonMinimumInvoiceAmount().subtract(gtnTimecardBillingDto.getFeeTypePersonFee().add(gtnTimecardBillingDto.getFeesable()))));
				
			}
			
		}
		if (gtnTimecardBillingDto.getPreviousCapPersonInvoiceAmount().compareTo(new BigDecimal("0.00")) > 0) {
			if (gtnTimecardBillingDto.getPreviousCapPersonInvoiceAmount().compareTo(gtnTimecardBillingDto.getFeeTypePersonFee()) <= 0) {
				gtnTimecardBillingDto.setFeesable(new BigDecimal("0.00"));
			} else if (gtnTimecardBillingDto.getPreviousCapPersonInvoiceAmount().compareTo(gtnTimecardBillingDto.getFeeTypePersonFee().add(gtnTimecardBillingDto.getFeesable())) < 0) {
				gtnTimecardBillingDto.setFeesable(gtnTimecardBillingDto.getPreviousCapPersonInvoiceAmount().subtract(gtnTimecardBillingDto.getFeeTypePersonFee()));
				gtnTimecardBillingDto.setFeeTypePersonFee(gtnTimecardBillingDto.getPreviousCapPersonInvoiceAmount());
				
			} else {
				gtnTimecardBillingDto.setFeeTypePersonFee(gtnTimecardBillingDto.getFeeTypePersonFee().add(gtnTimecardBillingDto.getFeesable()));
			}
		} else {
			gtnTimecardBillingDto.setFeeTypePersonFee(gtnTimecardBillingDto.getFeeTypePersonFee().add(gtnTimecardBillingDto.getFeesable()));
		}
		
	}

	private void adjustPersonPeriodTotalsWhenNecessary(GtnTimecardBillingDto gtnTimecardBillingDto) {
		logger.info("GtnBillingServiceImpl -> adjustPersonPeriodTotalsWhenNecessary");
		adjustPersonDayTotalsWhenNecessary(gtnTimecardBillingDto);
		
		if (gtnTimecardBillingDto.getIsPeriodChange()) {
			if (
					(gtnTimecardBillingDto.getPreviousMinimumPersonPeriodInvoiceAmount().compareTo(new BigDecimal("0.00")) > 0) &&
					(gtnTimecardBillingDto.getPreviousMinimumPersonPeriodInvoiceAmount().compareTo(gtnTimecardBillingDto.getFeeTypePersonPeriodFee().add(gtnTimecardBillingDto.getFeesable())) > 0) &&
					(gtnTimecardBillingDto.getPreviousRate().compareTo(new BigDecimal("0.00")) > 0)
					) {
				gtnTimecardBillingDto.setFeesable(gtnTimecardBillingDto.getFeesable().add(gtnTimecardBillingDto.getPreviousMinimumPersonPeriodInvoiceAmount().subtract(gtnTimecardBillingDto.getFeeTypePersonPeriodFee().add(gtnTimecardBillingDto.getFeesable()))));
			}
		}
		if (gtnTimecardBillingDto.getPreviousMinimumPersonPeriodInvoiceAmount().compareTo(new BigDecimal("0.00")) > 0) {
			
			if (gtnTimecardBillingDto.getPreviousMinimumPersonPeriodInvoiceAmount().compareTo(gtnTimecardBillingDto.getFeeTypePersonFee()) <= 0) {
				gtnTimecardBillingDto.setFeesable(new BigDecimal("0.00"));
			} else if (gtnTimecardBillingDto.getPreviousMinimumPersonPeriodInvoiceAmount().compareTo(gtnTimecardBillingDto.getFeeTypePersonFee().add(gtnTimecardBillingDto.getFeesable())) < 0) {
				gtnTimecardBillingDto.setFeesable(gtnTimecardBillingDto.getPreviousCapPersonInvoiceAmount().subtract(gtnTimecardBillingDto.getFeeTypePersonPeriodFee()));
				gtnTimecardBillingDto.setFeeTypePersonPeriodFee(gtnTimecardBillingDto.getPreviousCapPersonInvoiceAmount());
			} else {
				gtnTimecardBillingDto.setFeeTypePersonPeriodFee(gtnTimecardBillingDto.getFeeTypePersonPeriodFee().add(gtnTimecardBillingDto.getFeesable()));
			}
		} else {
			gtnTimecardBillingDto.setFeeTypePersonPeriodFee(gtnTimecardBillingDto.getFeeTypePersonPeriodFee().add(gtnTimecardBillingDto.getFeesable()));
		} 
		
	}

	private void adjustPersonDayTotalsWhenNecessary(GtnTimecardBillingDto gtnTimecardBillingDto) {
		logger.info("GtnBillingServiceImpl -> adjustPersonDayTotalsWhenNecessary");
		if (gtnTimecardBillingDto.getIsDayChange()) {
			if ( (gtnTimecardBillingDto.getPreviousMinimumPersonDayInvoiceAmount().compareTo(new BigDecimal("0.00")) > 0) &&
					(gtnTimecardBillingDto.getPreviousMinimumPersonDayInvoiceAmount().compareTo(gtnTimecardBillingDto.getFeeTypePersonDayFee().add(gtnTimecardBillingDto.getFeeTypePersonDayFee())) > 0) &&
					(gtnTimecardBillingDto.getPreviousRate().compareTo(new BigDecimal("0.00")) > 0)
					) {
				gtnTimecardBillingDto.setFeesable(gtnTimecardBillingDto.getFeesable().add(gtnTimecardBillingDto.getPreviousMinimumPersonDayInvoiceAmount().subtract(gtnTimecardBillingDto.getFeeTypePersonDayFee().add(gtnTimecardBillingDto.getFeeTypePersonDayFee()))));
				
			}
		}
		if (gtnTimecardBillingDto.getPreviousMinimumPersonDayInvoiceAmount().compareTo(new BigDecimal("0.00")) > 0) {
			if (gtnTimecardBillingDto.getPreviousCapPersonDayInvoiceAmount().compareTo(gtnTimecardBillingDto.getFeeTypePersonDayFee()) <= 0) {
				gtnTimecardBillingDto.setFeesable(new BigDecimal("0.00"));
			} else if (gtnTimecardBillingDto.getPreviousMinimumPersonDayInvoiceAmount().compareTo(gtnTimecardBillingDto.getFeeTypePersonDayFee().add(gtnTimecardBillingDto.getFeesable())) < 0) {
				
				gtnTimecardBillingDto.setFeesable(gtnTimecardBillingDto.getPreviousMinimumPersonDayInvoiceAmount().subtract(gtnTimecardBillingDto.getFeeTypePersonDayFee()));
				gtnTimecardBillingDto.setFeeTypePersonDayFee(gtnTimecardBillingDto.getPreviousCapPersonDayInvoiceAmount());
				
			} else {
				gtnTimecardBillingDto.setFeeTypePersonDayFee(gtnTimecardBillingDto.getFeeTypePersonDayFee().add(gtnTimecardBillingDto.getFeeTypePersonDayFee()));
			}
			
		} else {
			gtnTimecardBillingDto.setFeeTypePersonDayFee(gtnTimecardBillingDto.getFeeTypePersonDayFee().add(gtnTimecardBillingDto.getFeeTypePersonDayFee()));
		}
		
	}

	//=========================================================================================
	private BigDecimal getYTDFeesCalculatedOn(String country, String state, Integer wcCodeId) {
		logger.info("GtnBillingServiceImpl -> getYTDFeesCalculatedOn");
		BigDecimal amount = new BigDecimal("0.00");
		GtnTimecardBillingDto gtnTimecardBillingDto = new GtnTimecardBillingDto();

		for (int i = 0; i <= lastYTDFeesForEmployee; i++) {
			if ((gtnTimecardBillingDto.getCountryFee().equals(country)) && (gtnTimecardBillingDto.getStateFee().equals(state)) 
			  && (gtnTimecardBillingDto.getWcCodeId().equals(wcCodeId))
			  ) {
				return gtnTimecardBillingDto.getCalculatedOn();
			}
		}
		return amount;
	}
	//==========================================================================================

	@Override
	public void processFeeOnFringes(Long invoiceGroupId, Integer clientId, Integer eorId, String payDate, Integer updateUser) {
		logger.info("GtnBillingServiceImpl -> processFeeOnFringes");
		logger.info("======================================================");
		logger.info("GTN Fringes Billing Fees Started ");
		logger.info("======================================================");
		
		Integer clientPayrollWeeks = 0;
		BigDecimal clientTotalGross = new BigDecimal("0.00");
		List<GtnTimecardBillingDto> feesableFringeList = new ArrayList<GtnTimecardBillingDto>();
		BillingFringe billingFringe = new BillingFringe();
		
		//clientPayrollWeeks =  this.gtnBillingDao.getClientPayrollWeeks(clientId);
		
		feesableFringeList = this.gtnBillingDao.getFeesableFringeList(invoiceGroupId);
		
		Integer i = 0 ;
		
		if (feesableFringeList != null && !feesableFringeList.isEmpty()) {
			while (i < feesableFringeList.size()) {
				
				GtnTimecardBillingDto gtnBillingFringeListDto = new GtnTimecardBillingDto();
				GtnTimecardBillingDto gtnBillingFringeDto = new GtnTimecardBillingDto();
				
				gtnBillingFringeListDto = feesableFringeList.get(i);
				BeanUtils.copyProperties(gtnBillingFringeListDto, gtnBillingFringeDto);
				previousEorEmployeeId = gtnBillingFringeListDto.getEorEmployeeId();
				
				//				loadYTDsForFees
				List<GtnBillingFeeDto> billingFeesYTDList = this.gtnBillingDao.getBillingFeesYTDList(eorId, invoiceGroupId, gtnBillingFringeListDto.getEorEmployeeId(), payDate);
				
				boolean isFirstRowForEmployee = true;
				gtnBillingFringeDto.setLastYtdFeeForEmployee(-1);
				
				if (billingFeesYTDList != null && !billingFeesYTDList.isEmpty()) {
					
					for (GtnBillingFeeDto gtnBillingFeeDto : billingFeesYTDList) {
						
						gtnBillingFringeDto.setLastYtdFeeForEmployee(gtnBillingFringeDto.getLastYtdFeeForEmployee() + 1);
						gtnBillingFringeDto.setCountryFee(gtnBillingFeeDto.getCountry());
						gtnBillingFringeDto.setStateFee(gtnBillingFeeDto.getState());
						gtnBillingFringeDto.setFeeTypeId(gtnBillingFeeDto.getFeeTypeId());
						gtnBillingFringeDto.setAmountFee(gtnBillingFeeDto.getAmount());
						gtnBillingFringeDto.setAmountBilledOnFees(gtnBillingFeeDto.getAmountBilledOn()); // setCalculatedOnFees
					}
				}
				
				while (gtnBillingFringeListDto != null && gtnBillingFringeDto.getEorEmployeeId() == previousEorEmployeeId) {
					
					gtnBillingFringeDto.setFeesable(new BigDecimal("0"));
					gtnBillingFringeDto.setCalculatedOn(new BigDecimal("0"));
					
					//if the fee needs the total client gross, fetch it.
					if ((clientTotalGross.compareTo(new BigDecimal("0.00")) == 0) && (gtnBillingFringeListDto.getNotBeforeClientTotalGross().compareTo(new BigDecimal("0.00")) > 0)) {
						clientTotalGross = this.gtnBillingDao.getClientTotalGross(clientId);
					}
					if ((clientPayrollWeeks >= gtnBillingFringeListDto.getNotBeforeClientPayrollWeeks()) && (clientTotalGross.add(gtnBillingFringeListDto.getSumFeesableAmount()).compareTo(gtnBillingFringeListDto.getNotBeforeClientTotalGross()) >= 0)) {
						
						if (gtnBillingFringeListDto.getRateType().equalsIgnoreCase("PERCENT")) {
							gtnBillingFringeDto.setFeesable(gtnBillingFringeListDto.getSumFeesableAmount().multiply(gtnBillingFringeListDto.getFeeRate()).divide(new BigDecimal("100.00"), 2, RoundingMode.HALF_UP));
							gtnBillingFringeDto.setCalculatedOn(gtnBillingFringeListDto.getSumFeesableAmount());
						} else if (gtnBillingFringeListDto.getRateType().equalsIgnoreCase("FLAT AMOUNT")) {
							if (isFirstRowForEmployee || previousFeeTypeId != gtnBillingFringeListDto.getFeeTypeId()) {
								gtnBillingFringeDto.setFeesable(gtnBillingFringeListDto.getFeeRate().setScale(2, RoundingMode.HALF_UP));
								gtnBillingFringeDto.setCalculatedOn(new BigDecimal("0.00"));
							}
						} else if (gtnBillingFringeListDto.getRateType().equalsIgnoreCase("PER PAID DAY")) {
							if (gtnBillingFringeListDto.getWorkStartDate() != previousWorkStartDate || gtnBillingFringeListDto.getFeeTypeId() != previousFeeTypeId) {
								gtnBillingFringeDto.setFeesable(gtnBillingFringeListDto.getFeeRate().setScale(2, RoundingMode.HALF_UP));
								gtnBillingFringeDto.setCalculatedOn(gtnBillingFringeListDto.getSumFeesableAmount());
							}
						} else if (gtnBillingFringeListDto.getRateType().equalsIgnoreCase("PER PAYCHECK")) {
							if ((gtnBillingFringeListDto.getInvoiceSheetId() != previousInvoiceSheetId) || gtnBillingFringeListDto.getFeeTypeId() != previousFeeTypeId) {
								gtnBillingFringeDto.setFeesable(gtnBillingFringeListDto.getFeeRate().setScale(2, RoundingMode.HALF_UP));
								gtnBillingFringeDto.setCalculatedOn(gtnBillingFringeListDto.getSumFeesableAmount());
							}
						} else {
							gtnBillingFringeDto.setFeesable(new BigDecimal("0.00"));
							gtnBillingFringeDto.setCalculatedOn(new BigDecimal("0.00"));
							invoiceMessage.setSeverity(ApplicationConstants.ERROR);
							invoiceMessage.setMessageType("GTN-FEEFRG");
							invoiceMessage.setMessage("Employee - " + gtnBillingFringeListDto.getSsn() + " - " + gtnBillingFringeListDto.getLastName() + ", " + gtnBillingFringeListDto.getFirstName() + " - Fringe Fee - Unknown Fee Rate Type '" + gtnBillingFringeListDto.getRateType());
							invoiceMessage.setInvoiceGroupId(invoiceGroupId);
							this.invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
							logger.info(invoiceMessage.getMessage());
						}
						
						if (clientTotalGross.compareTo(gtnBillingFringeListDto.getNotBeforeClientTotalGross()) < 0) {
							BigDecimal originalCalculatedOnAmount = gtnBillingFringeDto.getCalculatedOn();
							gtnBillingFringeDto.setCalculatedOn(gtnBillingFringeListDto.getNotBeforeClientTotalGross().subtract(clientTotalGross));
							gtnBillingFringeDto.setFeesable(gtnBillingFringeDto.getFeesable().multiply(gtnBillingFringeDto.getCalculatedOn()).divide(originalCalculatedOnAmount, 2, RoundingMode.HALF_UP));
						}
						if (gtnBillingFringeDto.getFeesable().compareTo(new BigDecimal("0.00")) > 0) {
							
							//If Annual Limit specified, check YTD
							if (gtnBillingFringeListDto.getFeeLimit().compareTo(new BigDecimal("0.00")) > 0) {
								//Cap if necessary
								BigDecimal ytdFeesCalculatedOn = this.getYTDFeesCalculatedOn("US", gtnBillingFringeListDto.getState(), gtnBillingFringeListDto.getFeeTypeId());
								
								if (ytdFeesCalculatedOn.compareTo(gtnBillingFringeListDto.getFeeLimit()) >= 0) {
									gtnBillingFringeDto.setFeesable(new BigDecimal("0.00"));
								} else if (ytdFeesCalculatedOn.add(gtnBillingFringeDto.getCalculatedOn()).compareTo(gtnBillingFringeListDto.getFeeLimit()) > 0) {
									
									BigDecimal originalCalculatedOnAmount = gtnBillingFringeDto.getCalculatedOn();
									gtnBillingFringeDto.setCalculatedOn(gtnBillingFringeListDto.getFeeLimit().subtract(ytdFeesCalculatedOn));
									gtnBillingFringeDto.setFeesable(gtnBillingFringeDto.getFeesable().multiply(gtnBillingFringeDto.getCalculatedOn()).divide(originalCalculatedOnAmount, 2, RoundingMode.HALF_UP));
								}
							}
						}
					}
					
					previousStartOfWeek = gtnBillingFringeListDto.getStartOfWeek();
					previousWorkStartDate = gtnBillingFringeListDto.getWorkStartDate();
					previousFeeTypeId = gtnBillingFringeListDto.getFeeTypeId();
					previousInvoiceSheetId = gtnBillingFringeListDto.getInvoiceSheetId();
					previousFringeRuleLineId = gtnBillingFringeListDto.getFringeLineId();
					previousContractUnionScheduleOccupationId = gtnBillingFringeListDto.getContractUnionScheduleOccupationId();
					previousWorkPeriod = gtnBillingFringeListDto.getWorkPeriod();
					previousState = gtnBillingFringeListDto.getState();
					previousRateType = gtnBillingFringeListDto.getRateType();
					gtnBillingFringeDto.setPreviousRate(gtnBillingFringeListDto.getFeeRate());
					gtnBillingFringeDto.setPreviousDescription(gtnBillingFringeListDto.getDescription());
					gtnBillingFringeDto.setPreviousCapTotalInvoiceAmount(gtnBillingFringeListDto.getCapTotalInvoiceAmount());
					gtnBillingFringeDto.setPreviousMinimumInvoiceAmount(gtnBillingFringeListDto.getMinimumInvoiceAmount());
					gtnBillingFringeDto.setPreviousCapPersonInvoiceAmount(gtnBillingFringeListDto.getCapPersonInvoiceAmount());
					gtnBillingFringeDto.setPreviousPersonMinimumInvoiceAmount(gtnBillingFringeListDto.getMinimumPersonInvoiceAmount());
					gtnBillingFringeDto.setPreviousCapPersonPeriodInvoiceAmount(gtnBillingFringeListDto.getCapPersonPeriodInvoiceAmount());
					gtnBillingFringeDto.setPreviousMinimumPersonPeriodInvoiceAmount(gtnBillingFringeListDto.getMinimumPersonPeriodInvoiceAmount());
					gtnBillingFringeDto.setPreviousCapPersonDayInvoiceAmount(gtnBillingFringeListDto.getCapPersonDayInvoiceAmount());
					gtnBillingFringeDto.setPreviousMinimumPersonDayInvoiceAmount(gtnBillingFringeListDto.getMinimumPersonDayInvoiceAmount());
					
					clientTotalGross = clientTotalGross.add(gtnBillingFringeListDto.getSumFeesableAmount());
					isFirstRowForEmployee = false;
					i = i + 1;
					if (i < feesableFringeList.size()) {
						gtnBillingFringeListDto = feesableFringeList.get(i);
						
						if (gtnBillingFringeListDto != null) {
							
							if (!gtnBillingFringeListDto.getFeeTypeId().equals(previousFeeTypeId)) {
								// Fee Changed
								if (gtnBillingFringeDto.getFeesable().compareTo(new BigDecimal("0.00")) > 0) {
									
									gtnBillingFringeDto.setIsFeeChange(true);
									gtnBillingFringeDto.setIsPersonChange(true);
									gtnBillingFringeDto.setIsPeriodChange(true);
									gtnBillingFringeDto.setIsDayChange(true);
									gtnBillingFringeDto.setIsBatchFee(false);
									adjustInvoiceTotalsWhenNecessary(gtnBillingFringeDto);
								}
								gtnBillingFringeDto.setFeeTypePersonFee(new BigDecimal("0.00"));
								gtnBillingFringeDto.setFeeTypePersonPeriodFee(new BigDecimal("0.00"));
								gtnBillingFringeDto.setFeeTypePersonDayFee(new BigDecimal("0.00"));
							} else if (gtnBillingFringeListDto.getEorEmployeeId() != previousEorEmployeeId) {
								// Employee Changed
								if (gtnBillingFringeDto.getFeesable().compareTo(new BigDecimal("0.00")) > 0) {
									
									gtnBillingFringeDto.setIsFeeChange(false);
									gtnBillingFringeDto.setIsPersonChange(true);
									gtnBillingFringeDto.setIsPeriodChange(true);
									gtnBillingFringeDto.setIsDayChange(true);
									gtnBillingFringeDto.setIsBatchFee(false);
									adjustInvoiceTotalsWhenNecessary(gtnBillingFringeDto);
								}
								gtnBillingFringeDto.setFeeTypePersonFee(new BigDecimal("0.00"));
								gtnBillingFringeDto.setFeeTypePersonPeriodFee(new BigDecimal("0.00"));
								gtnBillingFringeDto.setFeeTypePersonDayFee(new BigDecimal("0.00"));
								
							} else if (gtnBillingFringeListDto.getWorkPeriod() != previousWorkPeriod) {
								
								//Period Changed
								if (gtnBillingFringeDto.getFeesable().compareTo(new BigDecimal("0.00")) > 0) {
									
									gtnBillingFringeDto.setIsFeeChange(false);
									gtnBillingFringeDto.setIsPersonChange(false);
									gtnBillingFringeDto.setIsPeriodChange(true);
									gtnBillingFringeDto.setIsDayChange(true);
									gtnBillingFringeDto.setIsBatchFee(false);
									adjustInvoiceTotalsWhenNecessary(gtnBillingFringeDto);
								}
								gtnBillingFringeDto.setFeeTypePersonPeriodFee(new BigDecimal("0.00"));
								gtnBillingFringeDto.setFeeTypePersonDayFee(new BigDecimal("0.00"));
								
							} else if (!gtnBillingFringeListDto.getWorkStartDate().equals(previousWorkStartDate)) {
								
								//Day Changed
								if (gtnBillingFringeDto.getFeesable().compareTo(new BigDecimal("0.00")) > 0) {
									
									gtnBillingFringeDto.setIsFeeChange(false);
									gtnBillingFringeDto.setIsPersonChange(false);
									gtnBillingFringeDto.setIsPeriodChange(false);
									gtnBillingFringeDto.setIsDayChange(true);
									gtnBillingFringeDto.setIsBatchFee(false);
									adjustInvoiceTotalsWhenNecessary(gtnBillingFringeDto);
								}
								gtnBillingFringeDto.setFeeTypePersonDayFee(new BigDecimal("0.00"));
								
							} else if (gtnBillingFringeDto.getFeesable().compareTo(new BigDecimal("0.00")) > 0) {
								
								gtnBillingFringeDto.setIsFeeChange(false);
								gtnBillingFringeDto.setIsPersonChange(false);
								gtnBillingFringeDto.setIsPeriodChange(false);
								gtnBillingFringeDto.setIsDayChange(false);
								gtnBillingFringeDto.setIsBatchFee(false);
								adjustInvoiceTotalsWhenNecessary(gtnBillingFringeDto);
							}
							gtnBillingFringeDto.setFeeTypePersonDayFee(new BigDecimal("0.00"));
						}
					} else {
						gtnBillingFringeListDto = null;
						if (gtnBillingFringeDto.getFeesable().compareTo(new BigDecimal("0.00")) > 0) {
							
							gtnBillingFringeDto.setIsFeeChange(true);
							gtnBillingFringeDto.setIsPersonChange(true);
							gtnBillingFringeDto.setIsPeriodChange(true);
							gtnBillingFringeDto.setIsDayChange(true);
							gtnBillingFringeDto.setIsBatchFee(false);
							adjustInvoiceTotalsWhenNecessary(gtnBillingFringeDto);
						}
 					}
					
					if (gtnBillingFringeDto.getFeesable().compareTo(new BigDecimal("0.00")) > 0 || gtnBillingFringeDto.getCalculatedOn().compareTo(new BigDecimal("0.00")) > 0)  {
						// insert Fees On Fringes
						
						gtnBillingFringeDto.setFeeTypeId(previousFeeTypeId);
						BeanUtils.copyProperties(gtnBillingFringeDto, billingFringe);
						
						String rateType = gtnBillingFringeDto.getRateType();
						
						if (rateType.equalsIgnoreCase("PERCENT")) {
							rateType = "%";
						} else if (rateType.equalsIgnoreCase("FLAT AMOUNT")) {
							rateType = "FLAT";
							
						} else if (rateType.equalsIgnoreCase("PER PAID DAY")) {
							rateType = "FLATD";
							
						} else if (rateType.equalsIgnoreCase("PER PAYCHECK")) {
							rateType = "FLATC";
							
						} else if (rateType.equalsIgnoreCase("PER TIMECARD")) {
							rateType = "FLATT";
							
						} else {
							rateType = "?";
							
						} 
						
						// To avoid Data truncation - change it
						if (gtnBillingFringeDto.getDescription() != null && gtnBillingFringeDto.getDescription().length() > 50) {
							billingFringe.setDescription(gtnBillingFringeDto.getDescription().substring(0, 49));
						}
						
						billingFringe.setAmountBilledOn(gtnBillingFringeDto.getCalculatedOn());
						billingFringe.setAmount(gtnBillingFringeDto.getFeesable());
						billingFringe.setCalculateBy(rateType);
						billingFringe.setUpdateDatetime(new Date());
						billingFringe.setUpdateUser(updateUser);
						billingFringe.setDeleted(0);
						billingFringe.setCreateDatetime(new Date());
						billingFringe.setUpdateCount(0);
						billingFringe.setIsFlat(0);
						billingFringe.setCountry("US");
						billingFringe.setWorkDate(gtnBillingFringeDto.getWorkStartDate());
						billingFringe.setTaxableAmount(new BigDecimal("0.00"));
						billingFringe.setTaxRate(new BigDecimal("0.00"));
						
						billingFringe.setTk1Value(billingFringe.getTk1Value() == null || billingFringe.getTk1Value() == "" ? null : billingFringe.getTk1Value());
						billingFringe.setTk2Value(billingFringe.getTk2Value() == null || billingFringe.getTk2Value() == "" ? null : billingFringe.getTk2Value());
						billingFringe.setTk3Value(billingFringe.getTk3Value() == null || billingFringe.getTk3Value() == "" ? null : billingFringe.getTk3Value());
						billingFringe.setTk4Value(billingFringe.getTk4Value() == null || billingFringe.getTk4Value() == "" ? null : billingFringe.getTk4Value());
						billingFringe.setTk5Value(billingFringe.getTk5Value() == null || billingFringe.getTk5Value() == "" ? null : billingFringe.getTk5Value());
						billingFringe.setTk6Value(billingFringe.getTk6Value() == null || billingFringe.getTk6Value() == "" ? null : billingFringe.getTk6Value());
						billingFringe.setTk7Value(billingFringe.getTk7Value() == null || billingFringe.getTk7Value() == "" ? null : billingFringe.getTk7Value());
						billingFringe.setTk8Value(billingFringe.getTk8Value() == null || billingFringe.getTk8Value() == "" ? null : billingFringe.getTk8Value());
						billingFringe.setTk9Value(billingFringe.getTk9Value() == null || billingFringe.getTk9Value() == "" ? null : billingFringe.getTk9Value());
						billingFringe.setTk10Value(billingFringe.getTk10Value() == null || billingFringe.getTk10Value() == "" ? null : billingFringe.getTk10Value());
						
						
						billingDao.saveOrUpdateBillingFringe(billingFringe);
						
						updateYTDFees(billingFeesYTDList, "US", previousWorkState, previousFeeTypeId, gtnBillingFringeDto.getFeesable(), gtnBillingFringeDto.getCalculatedOn());
					}
				}
			}
		}
	}

	@Override
	public void processFeeOnTaxes(Long invoiceGroupId, Integer clientId, Integer eorId, String payDate, Integer updateUser) {
		logger.info("GtnBillingServiceImpl -> processFeeOnTaxes");
		
		Integer clientPayrollWeeks = 0;
		BigDecimal clientTotalGross = new BigDecimal("0.00");
		List<GtnTimecardBillingDto> feesableTaxList = new ArrayList<GtnTimecardBillingDto>();
		BillingTax billingTax = new BillingTax();
		
		GtnTimecardBillingDto taxBillingDto = new GtnTimecardBillingDto();
		GtnTimecardBillingDto taxBillingListDto = new GtnTimecardBillingDto();
		//Load Client Payroll Weeks
		clientPayrollWeeks =  this.gtnBillingDao.getClientPayrollWeeks(clientId); 
		
		feesableTaxList = this.gtnBillingDao.getFeesableTaxList(invoiceGroupId);
		
//		taxBillingDto.setFeeTypeTotalFee(new BigDecimal("0.00"));
		taxBillingDto.setFeeTypePersonFee(new BigDecimal("0.00"));
		taxBillingDto.setFeeTypePersonDayFee(new BigDecimal("0.00"));
		
		Integer i = 0 ;
		if (feesableTaxList != null && !feesableTaxList.isEmpty()) {
			while (i < feesableTaxList.size()) {
				
				taxBillingListDto = feesableTaxList.get(i);
				
				logger.info("===================================================");
				logger.info("Tax Fees - Fee Type ID: " + taxBillingListDto.getFeeTypeId() + " Employee #: " + taxBillingListDto.getSsn());
				logger.info("===================================================");
				
				previousEorEmployeeId  = taxBillingListDto.getEorEmployeeId();
				
				BeanUtils.copyProperties(taxBillingListDto, taxBillingDto);
				
//				loadYTDsForFees
				List<GtnBillingFeeDto> billingFeesYTDList = this.gtnBillingDao.getBillingFeesYTDList(eorId, invoiceGroupId, taxBillingListDto.getEorEmployeeId(), payDate);
				
				boolean isFirstRowForEmployee = true;
				taxBillingDto.setLastYtdFeeForEmployee(-1);
				
				if (billingFeesYTDList != null && !billingFeesYTDList.isEmpty()) {
					
					for (GtnBillingFeeDto gtnBillingFeeDto : billingFeesYTDList) {
						
						taxBillingDto.setLastYtdFeeForEmployee(taxBillingDto.getLastYtdFeeForEmployee() + 1);
						taxBillingDto.setCountryFee(gtnBillingFeeDto.getCountry());
						taxBillingDto.setStateFee(gtnBillingFeeDto.getState());
						taxBillingDto.setFeeTypeId(gtnBillingFeeDto.getFeeTypeId());
						taxBillingDto.setAmountFee(gtnBillingFeeDto.getAmount());
						taxBillingDto.setAmountBilledOnFees(gtnBillingFeeDto.getAmountBilledOn()); // setCalculatedOnFees
					}
				}
				
				while (taxBillingListDto != null && previousEorEmployeeId == taxBillingListDto.getEorEmployeeId()) {
					taxBillingDto.setFeesable(new BigDecimal("0.00"));
					taxBillingDto.setCalculatedOn(new BigDecimal("0.00"));
					
					//if the fee needs the total client gross, fetch it.
					if (clientTotalGross.compareTo(new BigDecimal("0.00")) == 0 && taxBillingListDto.getNotBeforeClientTotalGross().compareTo(new BigDecimal("0.00")) > 0) {
						clientTotalGross = this.gtnBillingDao.getClientTotalGross(clientId);
					}
					
					if ((clientPayrollWeeks >= taxBillingListDto.getNotBeforeClientPayrollWeeks())
		        			  && (clientTotalGross.add(taxBillingListDto.getSumFeesableAmount()).compareTo(taxBillingListDto.getNotBeforeClientTotalGross()) >= 0)) {
						if (taxBillingListDto.getRateType().equalsIgnoreCase("PERCENT")) {
							taxBillingDto.setFeesable(taxBillingListDto.getSumFeesableAmount().multiply(taxBillingListDto.getFeeRate()).divide(new BigDecimal("100.00"), 2, RoundingMode.HALF_UP));
							taxBillingDto.setCalculatedOn(taxBillingListDto.getSumFeesableAmount());
						} else if (taxBillingListDto.getRateType().equalsIgnoreCase("FLAT AMOUNT")) {
							if (isFirstRowForEmployee || !previousFeeTypeId.equals(taxBillingListDto.getFeeTypeId())) {
								taxBillingDto.setFeesable(taxBillingListDto.getFeeRate().setScale(2, RoundingMode.HALF_UP));
								taxBillingDto.setCalculatedOn(new BigDecimal("0.00"));
							}
						} else if (taxBillingListDto.getRateType().equalsIgnoreCase("PER PAID DAY")) {
							if (!taxBillingListDto.getWorkStartDate().equals(previousWorkStartDate) || !previousFeeTypeId.equals(taxBillingListDto.getFeeTypeId())) {
								taxBillingDto.setFeesable(taxBillingListDto.getFeeRate().setScale(2, RoundingMode.HALF_UP));
								taxBillingDto.setCalculatedOn(taxBillingListDto.getSumFeesableAmount());
							}
						} else if (taxBillingListDto.getRateType().equalsIgnoreCase("PER PAYCHECK")) {
							if (taxBillingListDto.getInvoiceSheetId() != previousInvoiceSheetId || !previousFeeTypeId.equals(taxBillingListDto.getFeeTypeId())) {
								taxBillingDto.setFeesable(taxBillingListDto.getFeeRate().setScale(2, RoundingMode.HALF_UP));
								taxBillingDto.setCalculatedOn(taxBillingListDto.getSumFeesableAmount());
							}
						} else {
							taxBillingDto.setFeesable(new BigDecimal("0.00"));
							taxBillingDto.setCalculatedOn(new BigDecimal("0.00"));
							invoiceMessage.setSeverity(ApplicationConstants.ERROR);
							invoiceMessage.setMessageType("GTN-FEETAX");
							invoiceMessage.setDeleted(0);
							invoiceMessage.setMessage("Employee - " + taxBillingListDto.getSsn() + " - " + taxBillingListDto.getLastName() + ", " + taxBillingListDto.getFirstName() + " - Tax Fee - Unknown Fee Rate Type '" + taxBillingListDto.getRateType());
							invoiceMessage.setInvoiceGroupId(invoiceGroupId);
							this.invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
							logger.info(invoiceMessage.getMessage());
						}
						
						if (clientTotalGross.compareTo(taxBillingListDto.getNotBeforeClientTotalGross()) < 0) {
							BigDecimal originalCalculatedOn = taxBillingDto.getCalculatedOn();
							taxBillingDto.setCalculatedOn(taxBillingListDto.getNotBeforeClientTotalGross().subtract(clientTotalGross));
							taxBillingDto.setFeesable(taxBillingDto.getFeesable().multiply(taxBillingDto.getCalculatedOn()).divide(originalCalculatedOn, 2, RoundingMode.HALF_UP)); //Prorate Fee amount
						}
						
						if (taxBillingDto.getFeesable().compareTo(new BigDecimal("0.00")) > 0) {
							//If Annual Limit specified, check YTD
							if (taxBillingListDto.getFeeLimit().compareTo(new BigDecimal("0.00")) > 0) {
								//Cap if necessary
								BigDecimal ytdFeesCalculatedOn = this.getYTDFeesCalculatedOn("US", taxBillingListDto.getState(), taxBillingListDto.getFeeTypeId());
								if (ytdFeesCalculatedOn.compareTo(taxBillingListDto.getFeeLimit()) >= 0) {
									taxBillingDto.setFeesable(new BigDecimal("0.00"));
								} else if (ytdFeesCalculatedOn.add(taxBillingDto.getCalculatedOn()).compareTo(taxBillingListDto.getFeeLimit()) > 0) {
									BigDecimal originalCalculatedOn = taxBillingDto.getCalculatedOn();
									taxBillingDto.setCalculatedOn(taxBillingListDto.getFeeLimit().subtract(ytdFeesCalculatedOn));
									taxBillingDto.setFeesable(taxBillingDto.getFeesable().multiply(taxBillingDto.getCalculatedOn()).divide(originalCalculatedOn, 2, RoundingMode.HALF_UP)); //Prorate Fee amount
								}
							}
						}
					}
					
					previousStartOfWeek = taxBillingListDto.getStartOfWeek();
					previousWorkStartDate = taxBillingListDto.getWorkStartDate();
					previousFeeTypeId = taxBillingListDto.getFeeTypeId();
					previousInvoiceSheetId = taxBillingListDto.getInvoiceSheetId();
					previousContractUnionScheduleOccupationId = taxBillingListDto.getContractUnionScheduleOccupationId();
					previousWorkPeriod = taxBillingListDto.getWorkPeriod();
					previousState = taxBillingListDto.getState();
					previousRateType = taxBillingListDto.getRateType();
					taxBillingDto.setPreviousRate(taxBillingListDto.getFeeRate());
					taxBillingDto.setPreviousDescription(taxBillingListDto.getDescription());
					taxBillingDto.setPreviousCapTotalInvoiceAmount(taxBillingListDto.getCapTotalInvoiceAmount());
					taxBillingDto.setPreviousMinimumInvoiceAmount(taxBillingListDto.getMinimumInvoiceAmount());
					taxBillingDto.setPreviousCapPersonInvoiceAmount(taxBillingListDto.getCapPersonInvoiceAmount());
					taxBillingDto.setPreviousPersonMinimumInvoiceAmount(taxBillingListDto.getMinimumPersonInvoiceAmount());
					taxBillingDto.setPreviousCapPersonPeriodInvoiceAmount(taxBillingListDto.getCapPersonPeriodInvoiceAmount());
					taxBillingDto.setPreviousMinimumPersonPeriodInvoiceAmount(taxBillingListDto.getMinimumPersonPeriodInvoiceAmount());
					taxBillingDto.setPreviousCapPersonDayInvoiceAmount(taxBillingListDto.getCapPersonDayInvoiceAmount());
					taxBillingDto.setPreviousMinimumPersonDayInvoiceAmount(taxBillingListDto.getMinimumPersonDayInvoiceAmount());
					
					clientTotalGross = clientTotalGross.add(taxBillingListDto.getSumFeesableAmount());
					isFirstRowForEmployee = false;
					i = i + 1;
					if (i < feesableTaxList.size()) {
						taxBillingListDto = feesableTaxList.get(i);
						if (taxBillingListDto != null) {
							if (!taxBillingListDto.getFeeTypeId().equals(previousFeeTypeId)) {
								// Fee Changed
								if (taxBillingDto.getFeesable().compareTo(new BigDecimal("0.00")) > 0) {
									
									taxBillingDto.setIsFeeChange(true);
									taxBillingDto.setIsPersonChange(true);
									taxBillingDto.setIsPeriodChange(true);
									taxBillingDto.setIsDayChange(true);
									taxBillingDto.setIsBatchFee(false);
									adjustInvoiceTotalsWhenNecessary(taxBillingDto);
								}
								taxBillingDto.setFeeTypePersonFee(new BigDecimal("0.00"));
								taxBillingDto.setFeeTypePersonPeriodFee(new BigDecimal("0.00"));
								taxBillingDto.setFeeTypePersonDayFee(new BigDecimal("0.00"));
							} else if (taxBillingListDto.getEorEmployeeId() != previousEorEmployeeId) {
								// Employee Changed
								if (taxBillingDto.getFeesable().compareTo(new BigDecimal("0.00")) > 0) {
									
									taxBillingDto.setIsFeeChange(false);
									taxBillingDto.setIsPersonChange(true);
									taxBillingDto.setIsPeriodChange(true);
									taxBillingDto.setIsDayChange(true);
									taxBillingDto.setIsBatchFee(false);
									adjustInvoiceTotalsWhenNecessary(taxBillingDto);
								}
								taxBillingDto.setFeeTypePersonFee(new BigDecimal("0.00"));
								taxBillingDto.setFeeTypePersonPeriodFee(new BigDecimal("0.00"));
								taxBillingDto.setFeeTypePersonDayFee(new BigDecimal("0.00"));
								
							} else if (taxBillingListDto.getWorkPeriod() != previousWorkPeriod) {
								
								//Period Changed
								if (taxBillingDto.getFeesable().compareTo(new BigDecimal("0.00")) > 0) {
									
									taxBillingDto.setIsFeeChange(false);
									taxBillingDto.setIsPersonChange(false);
									taxBillingDto.setIsPeriodChange(true);
									taxBillingDto.setIsDayChange(true);
									taxBillingDto.setIsBatchFee(false);
									adjustInvoiceTotalsWhenNecessary(taxBillingDto);
								}
								taxBillingDto.setFeeTypePersonPeriodFee(new BigDecimal("0.00"));
								taxBillingDto.setFeeTypePersonDayFee(new BigDecimal("0.00"));
								
							} else if (!taxBillingListDto.getWorkStartDate().equals(previousWorkStartDate)) {
								
								//Day Changed
								if (taxBillingDto.getFeesable().compareTo(new BigDecimal("0.00")) > 0) {
									
									taxBillingDto.setIsFeeChange(false);
									taxBillingDto.setIsPersonChange(false);
									taxBillingDto.setIsPeriodChange(false);
									taxBillingDto.setIsDayChange(true);
									taxBillingDto.setIsBatchFee(false);
									adjustInvoiceTotalsWhenNecessary(taxBillingDto);
								}
								taxBillingDto.setFeeTypePersonDayFee(new BigDecimal("0.00"));
								
							} else if (taxBillingDto.getFeesable().compareTo(new BigDecimal("0.00")) > 0) {
								
								taxBillingDto.setIsFeeChange(false);
								taxBillingDto.setIsPersonChange(false);
								taxBillingDto.setIsPeriodChange(false);
								taxBillingDto.setIsDayChange(false);
								taxBillingDto.setIsBatchFee(false);
								adjustInvoiceTotalsWhenNecessary(taxBillingDto);
							}
							taxBillingDto.setFeeTypePersonDayFee(new BigDecimal("0.00"));
						}
					} else {
						taxBillingListDto = null;
						if (taxBillingDto.getFeesable().compareTo(new BigDecimal("0.00")) > 0) {
							
							taxBillingDto.setIsFeeChange(true);
							taxBillingDto.setIsPersonChange(true);
							taxBillingDto.setIsPeriodChange(true);
							taxBillingDto.setIsDayChange(true);
							taxBillingDto.setIsBatchFee(false);
							adjustInvoiceTotalsWhenNecessary(taxBillingDto);
						}
 					}
					
					if (taxBillingDto.getFeesable().compareTo(new BigDecimal("0.00")) > 0 || taxBillingDto.getCalculatedOn().compareTo(new BigDecimal("0.00")) > 0)  {
						
						
						taxBillingDto.setFeeTypeId(previousFeeTypeId);
						BeanUtils.copyProperties(taxBillingDto, billingTax);
						
						String rateType = taxBillingDto.getRateType();
						
						if (rateType.equalsIgnoreCase("PERCENT")) {
							rateType = "%";
							
						} else if (rateType.equalsIgnoreCase("FLAT AMOUNT")) {
							rateType = "FLAT";
							
						} else if (rateType.equalsIgnoreCase("PER PAID DAY")) {
							rateType = "FLATD";
							
						} else if (rateType.equalsIgnoreCase("PER PAYCHECK")) {
							rateType = "FLATC";
							
						} else if (rateType.equalsIgnoreCase("PER TIMECARD")) {
							rateType = "FLATT";
							
						} else {
							rateType = "?";
							
						} 
						
						/*// To avoid Data truncation - change it
						if (taxBillingDto.getDescription() != null && taxBillingDto.getDescription().length() > 50) {
							billingTax.setDescription(taxBillingDto.getDescription().substring(0, 49));
						}*/
						
						billingTax.setAmountBilledOn(taxBillingDto.getCalculatedOn());
						billingTax.setAmount(taxBillingDto.getFeesable());
						billingTax.setCalculateBy(rateType);
						billingTax.setUpdateDatetime(new Date());
						billingTax.setUpdateUser(updateUser);
						billingTax.setDeleted(0);
						billingTax.setCreateDatetime(new Date());
						billingTax.setUpdateCount(0);
						billingTax.setIsFlat(0);
						billingTax.setCountry("US");
						billingTax.setWorkDate(taxBillingDto.getWorkStartDate());
						
						billingTax.setTk1Value(billingTax.getTk1Value() == null || billingTax.getTk1Value() == "" ? null : billingTax.getTk1Value());
						billingTax.setTk2Value(billingTax.getTk2Value() == null || billingTax.getTk2Value() == "" ? null : billingTax.getTk2Value());
						billingTax.setTk3Value(billingTax.getTk3Value() == null || billingTax.getTk3Value() == "" ? null : billingTax.getTk3Value());
						billingTax.setTk4Value(billingTax.getTk4Value() == null || billingTax.getTk4Value() == "" ? null : billingTax.getTk4Value());
						billingTax.setTk5Value(billingTax.getTk5Value() == null || billingTax.getTk5Value() == "" ? null : billingTax.getTk5Value());
						billingTax.setTk6Value(billingTax.getTk6Value() == null || billingTax.getTk6Value() == "" ? null : billingTax.getTk6Value());
						billingTax.setTk7Value(billingTax.getTk7Value() == null || billingTax.getTk7Value() == "" ? null : billingTax.getTk7Value());
						billingTax.setTk8Value(billingTax.getTk8Value() == null || billingTax.getTk8Value() == "" ? null : billingTax.getTk8Value());
						billingTax.setTk9Value(billingTax.getTk9Value() == null || billingTax.getTk9Value() == "" ? null : billingTax.getTk9Value());
						billingTax.setTk10Value(billingTax.getTk10Value() == null || billingTax.getTk10Value() == "" ? null : billingTax.getTk10Value());
						
						billingDao.saveOrUpdateBillingTax(billingTax);
						
						updateYTDFees(billingFeesYTDList, "US", previousWorkState, previousFeeTypeId, taxBillingDto.getFeesable(), taxBillingDto.getCalculatedOn());
					}
				}
			}
		}
	}

	@Override
	public void processBatchLevelFee(Long invoiceGroupId, Integer clientId, Integer eorId, String payDate, Integer updateUser) {
		logger.info("GtnBillingServiceImpl -> processBatchLevelFee");
		
		Integer clientPayrollWeeks = 0;
		BigDecimal clientTotalGross = new BigDecimal("0.00");
		List<GtnTimecardBillingDto> batchLevelFeeList = new ArrayList<GtnTimecardBillingDto>();
		BatchBillingFee batchBillingFee = new BatchBillingFee();
		
		//Load Client Payroll Weeks
		clientPayrollWeeks =  this.gtnBillingDao.getClientPayrollWeeks(clientId); // all the time it is coming 0 in Existing
		batchLevelFeeList = this.gtnBillingDao.getBatchLevelFeeList(invoiceGroupId);
		Long previousBatchId = -1L;
		
		Integer i = 0 ;
		if (batchLevelFeeList != null && !batchLevelFeeList.isEmpty()) {
			
			while (i < batchLevelFeeList.size()) {
				
				GtnTimecardBillingDto batchLevelFeeListDto = new GtnTimecardBillingDto();
				GtnTimecardBillingDto batchLevelFeeDto = new GtnTimecardBillingDto();
				batchLevelFeeListDto = batchLevelFeeList.get(i);
				
				previousBatchId = batchLevelFeeListDto.getBatchId();
				BeanUtils.copyProperties(batchLevelFeeListDto, batchLevelFeeDto);
				
				while (batchLevelFeeListDto != null && batchLevelFeeListDto.getBatchId() == previousBatchId) {
					
					batchLevelFeeDto.setFeesable(new BigDecimal("0.00"));
					batchLevelFeeDto.setCalculatedOn(new BigDecimal("0.00"));
					
					if (clientTotalGross.compareTo(new BigDecimal("0.00")) == 0 && batchLevelFeeListDto.getNotBeforeClientTotalGross().compareTo(new BigDecimal("0.00")) > 0) {
						clientTotalGross = this.gtnBillingDao.getClientTotalGross(clientId);
					}
					
					if (clientPayrollWeeks >= batchLevelFeeListDto.getNotBeforeClientPayrollWeeks() && clientTotalGross.compareTo(batchLevelFeeListDto.getNotBeforeClientTotalGross()) >= 0) {

						if (batchLevelFeeListDto.getRateType().equalsIgnoreCase("FLAT AMOUNT")) {
							batchLevelFeeDto.setFeesable(batchLevelFeeListDto.getFeeRate().setScale(2, RoundingMode.HALF_UP));
							batchLevelFeeDto.setCalculatedOn(new BigDecimal("0.00"));
						} else {
							batchLevelFeeDto.setFeesable(new BigDecimal("0.00"));
							batchLevelFeeDto.setCalculatedOn(new BigDecimal("0.00"));
							invoiceMessage.setSeverity(ApplicationConstants.ERROR);
							invoiceMessage.setMessageType("GTN-FEEBAT");
							invoiceMessage.setDeleted(0);
							invoiceMessage.setMessage("Batch Fee - Unknown Fee Rate Type '" + batchLevelFeeListDto.getRateType() + "'");
							invoiceMessage.setInvoiceGroupId(invoiceGroupId);
							this.invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
							logger.info(invoiceMessage.getMessage());
						}
					}
					previousFeeTypeId = batchLevelFeeListDto.getFeeTypeId();
					previousBatchId = batchLevelFeeListDto.getBatchId();
					previousRateType = batchLevelFeeListDto.getRateType();
					
					batchLevelFeeDto.setPreviousRate(batchLevelFeeListDto.getFeeRate());
					batchLevelFeeDto.setPreviousDescription(batchLevelFeeListDto.getDescription());
					batchLevelFeeDto.setPreviousCapTotalInvoiceAmount(batchLevelFeeListDto.getCapTotalInvoiceAmount());
					batchLevelFeeDto.setPreviousMinimumInvoiceAmount(batchLevelFeeListDto.getMinimumInvoiceAmount());
					
					i = i + 1;
					if (i < batchLevelFeeList.size()) {
						batchLevelFeeListDto = batchLevelFeeList.get(i);
						
						BeanUtils.copyProperties(batchLevelFeeListDto, batchLevelFeeDto);
						
						if (batchLevelFeeListDto != null) {
							if (!batchLevelFeeListDto.getFeeTypeId().equals(previousFeeTypeId)) {
								batchLevelFeeDto.setIsFeeChange(true);
								batchLevelFeeDto.setIsPersonChange(true);
								batchLevelFeeDto.setIsPeriodChange(true);
								batchLevelFeeDto.setIsDayChange(true);
								batchLevelFeeDto.setIsBatchFee(true);
								adjustInvoiceTotalsWhenNecessary(batchLevelFeeDto);
							}
						}
					} else {
						
						batchLevelFeeDto.setIsFeeChange(true);
						batchLevelFeeDto.setIsPersonChange(true);
						batchLevelFeeDto.setIsPeriodChange(true);
						batchLevelFeeDto.setIsDayChange(true);
						batchLevelFeeDto.setIsBatchFee(true);
						adjustInvoiceTotalsWhenNecessary(batchLevelFeeDto);
						batchLevelFeeListDto = null;
					}
					if (batchLevelFeeDto.getFeesable().compareTo(new BigDecimal("0.00")) != 0)  {
						
						batchLevelFeeDto.setFeeTypeId(previousFeeTypeId);
						BeanUtils.copyProperties(batchLevelFeeDto, batchBillingFee);
						
						String rateType = batchLevelFeeDto.getRateType();
						
						if (rateType.equalsIgnoreCase("PERCENT")) {
							rateType = "%";
							
						} else if (rateType.equalsIgnoreCase("FLAT AMOUNT")) {
							rateType = "FLAT";
							
						} else if (rateType.equalsIgnoreCase("PER PAID DAY")) {
							rateType = "FLATD";
							
						} else if (rateType.equalsIgnoreCase("PER PAYCHECK")) {
							rateType = "FLATC";
							
						} else if (rateType.equalsIgnoreCase("PER TIMECARD")) {
							rateType = "FLATT";
							
						} else {
							rateType = "?";
						} 
						batchBillingFee.setFeeTypeId(previousFeeTypeId);
						batchBillingFee.setAmount(batchLevelFeeDto.getCalculatedOn());
						batchBillingFee.setAmount(batchLevelFeeDto.getFeesable());
						batchBillingFee.setCalculateBy(rateType);
						batchBillingFee.setUpdateDatetime(new Date());
						batchBillingFee.setUpdateUser(updateUser);
						batchBillingFee.setDeleted(0);
						batchBillingFee.setCreateDatetime(new Date());
						batchBillingFee.setUpdateCount(0);
						
						batchBillingFee.setTk1Value(batchBillingFee.getTk1Value() == null || batchBillingFee.getTk1Value() == "" ? null : batchBillingFee.getTk1Value());
						batchBillingFee.setTk2Value(batchBillingFee.getTk2Value() == null || batchBillingFee.getTk2Value() == "" ? null : batchBillingFee.getTk2Value());
						batchBillingFee.setTk3Value(batchBillingFee.getTk3Value() == null || batchBillingFee.getTk3Value() == "" ? null : batchBillingFee.getTk3Value());
						batchBillingFee.setTk4Value(batchBillingFee.getTk4Value() == null || batchBillingFee.getTk4Value() == "" ? null : batchBillingFee.getTk4Value());
						batchBillingFee.setTk5Value(batchBillingFee.getTk5Value() == null || batchBillingFee.getTk5Value() == "" ? null : batchBillingFee.getTk5Value());
						batchBillingFee.setTk6Value(batchBillingFee.getTk6Value() == null || batchBillingFee.getTk6Value() == "" ? null : batchBillingFee.getTk6Value());
						batchBillingFee.setTk7Value(batchBillingFee.getTk7Value() == null || batchBillingFee.getTk7Value() == "" ? null : batchBillingFee.getTk7Value());
						batchBillingFee.setTk8Value(batchBillingFee.getTk8Value() == null || batchBillingFee.getTk8Value() == "" ? null : batchBillingFee.getTk8Value());
						batchBillingFee.setTk9Value(batchBillingFee.getTk9Value() == null || batchBillingFee.getTk9Value() == "" ? null : batchBillingFee.getTk9Value());
						batchBillingFee.setTk10Value(batchBillingFee.getTk10Value() == null || batchBillingFee.getTk10Value() == "" ? null : batchBillingFee.getTk10Value());
						
						gtnBillingDao.saveOrUpdateBatchLevelBillingFee(batchBillingFee);
					}
				}
			}
		}
	}

	@Override
	public void processFeesOnWComp(Long invoiceGroupId, Integer clientId, Integer eorId, String payDate, Integer updateUser) {
		logger.info("GtnBillingServiceImpl -> processFeesOnWComp");
		
		Integer clientPayrollWeeks = 0;
		BigDecimal clientTotalGross = new BigDecimal("0.00");
		List<GtnTimecardBillingDto> wCompFeeList = new ArrayList<GtnTimecardBillingDto>();
		BillingWorkersComp wCompFee = new BillingWorkersComp();
		
		GtnTimecardBillingDto wCompDto = new GtnTimecardBillingDto();
		GtnTimecardBillingDto wCompListDto = new GtnTimecardBillingDto();
		
		//Load Client Payroll Weeks
		clientPayrollWeeks =  this.gtnBillingDao.getClientPayrollWeeks(clientId); // all the time it is coming 0 in Existing
		wCompFeeList = this.gtnBillingDao.getFeesableWCompList(invoiceGroupId);
		
		Integer i = 0 ;
		if (wCompFeeList != null && !wCompFeeList.isEmpty()) {
			
			while (i < wCompFeeList.size()) {
				
				wCompListDto = wCompFeeList.get(i);
				
				previousEorEmployeeId  = wCompListDto.getEorEmployeeId();
				
				BeanUtils.copyProperties(wCompListDto, wCompDto);
				
//				loadYTDsForFees
				List<GtnBillingFeeDto> billingFeesYTDList = this.gtnBillingDao.getBillingFeesYTDList(eorId, invoiceGroupId, wCompListDto.getEorEmployeeId(), payDate);
				
				boolean isFirstRowForEmployee = true;
				wCompDto.setLastYtdFeeForEmployee(-1);
				
				if (billingFeesYTDList != null && !billingFeesYTDList.isEmpty()) {
					
					for (GtnBillingFeeDto gtnBillingFeeDto : billingFeesYTDList) {
						
						wCompDto.setLastYtdFeeForEmployee(wCompDto.getLastYtdFeeForEmployee() + 1);
						wCompDto.setCountryFee(gtnBillingFeeDto.getCountry());
						wCompDto.setStateFee(gtnBillingFeeDto.getState());
						wCompDto.setFeeTypeId(gtnBillingFeeDto.getFeeTypeId());
						wCompDto.setAmountFee(gtnBillingFeeDto.getAmount());
						wCompDto.setAmountBilledOnFees(gtnBillingFeeDto.getAmountBilledOn()); // setCalculatedOnFees
					}
					
					while (wCompListDto != null && previousEorEmployeeId == wCompListDto.getEorEmployeeId()) {
						wCompDto.setFeesable(new BigDecimal("0.00"));
						wCompDto.setCalculatedOn(new BigDecimal("0.00"));
						
						//if the fee needs the total client gross, fetch it.
						if (clientTotalGross.compareTo(new BigDecimal("0.00")) == 0 && wCompListDto.getNotBeforeClientTotalGross().compareTo(new BigDecimal("0.00")) > 0) {
							clientTotalGross = this.gtnBillingDao.getClientTotalGross(clientId);
						}
						
						if ((clientPayrollWeeks >= wCompListDto.getNotBeforeClientPayrollWeeks()) && (clientTotalGross.add(wCompListDto.getSumFeesableAmount()).compareTo(wCompListDto.getNotBeforeClientTotalGross()) >= 0)) {
							if (wCompListDto.getRateType().equalsIgnoreCase("PERCENT")) {
								wCompDto.setFeesable(wCompListDto.getSumFeesableAmount().multiply(wCompListDto.getFeeRate()).divide(new BigDecimal("100.00"), 2, RoundingMode.HALF_UP));
								wCompDto.setCalculatedOn(wCompListDto.getSumFeesableAmount());
							} else if (wCompListDto.getRateType().equalsIgnoreCase("FLAT AMOUNT")) {
								if (isFirstRowForEmployee || !previousFeeTypeId.equals(wCompListDto.getFeeTypeId())) {
									wCompDto.setFeesable(wCompListDto.getFeeRate().setScale(2, RoundingMode.HALF_UP));
									wCompDto.setCalculatedOn(new BigDecimal("0.00"));
								}
							} else if (wCompListDto.getRateType().equalsIgnoreCase("PER PAID DAY")) {
								if (!wCompListDto.getWorkStartDate().equals(previousWorkStartDate) || !previousFeeTypeId.equals(wCompListDto.getFeeTypeId())) {
									wCompDto.setFeesable(wCompListDto.getFeeRate().setScale(2, RoundingMode.HALF_UP));
									wCompDto.setCalculatedOn(wCompListDto.getSumFeesableAmount());
								}
							} else if (wCompListDto.getRateType().equalsIgnoreCase("PER PAYCHECK")) {
								if ((wCompDto.getBatchId() > 0 && isFirstRowForEmployee) || (wCompDto.getBatchId() ==0 && wCompListDto.getInvoiceSheetId() != previousInvoiceSheetId) || (!previousFeeTypeId.equals(wCompListDto.getFeeTypeId()))) {
									wCompDto.setFeesable(wCompListDto.getFeeRate().setScale(2, RoundingMode.HALF_UP));
									wCompDto.setCalculatedOn(wCompListDto.getSumFeesableAmount());
								}
							} else {
								wCompDto.setFeesable(new BigDecimal("0.00"));
								wCompDto.setCalculatedOn(new BigDecimal("0.00"));
								invoiceMessage.setSeverity(ApplicationConstants.ERROR);
								invoiceMessage.setMessageType("GTN-FEETAX");
								invoiceMessage.setDeleted(0);
								invoiceMessage.setMessage("Employee - " + wCompListDto.getSsn() + " - " + wCompDto.getLastName() + ", " + wCompDto.getFirstName() + " - WComp - Unknown Fee Rate Type '" + wCompListDto.getRateType());
								invoiceMessage.setInvoiceGroupId(invoiceGroupId);
								this.invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
								logger.info(invoiceMessage.getMessage());
							}
							
							if (clientTotalGross.compareTo(wCompListDto.getNotBeforeClientTotalGross()) < 0) {
								BigDecimal originalCalculatedOn = wCompDto.getCalculatedOn();
								wCompDto.setCalculatedOn(wCompListDto.getNotBeforeClientTotalGross().subtract(clientTotalGross));
								wCompDto.setFeesable(wCompDto.getFeesable().multiply(wCompDto.getCalculatedOn()).divide(originalCalculatedOn, 2, RoundingMode.HALF_UP)); //Prorate Fee amount
							}
							
							if (wCompDto.getFeesable().compareTo(new BigDecimal("0.00")) > 0) {
								//If Annual Limit specified, check YTD
								if (wCompListDto.getFeeLimit().compareTo(new BigDecimal("0.00")) > 0) {
									//Cap if necessary
									BigDecimal ytdFeesCalculatedOn = this.getYTDFeesCalculatedOn("US", wCompListDto.getState(), wCompListDto.getFeeTypeId());
									
									if (ytdFeesCalculatedOn.compareTo(wCompListDto.getFeeLimit()) >= 0) {
										wCompDto.setFeesable(new BigDecimal("0.00"));
									} else if (ytdFeesCalculatedOn.add(wCompDto.getCalculatedOn()).compareTo(wCompListDto.getFeeLimit()) > 0) {
										BigDecimal originalCalculatedOn = wCompDto.getCalculatedOn();
										wCompDto.setCalculatedOn(wCompListDto.getFeeLimit().subtract(ytdFeesCalculatedOn));
										wCompDto.setFeesable(wCompDto.getFeesable().multiply(wCompDto.getCalculatedOn()).divide(originalCalculatedOn, 2, RoundingMode.HALF_UP)); //Prorate Fee amount
									}
								}
							}
						}
						
						previousStartOfWeek = wCompListDto.getStartOfWeek();
						previousWorkStartDate = wCompListDto.getWorkStartDate();
						previousFeeTypeId = wCompListDto.getFeeTypeId();
						previousInvoiceSheetId = wCompListDto.getInvoiceSheetId();
						previousContractUnionScheduleOccupationId = wCompListDto.getContractUnionScheduleOccupationId();
						previousWorkPeriod = wCompListDto.getWorkPeriod();
						previousState = wCompListDto.getState();
						previousRateType = wCompListDto.getRateType();
						wCompDto.setPreviousRate(wCompListDto.getFeeRate());
						wCompDto.setPreviousDescription(wCompListDto.getDescription());
						wCompDto.setPreviousCapTotalInvoiceAmount(wCompListDto.getCapTotalInvoiceAmount());
						wCompDto.setPreviousMinimumInvoiceAmount(wCompListDto.getMinimumInvoiceAmount());
						wCompDto.setPreviousCapPersonInvoiceAmount(wCompListDto.getCapPersonInvoiceAmount());
						wCompDto.setPreviousPersonMinimumInvoiceAmount(wCompListDto.getMinimumPersonInvoiceAmount());
						wCompDto.setPreviousCapPersonPeriodInvoiceAmount(wCompListDto.getCapPersonPeriodInvoiceAmount());
						wCompDto.setPreviousMinimumPersonPeriodInvoiceAmount(wCompListDto.getMinimumPersonPeriodInvoiceAmount());
						wCompDto.setPreviousCapPersonDayInvoiceAmount(wCompListDto.getCapPersonDayInvoiceAmount());
						wCompDto.setPreviousMinimumPersonDayInvoiceAmount(wCompListDto.getMinimumPersonDayInvoiceAmount());
						
						clientTotalGross = clientTotalGross.add(wCompListDto.getSumFeesableAmount());
						isFirstRowForEmployee = false;
						i = i + 1;
						if (i < wCompFeeList.size()) {
							wCompListDto = wCompFeeList.get(i);
							if (wCompListDto != null) {
								if (!wCompListDto.getFeeTypeId().equals(previousFeeTypeId)) {
									// Fee Changed
									if (wCompDto.getFeesable().compareTo(new BigDecimal("0.00")) > 0) {
										
										wCompDto.setIsFeeChange(true);
										wCompDto.setIsPersonChange(true);
										wCompDto.setIsPeriodChange(true);
										wCompDto.setIsDayChange(true);
										wCompDto.setIsBatchFee(false);
										adjustInvoiceTotalsWhenNecessary(wCompDto);
									}
									wCompDto.setFeeTypePersonFee(new BigDecimal("0.00"));
									wCompDto.setFeeTypePersonPeriodFee(new BigDecimal("0.00"));
									wCompDto.setFeeTypePersonDayFee(new BigDecimal("0.00"));
								} else if (wCompListDto.getEorEmployeeId() != previousEorEmployeeId) {
									// Employee Changed
									if (wCompDto.getFeesable().compareTo(new BigDecimal("0.00")) > 0) {
										
										wCompDto.setIsFeeChange(false);
										wCompDto.setIsPersonChange(true);
										wCompDto.setIsPeriodChange(true);
										wCompDto.setIsDayChange(true);
										wCompDto.setIsBatchFee(false);
										adjustInvoiceTotalsWhenNecessary(wCompDto);
									}
									wCompDto.setFeeTypePersonFee(new BigDecimal("0.00"));
									wCompDto.setFeeTypePersonPeriodFee(new BigDecimal("0.00"));
									wCompDto.setFeeTypePersonDayFee(new BigDecimal("0.00"));
									
								} else if (wCompListDto.getWorkPeriod() != previousWorkPeriod) {
									
									//Period Changed
									if (wCompDto.getFeesable().compareTo(new BigDecimal("0.00")) > 0) {
										
										wCompDto.setIsFeeChange(false);
										wCompDto.setIsPersonChange(false);
										wCompDto.setIsPeriodChange(true);
										wCompDto.setIsDayChange(true);
										wCompDto.setIsBatchFee(false);
										adjustInvoiceTotalsWhenNecessary(wCompDto);
									}
									wCompDto.setFeeTypePersonPeriodFee(new BigDecimal("0.00"));
									wCompDto.setFeeTypePersonDayFee(new BigDecimal("0.00"));
									
								} else if (!wCompListDto.getWorkStartDate().equals(previousWorkStartDate)) {
									
									//Day Changed
									if (wCompDto.getFeesable().compareTo(new BigDecimal("0.00")) > 0) {
										
										wCompDto.setIsFeeChange(false);
										wCompDto.setIsPersonChange(false);
										wCompDto.setIsPeriodChange(false);
										wCompDto.setIsDayChange(true);
										wCompDto.setIsBatchFee(false);
										adjustInvoiceTotalsWhenNecessary(wCompDto);
									}
									wCompDto.setFeeTypePersonDayFee(new BigDecimal("0.00"));
									
								} else if (wCompDto.getFeesable().compareTo(new BigDecimal("0.00")) > 0) {
									
									wCompDto.setIsFeeChange(false);
									wCompDto.setIsPersonChange(false);
									wCompDto.setIsPeriodChange(false);
									wCompDto.setIsDayChange(false);
									wCompDto.setIsBatchFee(false);
									adjustInvoiceTotalsWhenNecessary(wCompDto);
								}
								wCompDto.setFeeTypePersonDayFee(new BigDecimal("0.00"));
							}
						} else {
							wCompListDto = null;
							if (wCompDto.getFeesable().compareTo(new BigDecimal("0.00")) > 0) {
								
								wCompDto.setIsFeeChange(true);
								wCompDto.setIsPersonChange(true);
								wCompDto.setIsPeriodChange(true);
								wCompDto.setIsDayChange(true);
								wCompDto.setIsBatchFee(false);
								adjustInvoiceTotalsWhenNecessary(wCompDto);
							}
	 					}
						
						if (wCompDto.getFeesable().compareTo(new BigDecimal("0.00")) > 0 || wCompDto.getCalculatedOn().compareTo(new BigDecimal("0.00")) > 0)  {
							
							wCompDto.setFeeTypeId(previousFeeTypeId);
							BeanUtils.copyProperties(wCompDto, wCompFee);
							
							String rateType = wCompDto.getRateType();
							
							if (rateType.equalsIgnoreCase("PERCENT")) {
								rateType = "%";
								
							} else if (rateType.equalsIgnoreCase("FLAT AMOUNT")) {
								rateType = "FLAT";
								
							} else if (rateType.equalsIgnoreCase("PER PAID DAY")) {
								rateType = "FLATD";
								
							} else if (rateType.equalsIgnoreCase("PER PAYCHECK")) {
								rateType = "FLATC";
								
							} else if (rateType.equalsIgnoreCase("PER TIMECARD")) {
								rateType = "FLATT";
								
							} else {
								rateType = "?";
								
							} 
							
							/*// To avoid Data truncation - change it
							if (wCompDto.getDescription() != null && wCompDto.getDescription().length() > 50) {
								billingTax.setDescription(wCompDto.getDescription().substring(0, 49));
							}*/
							
							wCompFee.setAmountBilledOn(wCompDto.getCalculatedOn());
							wCompFee.setAmount(wCompDto.getFeesable());
							wCompFee.setCalculateBy(rateType);
							wCompFee.setUpdateDatetime(new Date());
							wCompFee.setUpdateUser(updateUser);
							wCompFee.setDeleted(0);
							wCompFee.setCreateDatetime(new Date());
							wCompFee.setUpdateCount(0);
							wCompFee.setIsFlat(0);
							wCompFee.setCountry("US");
							wCompFee.setWorkDate(wCompDto.getWorkStartDate());
							wCompFee.setTaxableAmount(new BigDecimal("0.00"));
							
							wCompFee.setTk1Value(wCompFee.getTk1Value() == null || wCompFee.getTk1Value() == "" ? null : wCompFee.getTk1Value());
							wCompFee.setTk2Value(wCompFee.getTk2Value() == null || wCompFee.getTk2Value() == "" ? null : wCompFee.getTk2Value());
							wCompFee.setTk3Value(wCompFee.getTk3Value() == null || wCompFee.getTk3Value() == "" ? null : wCompFee.getTk3Value());
							wCompFee.setTk4Value(wCompFee.getTk4Value() == null || wCompFee.getTk4Value() == "" ? null : wCompFee.getTk4Value());
							wCompFee.setTk5Value(wCompFee.getTk5Value() == null || wCompFee.getTk5Value() == "" ? null : wCompFee.getTk5Value());
							wCompFee.setTk6Value(wCompFee.getTk6Value() == null || wCompFee.getTk6Value() == "" ? null : wCompFee.getTk6Value());
							wCompFee.setTk7Value(wCompFee.getTk7Value() == null || wCompFee.getTk7Value() == "" ? null : wCompFee.getTk7Value());
							wCompFee.setTk8Value(wCompFee.getTk8Value() == null || wCompFee.getTk8Value() == "" ? null : wCompFee.getTk8Value());
							wCompFee.setTk9Value(wCompFee.getTk9Value() == null || wCompFee.getTk9Value() == "" ? null : wCompFee.getTk9Value());
							wCompFee.setTk10Value(wCompFee.getTk10Value() == null || wCompFee.getTk10Value() == "" ? null : wCompFee.getTk10Value());
							
							billingDao.saveOrUpdateBillingWorkersComp(wCompFee);
							
							updateYTDFees(billingFeesYTDList, "US", previousWorkState, previousFeeTypeId, wCompDto.getFeesable(), wCompDto.getCalculatedOn());
						}
					}
				}
			}
		}
	}

	private void updateYTDFees(List<GtnBillingFeeDto> billingFeesYTDList, String country, String state, Integer feeTypeId, BigDecimal fee, BigDecimal calculatedOn) { 
		logger.info("GtnBillingServiceImpl -> updateYTDFees");
		
		GtnBillingFeeDto billingFeeDto = new GtnBillingFeeDto();
		
		BigDecimal previousAmount = new BigDecimal("0.00");
		BigDecimal previousCalculatedOnFee = new BigDecimal("0.00");
		
		for (int i = 0; i < billingFeesYTDList.size(); i++) {

			billingFeeDto = billingFeesYTDList.get(i);
			
			if (billingFeeDto.getCountry().equals(country) && billingFeeDto.getState().equals(state) && (feeTypeId != null && billingFeeDto.getFeeTypeId().equals(feeTypeId))) {
				
				billingFeeDto.setAmount(billingFeeDto.getAmount().add(fee).add(previousAmount));
				billingFeeDto.setAmountBilledOn(billingFeeDto.getAmountBilledOn().add(calculatedOn).add(previousCalculatedOnFee));
				
				previousAmount = billingFeeDto.getAmount(); 
				previousCalculatedOnFee = billingFeeDto.getAmountBilledOn();
				return;
			}
		}
		
		billingFeeDto.setCountry(country);
		billingFeeDto.setState(state);
		billingFeeDto.setFeeTypeId(feeTypeId);
		billingFeeDto.setAmount(fee);
		billingFeeDto.setAmountBilledOn(calculatedOn);
		
		billingFeesYTDList.add(billingFeeDto);
	}
	//------------ Delete Fees ------------------------//

	@Override
	public Integer deleteBillingfee(Long invoiceGroupId) throws Exception {
		logger.info("GtnBillingServiceImpl -> deleteBillingfee");
		return this.gtnBillingDao.deleteBillingfee(invoiceGroupId);
	}


	/*@Override
	public Integer deleteBatchLevelfee(Long invoiceGroupId) throws Exception {
		logger.info("GtnBillingServiceImpl -> deleteBatchLevelfee");
		return this.gtnBillingDao.deleteBatchLevelfee(invoiceGroupId);
	}*/


	@Override
	public Integer deleteBillingFeesForFringes(Long invoiceGroupId) throws Exception {
		logger.info("GtnBillingServiceImpl -> deleteBillingFeesForFringes");
		return this.gtnBillingDao.deleteBillingFeesForFringes(invoiceGroupId);
	}


	@Override
	public Integer deleteBillingFeesForTaxes(Long invoiceGroupId) throws Exception {
		logger.info("GtnBillingServiceImpl -> deleteBillingFeesForTaxes");
		return this.gtnBillingDao.deleteBillingFeesForTaxes(invoiceGroupId);
	}


	@Override
	public Integer deleteBillingFeesForWcomp(Long invoiceGroupId) throws Exception {
		logger.info("GtnBillingServiceImpl -> deleteBillingFeesForWcomp");
		return this.gtnBillingDao.deleteBillingFeesForWcomp(invoiceGroupId);
	}

}
