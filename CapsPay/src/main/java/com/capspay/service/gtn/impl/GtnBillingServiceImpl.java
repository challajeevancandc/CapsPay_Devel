package com.capspay.service.gtn.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static com.capspay.utils.ApplicationConstants.ERROR;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Optional;
import java.util.Set;
import java.util.HashSet;


import com.capspay.service.setup.FeeCalculationService;
import com.capspay.utils.CommonUtil;
import org.apache.commons.lang3.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.BeansException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.AdjustBillingDao;
import com.capspay.dao.gtn.GtnBillingDao;
import com.capspay.dao.gtn.InvoiceMessageDao;
import com.capspay.dto.gtn.GtnBillingFeeDto;
import com.capspay.dto.gtn.GtnTimecardBillingDto;
import com.capspay.model.eor.BillingFee;
import com.capspay.model.gtn.BatchBillingFee;
import com.capspay.model.gtn.InvoiceMessage;
import com.capspay.service.gtn.GtnBillingService;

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

    @Autowired
    FeeCalculationService feeCalculationService;
	
	HashMap<Integer, BigDecimal> feeTypeInvoiceFee = new HashMap<Integer, BigDecimal>();
	
	/*long previousInvoiceSheetId = -1;
	int previousWorkPeriod = -1;
	Integer previousFringeRuleLineId = -1;*/
	int lastYTDFeesForEmployee =-1;
	
	String previousStartOfWeek = EMPTY_STRING;
	String previousState       = EMPTY_STRING;
	String previousTk1         = EMPTY_STRING;
	String previousTk2         = EMPTY_STRING;
	String previousTk3         = EMPTY_STRING;
	String previousTk4         = EMPTY_STRING;
	String previousTk5         = EMPTY_STRING;
	String previousTk6         = EMPTY_STRING;
	String previousTk7         = EMPTY_STRING;
	String previousTk8         = EMPTY_STRING;
	String previousTk9         = EMPTY_STRING;
	String previousTk10        = EMPTY_STRING;
	String previousRateType    = EMPTY_STRING;
	
	InvoiceMessage invoiceMessage = new InvoiceMessage();
	
	@Transactional (propagation = Propagation.REQUIRES_NEW) 
	public boolean processFeeOnGross(Long invoiceGroupId, Integer clientId, Integer eorId, String payDate, Integer updateUser) {
		logger.info("processFeeOnGross - Started");
		try {
			feeTypeInvoiceFee = new HashMap<Integer, BigDecimal>();
			HashMap<String, BigDecimal> feeTypeCapAmounts = new HashMap<String, BigDecimal>();
			Integer clientPayrollWeeks = 0;
			String previousWorkStartDate = EMPTY_STRING;
			String previousWorkState   = EMPTY_STRING;
			long previousEorEmployeeId = -1;
			Integer previousFeeTypeId = -1;
			long previousTimecardHeaderId = -1;
			Integer previousContractUnionScheduleOccupationId = -1;
			long previousInvoiceSheetId = -1;
			int previousWorkPeriod = -1;
			
			BigDecimal clientTotalGross = BigDecimal.ZERO;
			List<GtnTimecardBillingDto> feesableGrossNonFlatList = new ArrayList<GtnTimecardBillingDto>();
			BillingFee billingFee = new BillingFee();
			
			//Load Client Payroll Weeks
			clientPayrollWeeks =  gtnBillingDao.getClientPayrollWeeks(clientId); 
			
			// get feesable Non Flat List 
			feesableGrossNonFlatList = gtnBillingDao.getFeesableGrossNonFlatList(invoiceGroupId);
			
			if (feesableGrossNonFlatList != null && !feesableGrossNonFlatList.isEmpty()) {
				GtnTimecardBillingDto gtnTimecardBillingListDto = new GtnTimecardBillingDto();
				GtnTimecardBillingDto gtnTimecardBillingDto = new GtnTimecardBillingDto();
				
				Iterator<GtnTimecardBillingDto> feesableGrossListIterator = feesableGrossNonFlatList.iterator();	
				
				gtnTimecardBillingListDto = feesableGrossListIterator.next();
				
				while (gtnTimecardBillingListDto != null) {
					
					gtnTimecardBillingDto = new GtnTimecardBillingDto();
					
					BeanUtils.copyProperties(gtnTimecardBillingListDto, gtnTimecardBillingDto);
					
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
					}
					gtnTimecardBillingDto.setFeeTypePersonFee(BigDecimal.ZERO);
					gtnTimecardBillingDto.setFeeTypePersonPeriodFee(BigDecimal.ZERO);
					gtnTimecardBillingDto.setFeeTypePersonDayFee(BigDecimal.ZERO);
					
					logger.info("===================================================");
					//logger.info("Fees for Employee #: " + gtnTimecardBillingListDto.getSsn());
					logger.info("===================================================");
					
					final Set<String> perPaycheckPerFeeTypeAppliedHeaderIds = new HashSet<>();
					final Set<String> perPaycheckPerFeeTypeAppliedEmployeeIds = new HashSet<>();

					while (gtnTimecardBillingListDto != null && gtnTimecardBillingListDto.getEorEmployeeId() == previousEorEmployeeId) {
						
						if (!previousFeeTypeId.equals(gtnTimecardBillingListDto.getFeeTypeId())) {
							
							logger.info("===================================================");
							logger.info("Gross Fees - Fee Type ID: " + gtnTimecardBillingListDto.getFeeTypeId());
							logger.info("===================================================");
       		            	isFirstRowForEmployee = false;
							gtnTimecardBillingDto.setFeeTypePersonFee(BigDecimal.ZERO);
							gtnTimecardBillingDto.setFeeTypePersonPeriodFee(BigDecimal.ZERO);
							gtnTimecardBillingDto.setFeeTypePersonDayFee(BigDecimal.ZERO);
						}
						
						gtnTimecardBillingDto.setFeesable(BigDecimal.ZERO);
						gtnTimecardBillingDto.setCalculatedOn(BigDecimal.ZERO);
						
						//if the fee needs the total client gross, fetch it.
						if ((clientTotalGross.compareTo(BigDecimal.ZERO) == 0) && gtnTimecardBillingListDto.getNotBeforeClientTotalGross().compareTo(BigDecimal.ZERO) > 0) {
							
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
									gtnTimecardBillingDto.setCalculatedOn(BigDecimal.ZERO);
								}
							} else if (gtnTimecardBillingListDto.getRateType().equalsIgnoreCase("PER PAID DAY")) {
								
								if (!gtnTimecardBillingDto.getWorkStartDate().equals(previousWorkStartDate) || !previousFeeTypeId.equals(gtnTimecardBillingListDto.getFeeTypeId())) {
									
									gtnTimecardBillingDto.setFeesable(gtnTimecardBillingListDto.getFeeRate().setScale(2, RoundingMode.HALF_UP));
									gtnTimecardBillingDto.setCalculatedOn(gtnTimecardBillingListDto.getSumFeesableAmount());
									
								}
							} else if (gtnTimecardBillingListDto.getRateType().equalsIgnoreCase("PER PAYCHECK") && CommonUtil.nullCheck(gtnTimecardBillingListDto.getIsCheckPerTimecard()) == 0) {
									Integer eorEmployeeId = gtnTimecardBillingListDto.getEorEmployeeId();
								if (!perPaycheckPerFeeTypeAppliedEmployeeIds.contains(gtnTimecardBillingListDto.getFeeTypeId()+"-"+eorEmployeeId)) {									
									gtnTimecardBillingDto.setFeesable(gtnTimecardBillingListDto.getFeeRate().setScale(2, RoundingMode.HALF_UP));
									gtnTimecardBillingDto.setCalculatedOn(gtnTimecardBillingListDto.getSumFeesableAmount());
									perPaycheckPerFeeTypeAppliedEmployeeIds.add(gtnTimecardBillingListDto.getFeeTypeId()+"-"+eorEmployeeId);
								}
							}
							else if(CommonUtil.nullCheck(gtnTimecardBillingListDto.getIsCheckPerTimecard()) > 0 && "PER PAYCHECK".equalsIgnoreCase(gtnTimecardBillingListDto.getRateType())){
									Long headerId = gtnTimecardBillingListDto.getTimecardHeaderId();
								if(!perPaycheckPerFeeTypeAppliedHeaderIds.contains(gtnTimecardBillingListDto.getFeeTypeId()+"-"+headerId)) {
									gtnTimecardBillingDto.setFeesable(gtnTimecardBillingListDto.getFeeRate().setScale(2, RoundingMode.HALF_UP));
									gtnTimecardBillingDto.setCalculatedOn(gtnTimecardBillingListDto.getSumFeesableAmount());
									perPaycheckPerFeeTypeAppliedHeaderIds.add(gtnTimecardBillingListDto.getFeeTypeId()+"-"+headerId);
									}

							} else if (gtnTimecardBillingListDto.getRateType().equalsIgnoreCase("PER TIMECARD")) {
								
								if (gtnTimecardBillingListDto.getWorkPeriod() != previousWorkPeriod || !previousFeeTypeId.equals(gtnTimecardBillingListDto.getFeeTypeId())) {
									
									gtnTimecardBillingDto.setFeesable(gtnTimecardBillingListDto.getFeeRate().setScale(2, RoundingMode.HALF_UP));
									gtnTimecardBillingDto.setCalculatedOn(gtnTimecardBillingListDto.getSumFeesableAmount());
								}
								
							} else {
								gtnTimecardBillingDto.setFeesable(BigDecimal.ZERO);
								gtnTimecardBillingDto.setCalculatedOn(BigDecimal.ZERO);
								
								//Insert Error Message into InvoiceMessages
								invoiceMessage.setInvoiceGroupId(invoiceGroupId);
								invoiceMessage.setSeverity(ERROR);
								invoiceMessage.setMessage("Employee - " + gtnTimecardBillingListDto.getSsn() + " - " + gtnTimecardBillingListDto.getLastName() + " - " + gtnTimecardBillingListDto.getFirstName() + " - Unknown Fee Rate Type " + gtnTimecardBillingListDto.getRateType());
								invoiceMessage.setMessageType("GTN-FEEGRS");
								invoiceMessage.setDeleted(0);
								invoiceMessage.setCreatedUser(updateUser);
								invoiceMessage.setCreatedDatetime(new Date());
								if (invoiceMessage.getInvoiceGroupId() == null || invoiceMessage.getInvoiceGroupId() == 0) {
									invoiceMessage.setInvoiceGroupId(null);
								}
								if (invoiceMessage.getInvoiceSheetId() == null || invoiceMessage.getInvoiceSheetId() == 0) {
									invoiceMessage.setInvoiceSheetId(null);
								}
								this.invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
								return false;
							}
						}
						
						if (clientTotalGross.compareTo(gtnTimecardBillingListDto.getNotBeforeClientTotalGross()) < 0) {
							
							BigDecimal originalAmountCalculatedOn = gtnTimecardBillingDto.getCalculatedOn();
							gtnTimecardBillingDto.setCalculatedOn(gtnTimecardBillingListDto.getNotBeforeClientTotalGross().subtract(clientTotalGross));
							if (originalAmountCalculatedOn.compareTo(BigDecimal.ZERO) > 0) {
								gtnTimecardBillingDto.setFeesable(gtnTimecardBillingDto.getFeesable().multiply(gtnTimecardBillingDto.getCalculatedOn()).divide(originalAmountCalculatedOn, 2, RoundingMode.HALF_UP));
							} else {
								gtnTimecardBillingDto.setFeesable(BigDecimal.ZERO);
							}
						}
						
						if (gtnTimecardBillingDto.getFeesable().compareTo(BigDecimal.ZERO) > 0) {
							//If Annual Limit specified, check YTD
							
							if (gtnTimecardBillingDto.getFeeLimit().compareTo(BigDecimal.ZERO) > 0) {
								
								BigDecimal ytdFeesCalculatedOn = this.getYTDFeesCalculatedOn("US", gtnTimecardBillingListDto.getState(), gtnTimecardBillingListDto.getFeeTypeId());
								
								if (ytdFeesCalculatedOn.compareTo(gtnTimecardBillingDto.getFeeLimit()) >= 0) {
									gtnTimecardBillingDto.setFeesable(BigDecimal.ZERO);
								} else if (ytdFeesCalculatedOn.add(gtnTimecardBillingDto.getCalculatedOn()).compareTo(gtnTimecardBillingDto.getFeeLimit()) > 0) {
									BigDecimal originalCalculatedOn = gtnTimecardBillingDto.getCalculatedOn();
									gtnTimecardBillingDto.setCalculatedOn(gtnTimecardBillingListDto.getFeeLimit().subtract(ytdFeesCalculatedOn));
									
									if (originalCalculatedOn.compareTo(BigDecimal.ZERO) > 0) {
										gtnTimecardBillingDto.setFeesable(gtnTimecardBillingDto.getFeeLimit().multiply(gtnTimecardBillingDto.getCalculatedOn()).divide(originalCalculatedOn, 2, RoundingMode.HALF_UP));
									} else {
										gtnTimecardBillingDto.setFeesable(BigDecimal.ZERO);
									}
								}
							}
						}
						
						previousInvoiceSheetId = gtnTimecardBillingListDto.getInvoiceSheetId();
						previousTimecardHeaderId = gtnTimecardBillingListDto.getTimecardHeaderId();
						previousFeeTypeId = gtnTimecardBillingListDto.getFeeTypeId();
						previousContractUnionScheduleOccupationId = gtnTimecardBillingListDto.getContractUnionScheduleOccupationId();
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
						
						if (feesableGrossListIterator.hasNext()) {
							gtnTimecardBillingListDto = feesableGrossListIterator.next();
							
							if (gtnTimecardBillingListDto != null) {
								
								//gtnTimecardBillingListDto.setFeesable(gtnTimecardBillingDto.getFeesable());
								if (!gtnTimecardBillingListDto.getFeeTypeId().equals(previousFeeTypeId)) {
									
									/*gtnTimecardBillingListDto.setFeesable(BigDecimal.ZERO);
									gtnTimecardBillingListDto.setCalculatedOn(BigDecimal.ZERO);*/
									
									if (gtnTimecardBillingDto.getFeesable().compareTo(BigDecimal.ZERO) > 0) {
										//Fee changed
										gtnTimecardBillingDto.setIsFeeChange(true);
										gtnTimecardBillingDto.setIsPersonChange(true);
										gtnTimecardBillingDto.setIsPeriodChange(true);
										gtnTimecardBillingDto.setIsDayChange(true);
										gtnTimecardBillingDto.setIsBatchFee(false);
										gtnTimecardBillingDto.setPreviousFeeTypeId(previousFeeTypeId);
										enrichDtoWithFeePeriodCap(gtnTimecardBillingDto, clientId, feeTypeCapAmounts);
										adjustInvoiceTotalsWhenNecessary(gtnTimecardBillingDto);
									}
									
									gtnTimecardBillingDto.setFeeTypePersonFee(BigDecimal.ZERO);
									gtnTimecardBillingDto.setFeeTypePersonPeriodFee(BigDecimal.ZERO);
									gtnTimecardBillingDto.setFeeTypePersonDayFee(BigDecimal.ZERO);
									
								} else if (gtnTimecardBillingListDto.getEorEmployeeId() != previousEorEmployeeId) {
									//Employee changed
									if (gtnTimecardBillingDto.getFeesable().compareTo(new BigDecimal("0.0")) > 0) {
										
										gtnTimecardBillingDto.setIsFeeChange(false);
										gtnTimecardBillingDto.setIsPersonChange(true);
										gtnTimecardBillingDto.setIsPeriodChange(true);
										gtnTimecardBillingDto.setIsDayChange(true);
										gtnTimecardBillingDto.setIsBatchFee(false);
										gtnTimecardBillingDto.setPreviousFeeTypeId(previousFeeTypeId);
										enrichDtoWithFeePeriodCap(gtnTimecardBillingDto, clientId, feeTypeCapAmounts);
										adjustInvoiceTotalsWhenNecessary(gtnTimecardBillingDto);
										
										gtnTimecardBillingDto.setFeeTypePersonFee(BigDecimal.ZERO);
										gtnTimecardBillingDto.setFeeTypePersonPeriodFee(BigDecimal.ZERO);
										gtnTimecardBillingDto.setFeeTypePersonDayFee(BigDecimal.ZERO);
										
									}
								} else if (gtnTimecardBillingListDto.getWorkPeriod() != previousWorkPeriod) {
									//Period changed
									if (gtnTimecardBillingDto.getFeesable().compareTo(new BigDecimal("0.0")) > 0) {
										
										gtnTimecardBillingDto.setIsFeeChange(false);
										gtnTimecardBillingDto.setIsPersonChange(false);
										gtnTimecardBillingDto.setIsPeriodChange(true);
										gtnTimecardBillingDto.setIsDayChange(true);
										gtnTimecardBillingDto.setIsBatchFee(false);
										gtnTimecardBillingDto.setPreviousFeeTypeId(previousFeeTypeId);
										enrichDtoWithFeePeriodCap(gtnTimecardBillingDto, clientId, feeTypeCapAmounts);
										adjustInvoiceTotalsWhenNecessary(gtnTimecardBillingDto);
										
										gtnTimecardBillingDto.setFeeTypePersonPeriodFee(BigDecimal.ZERO);
										gtnTimecardBillingDto.setFeeTypePersonDayFee(BigDecimal.ZERO);
										
									}
								} else if (!gtnTimecardBillingListDto.getWorkStartDate().equals(previousWorkStartDate)) {
									//Day changed
									if (gtnTimecardBillingDto.getFeesable().compareTo(new BigDecimal("0.0")) > 0) {
										
										gtnTimecardBillingDto.setIsFeeChange(false);
										gtnTimecardBillingDto.setIsPersonChange(false);
										gtnTimecardBillingDto.setIsPeriodChange(false);
										gtnTimecardBillingDto.setIsDayChange(true);
										gtnTimecardBillingDto.setIsBatchFee(false);
										gtnTimecardBillingDto.setPreviousFeeTypeId(previousFeeTypeId);
										enrichDtoWithFeePeriodCap(gtnTimecardBillingDto, clientId, feeTypeCapAmounts);
										adjustInvoiceTotalsWhenNecessary(gtnTimecardBillingDto);
										
										gtnTimecardBillingDto.setFeeTypePersonDayFee(BigDecimal.ZERO);
									}
								} else if (gtnTimecardBillingDto.getFeesable().compareTo(new BigDecimal("0.0")) > 0) {
									
									gtnTimecardBillingDto.setIsFeeChange(false);
									gtnTimecardBillingDto.setIsPersonChange(false);
									gtnTimecardBillingDto.setIsPeriodChange(false);
									gtnTimecardBillingDto.setIsDayChange(false);
									gtnTimecardBillingDto.setIsBatchFee(false);
									gtnTimecardBillingDto.setPreviousFeeTypeId(previousFeeTypeId);
									enrichDtoWithFeePeriodCap(gtnTimecardBillingDto, clientId, feeTypeCapAmounts);
									adjustInvoiceTotalsWhenNecessary(gtnTimecardBillingDto);
								}
							}
						} else {
							gtnTimecardBillingListDto = null;
							if (gtnTimecardBillingDto.getFeesable().compareTo(new BigDecimal("0.0")) > 0) {
								
								gtnTimecardBillingDto.setIsFeeChange(true);
								gtnTimecardBillingDto.setIsPersonChange(true);
								gtnTimecardBillingDto.setIsPeriodChange(true);
								gtnTimecardBillingDto.setIsDayChange(true);
								gtnTimecardBillingDto.setIsBatchFee(false);
								gtnTimecardBillingDto.setPreviousFeeTypeId(previousFeeTypeId);
								enrichDtoWithFeePeriodCap(gtnTimecardBillingDto, clientId, feeTypeCapAmounts);
								adjustInvoiceTotalsWhenNecessary(gtnTimecardBillingDto);
							}
						}

                        if (gtnTimecardBillingDto.getFeesable().compareTo(BigDecimal.ZERO) > 0 || gtnTimecardBillingDto.getCalculatedOn().compareTo(BigDecimal.ZERO) > 0) {
							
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
							
							if (gtnTimecardBillingDto != null && gtnTimecardBillingDto.getPreviousDescription() != null) {
								if (gtnTimecardBillingDto.getPreviousDescription().length() > 50) {
									// To avoid Data truncation - change 
									billingFee.setDescription(gtnTimecardBillingDto.getPreviousDescription().substring(0, 49));
								} else {
									billingFee.setDescription(gtnTimecardBillingDto.getPreviousDescription());
								}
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
							billingFee.setWorkDate(previousWorkStartDate);
							billingFee.setTaxableAmount(BigDecimal.ZERO);
							billingFee.setLineType("F");
							billingFee.setTimecardHeaderId(previousTimecardHeaderId);
							
							billingFee.setTk1Value(StringUtils.isBlank(billingFee.getTk1Value()) ? null : billingFee.getTk1Value());
							billingFee.setTk2Value(StringUtils.isBlank(billingFee.getTk2Value()) ? null : billingFee.getTk2Value());
							billingFee.setTk3Value(StringUtils.isBlank(billingFee.getTk3Value()) ? null : billingFee.getTk3Value());
							billingFee.setTk4Value(StringUtils.isBlank(billingFee.getTk4Value()) ? null : billingFee.getTk4Value());
							billingFee.setTk5Value(StringUtils.isBlank(billingFee.getTk5Value())? null : billingFee.getTk5Value());
							billingFee.setTk6Value(StringUtils.isBlank(billingFee.getTk6Value()) ? null : billingFee.getTk6Value());
							billingFee.setTk7Value(StringUtils.isBlank(billingFee.getTk7Value()) ? null : billingFee.getTk7Value());
							billingFee.setTk8Value(StringUtils.isBlank(billingFee.getTk8Value()) ? null : billingFee.getTk8Value());
							billingFee.setTk9Value(StringUtils.isBlank(billingFee.getTk9Value()) ? null : billingFee.getTk9Value());
							billingFee.setTk10Value(StringUtils.isBlank(billingFee.getTk10Value()) ? null : billingFee.getTk10Value());
							billingFee.setContractUnionScheduleOccupationId(previousContractUnionScheduleOccupationId);
							
							if (billingFee.getClientProductionJobNumberId() == null || billingFee.getClientProductionJobNumberId() == 0) {
								billingFee.setClientProductionJobNumberId(null);
							}
							if (billingFee.getContractUnionScheduleOccupationId() == null || billingFee.getContractUnionScheduleOccupationId() == 0) {
								billingFee.setContractUnionScheduleOccupationId(null);
							}
							if (billingFee.getFeeTypeId() == null || billingFee.getFeeTypeId() == 0) {
								billingFee.setFeeTypeId(null);
							}
							if (billingFee.getContractUnionScheduleOccupationId() == null || billingFee.getContractUnionScheduleOccupationId() == 0) {
								billingFee.setContractUnionScheduleOccupationId(null);
							}
							if (billingFee.getFringeLineId() == null || billingFee.getFringeLineId() == 0) {
								billingFee.setFringeLineId(null);
							}
							if (billingFee.getWcCodeId() == null || billingFee.getWcCodeId() == 0) {
								billingFee.setWcCodeId(null);
							}
							if (billingFee.getTimecardHeaderId() == null || billingFee.getTimecardHeaderId() == 0) {
								billingFee.setTimecardHeaderId(null);
							}
							if (billingFee.getWcStateId() == null || billingFee.getWcStateId() == 0) {
								billingFee.setWcStateId(null);
							}
							
							billingDao.saveOrUpdateBillingFee(billingFee);
							// UpdateYtdFees
							updateYTDFees(billingFeesYTDList, "US", previousWorkState, previousFeeTypeId, gtnTimecardBillingDto.getFeesable(), gtnTimecardBillingDto.getCalculatedOn());
						}
					}
				}
			}
		} catch (BeansException e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			return false;
		}
		logger.info("processFeeOnGross - Completed");
		return true;
	}
	
	private void adjustInvoiceTotalsWhenNecessary(GtnTimecardBillingDto gtnTimecardBillingDto) {
		logger.info("adjustInvoiceTotalsWhenNecessary - Started");
		Integer previousFeeTypeId = gtnTimecardBillingDto.getPreviousFeeTypeId() == null ? -1 : gtnTimecardBillingDto.getPreviousFeeTypeId();
		
		if (!gtnTimecardBillingDto.getIsBatchFee()) {
			adjustPersonTotalsWhenNecessary(gtnTimecardBillingDto);
		}
		if (gtnTimecardBillingDto.getIsFeeChange()) {
			if ((gtnTimecardBillingDto.getPreviousMinimumInvoiceAmount().compareTo(BigDecimal.ZERO) > 0) 
					&& (gtnTimecardBillingDto.getPreviousMinimumInvoiceAmount().compareTo(getFeeTypeInvoiceFee(previousFeeTypeId).add(gtnTimecardBillingDto.getFeesable())) > 0)
					&& (gtnTimecardBillingDto.getPreviousRate().compareTo(BigDecimal.ZERO) > 0)) {
				gtnTimecardBillingDto.setFeesable(gtnTimecardBillingDto.getFeesable().add(gtnTimecardBillingDto.getPreviousMinimumInvoiceAmount().subtract(getFeeTypeInvoiceFee(previousFeeTypeId).add(gtnTimecardBillingDto.getFeesable()))));
			}
		}
		
		if (gtnTimecardBillingDto.getPreviousCapTotalInvoiceAmount().compareTo(BigDecimal.ZERO) > 0) {
			if (gtnTimecardBillingDto.getPreviousCapTotalInvoiceAmount().compareTo(getFeeTypeInvoiceFee(previousFeeTypeId)) <= 0) {
				gtnTimecardBillingDto.setFeesable(BigDecimal.ZERO);
			} else if (gtnTimecardBillingDto.getPreviousCapTotalInvoiceAmount().compareTo(getFeeTypeInvoiceFee(previousFeeTypeId).add(gtnTimecardBillingDto.getFeesable())) < 0) {
				gtnTimecardBillingDto.setFeesable(gtnTimecardBillingDto.getPreviousCapTotalInvoiceAmount().subtract(getFeeTypeInvoiceFee(previousFeeTypeId)));
				incrementFeeTypeInvoiceFee(previousFeeTypeId, gtnTimecardBillingDto.getPreviousCapTotalInvoiceAmount());
			} else {
				incrementFeeTypeInvoiceFee(previousFeeTypeId, gtnTimecardBillingDto.getFeesable());
			}
		} else {
			incrementFeeTypeInvoiceFee(previousFeeTypeId, gtnTimecardBillingDto.getFeesable());
		}
		logger.info("adjustInvoiceTotalsWhenNecessary - Completed");
	}
	
	private void adjustPersonTotalsWhenNecessary(GtnTimecardBillingDto gtnTimecardBillingDto) {
		logger.info("adjustPersonTotalsWhenNecessary - Started");
		adjustPersonPeriodTotalsWhenNecessary(gtnTimecardBillingDto);
		
		if (gtnTimecardBillingDto.getIsPersonChange()) {
			if ((gtnTimecardBillingDto.getPreviousPersonMinimumInvoiceAmount().compareTo(BigDecimal.ZERO) > 0) &&
					(gtnTimecardBillingDto.getPreviousPersonMinimumInvoiceAmount().compareTo(gtnTimecardBillingDto.getFeeTypePersonFee().add(gtnTimecardBillingDto.getFeesable())) > 0) &&
					(gtnTimecardBillingDto.getPreviousRate().compareTo(BigDecimal.ZERO) > 0)
					) {
				gtnTimecardBillingDto.setFeesable(gtnTimecardBillingDto.getFeesable().add(gtnTimecardBillingDto.getPreviousPersonMinimumInvoiceAmount().subtract(gtnTimecardBillingDto.getFeeTypePersonFee().add(gtnTimecardBillingDto.getFeesable()))));
				
			}
		}
		if (gtnTimecardBillingDto.getPreviousCapPersonInvoiceAmount().compareTo(BigDecimal.ZERO) > 0) {
			if (gtnTimecardBillingDto.getPreviousCapPersonInvoiceAmount().compareTo(gtnTimecardBillingDto.getFeeTypePersonFee()) <= 0) {
				gtnTimecardBillingDto.setFeesable(BigDecimal.ZERO);
			} else if (gtnTimecardBillingDto.getPreviousCapPersonInvoiceAmount().compareTo(gtnTimecardBillingDto.getFeeTypePersonFee().add(gtnTimecardBillingDto.getFeesable())) < 0) {
				gtnTimecardBillingDto.setFeesable(gtnTimecardBillingDto.getPreviousCapPersonInvoiceAmount().subtract(gtnTimecardBillingDto.getFeeTypePersonFee()));
				gtnTimecardBillingDto.setFeeTypePersonFee(gtnTimecardBillingDto.getPreviousCapPersonInvoiceAmount());
				
			} else {
				gtnTimecardBillingDto.setFeeTypePersonFee(gtnTimecardBillingDto.getFeeTypePersonFee().add(gtnTimecardBillingDto.getFeesable()));
			}
		} else {
			gtnTimecardBillingDto.setFeeTypePersonFee(gtnTimecardBillingDto.getFeeTypePersonFee().add(gtnTimecardBillingDto.getFeesable()));
		}
		logger.info("adjustPersonTotalsWhenNecessary - Completed");
	}

	private void adjustPersonPeriodTotalsWhenNecessary(GtnTimecardBillingDto gtnTimecardBillingDto) {
		logger.info("adjustPersonPeriodTotalsWhenNecessary - Started");
		adjustPersonDayTotalsWhenNecessary(gtnTimecardBillingDto);
		
		if (gtnTimecardBillingDto.getIsPeriodChange()) {
			if (
					(gtnTimecardBillingDto.getPreviousMinimumPersonPeriodInvoiceAmount().compareTo(BigDecimal.ZERO) > 0) &&
					(gtnTimecardBillingDto.getPreviousMinimumPersonPeriodInvoiceAmount().compareTo(gtnTimecardBillingDto.getFeeTypePersonPeriodFee().add(gtnTimecardBillingDto.getFeesable())) > 0) &&
					(gtnTimecardBillingDto.getPreviousRate().compareTo(BigDecimal.ZERO) > 0)
					) {
				gtnTimecardBillingDto.setFeesable(gtnTimecardBillingDto.getFeesable().add(gtnTimecardBillingDto.getPreviousMinimumPersonPeriodInvoiceAmount().subtract(gtnTimecardBillingDto.getFeeTypePersonPeriodFee().add(gtnTimecardBillingDto.getFeesable()))));
			}
		}
		if (gtnTimecardBillingDto.getPreviousCapPersonPeriodInvoiceAmount().compareTo(BigDecimal.ZERO) > 0) {
			
			if (gtnTimecardBillingDto.getPreviousCapPersonPeriodInvoiceAmount().compareTo(gtnTimecardBillingDto.getFeeTypePersonFee()) <= 0) {
				gtnTimecardBillingDto.setFeesable(BigDecimal.ZERO);
			} else if (gtnTimecardBillingDto.getPreviousCapPersonPeriodInvoiceAmount().compareTo(gtnTimecardBillingDto.getFeeTypePersonFee().add(gtnTimecardBillingDto.getFeesable())) < 0) {
				gtnTimecardBillingDto.setFeesable(gtnTimecardBillingDto.getPreviousCapPersonPeriodInvoiceAmount().subtract(gtnTimecardBillingDto.getFeeTypePersonPeriodFee()));
				gtnTimecardBillingDto.setFeeTypePersonPeriodFee(gtnTimecardBillingDto.getPreviousCapPersonInvoiceAmount());
			} else {
				gtnTimecardBillingDto.setFeeTypePersonPeriodFee(gtnTimecardBillingDto.getFeeTypePersonPeriodFee().add(gtnTimecardBillingDto.getFeesable()));
			}
		} else {
			gtnTimecardBillingDto.setFeeTypePersonPeriodFee(gtnTimecardBillingDto.getFeeTypePersonPeriodFee().add(gtnTimecardBillingDto.getFeesable()));
		} 
		logger.info("adjustPersonPeriodTotalsWhenNecessary - Completed");
	}

	private void adjustPersonDayTotalsWhenNecessary(GtnTimecardBillingDto gtnTimecardBillingDto) {
		logger.info("adjustPersonDayTotalsWhenNecessary - Started");
		if (gtnTimecardBillingDto.getIsDayChange()) {
			if ( (gtnTimecardBillingDto.getPreviousMinimumPersonDayInvoiceAmount().compareTo(BigDecimal.ZERO) > 0) &&
					(gtnTimecardBillingDto.getPreviousMinimumPersonDayInvoiceAmount().compareTo(gtnTimecardBillingDto.getFeeTypePersonDayFee().add(gtnTimecardBillingDto.getFeeTypePersonDayFee())) > 0) &&
					(gtnTimecardBillingDto.getPreviousRate().compareTo(BigDecimal.ZERO) > 0)
					) {
				gtnTimecardBillingDto.setFeesable(gtnTimecardBillingDto.getFeesable().add(gtnTimecardBillingDto.getPreviousMinimumPersonDayInvoiceAmount().subtract(gtnTimecardBillingDto.getFeeTypePersonDayFee().add(gtnTimecardBillingDto.getFeeTypePersonDayFee()))));
			}
		}
		if (gtnTimecardBillingDto.getPreviousCapPersonDayInvoiceAmount().compareTo(BigDecimal.ZERO) > 0) {
			if (gtnTimecardBillingDto.getPreviousCapPersonDayInvoiceAmount().compareTo(gtnTimecardBillingDto.getFeeTypePersonDayFee()) <= 0) {
				gtnTimecardBillingDto.setFeesable(BigDecimal.ZERO);
			} else if (gtnTimecardBillingDto.getPreviousCapPersonDayInvoiceAmount().compareTo(gtnTimecardBillingDto.getFeeTypePersonDayFee().add(gtnTimecardBillingDto.getFeesable())) < 0) {
				
				gtnTimecardBillingDto.setFeesable(gtnTimecardBillingDto.getPreviousCapPersonDayInvoiceAmount().subtract(gtnTimecardBillingDto.getFeeTypePersonDayFee()));
				gtnTimecardBillingDto.setFeeTypePersonDayFee(gtnTimecardBillingDto.getPreviousCapPersonDayInvoiceAmount());
				
			} else {
				gtnTimecardBillingDto.setFeeTypePersonDayFee(gtnTimecardBillingDto.getFeeTypePersonDayFee().add(gtnTimecardBillingDto.getFeeTypePersonDayFee()));
			}
		} else {
			gtnTimecardBillingDto.setFeeTypePersonDayFee(gtnTimecardBillingDto.getFeeTypePersonDayFee().add(gtnTimecardBillingDto.getFeeTypePersonDayFee()));
		}
		logger.info("adjustPersonDayTotalsWhenNecessary - Completed");
	}

	//=========================================================================================
	private BigDecimal getYTDFeesCalculatedOn(String country, String state, Integer wcCodeId) {
		logger.info("getYTDFeesCalculatedOn - Started");
		BigDecimal amount = BigDecimal.ZERO;
		GtnTimecardBillingDto gtnTimecardBillingDto = new GtnTimecardBillingDto();

		for (int i = 0; i <= lastYTDFeesForEmployee; i++) {
			if ((gtnTimecardBillingDto.getCountryFee().equals(country)) && (gtnTimecardBillingDto.getStateFee().equals(state)) 
			  && (gtnTimecardBillingDto.getWcCodeId().equals(wcCodeId))
			  ) {
				return gtnTimecardBillingDto.getCalculatedOn();
			}
		}
		logger.info("getYTDFeesCalculatedOn - Completed");
		return amount;
	}
	//==========================================================================================

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW) 
	public boolean processFeeOnFringes(Long invoiceGroupId, Integer clientId, Integer eorId, String payDate, Integer updateUser) {
		logger.info("GtnBillingServiceImpl -> processFeeOnFringes");
		logger.info("======================================================");
		logger.info("GTN Fringes Billing Fees Started ");
		logger.info("======================================================");
		
		int clientPayrollWeeks = 0;
		Integer previousFeeTypeId = -1;
		//long previousTimecardHeaderId = -1;
		String previousWorkStartDate = EMPTY_STRING;
		String previousWorkState   = EMPTY_STRING;
		long previousEorEmployeeId = -1;
		BigDecimal clientTotalGross = BigDecimal.ZERO;
		List<GtnTimecardBillingDto> feesableFringeList = new ArrayList<GtnTimecardBillingDto>();
		BillingFee billingFee = new BillingFee();
		Integer previousContractUnionScheduleOccupationId = -1;
		long previousInvoiceSheetId = -1;
		int previousWorkPeriod = -1;
		Integer previousFringeRuleLineId = -1;
		//clientPayrollWeeks =  this.gtnBillingDao.getClientPayrollWeeks(clientId);
		
		feeTypeInvoiceFee = new HashMap<Integer, BigDecimal>();
		
		feesableFringeList = this.gtnBillingDao.getFeesableFringeList(invoiceGroupId);
		
		
		if (feesableFringeList != null && !feesableFringeList.isEmpty()) {
			
			GtnTimecardBillingDto gtnBillingFringeListDto = new GtnTimecardBillingDto();
			GtnTimecardBillingDto gtnBillingFringeDto = new GtnTimecardBillingDto();
			Iterator<GtnTimecardBillingDto> feesableFringeListIterator = feesableFringeList.listIterator();
			gtnBillingFringeListDto = feesableFringeListIterator.next();
			
			while (gtnBillingFringeListDto != null) {
				
				gtnBillingFringeDto = new GtnTimecardBillingDto();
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
					
					gtnBillingFringeDto.setFeesable(BigDecimal.ZERO);
					gtnBillingFringeDto.setCalculatedOn(BigDecimal.ZERO);
					
					//if the fee needs the total client gross, fetch it.
					if ((clientTotalGross.compareTo(BigDecimal.ZERO) == 0) && (gtnBillingFringeListDto.getNotBeforeClientTotalGross().compareTo(BigDecimal.ZERO) > 0)) {
						clientTotalGross = this.gtnBillingDao.getClientTotalGross(clientId);
					}
					if ((clientPayrollWeeks >= gtnBillingFringeListDto.getNotBeforeClientPayrollWeeks()) && (clientTotalGross.add(gtnBillingFringeListDto.getSumFeesableAmount()).compareTo(gtnBillingFringeListDto.getNotBeforeClientTotalGross()) >= 0)) {
						
						if (gtnBillingFringeListDto.getRateType().equalsIgnoreCase("PERCENT")) {
							gtnBillingFringeDto.setFeesable(gtnBillingFringeListDto.getSumFeesableAmount().multiply(gtnBillingFringeListDto.getFeeRate()).divide(new BigDecimal("100.00"), 2, RoundingMode.HALF_UP));
							gtnBillingFringeDto.setCalculatedOn(gtnBillingFringeListDto.getSumFeesableAmount());
						} else if (gtnBillingFringeListDto.getRateType().equalsIgnoreCase("FLAT AMOUNT")) {
							if (isFirstRowForEmployee || !previousFeeTypeId.equals(gtnBillingFringeListDto.getFeeTypeId())) {
								gtnBillingFringeDto.setFeesable(gtnBillingFringeListDto.getFeeRate().setScale(2, RoundingMode.HALF_UP));
								gtnBillingFringeDto.setCalculatedOn(BigDecimal.ZERO);
							}
						} else if (gtnBillingFringeListDto.getRateType().equalsIgnoreCase("PER PAID DAY")) {
							if (gtnBillingFringeListDto.getWorkStartDate() != previousWorkStartDate || !gtnBillingFringeListDto.getFeeTypeId().equals(previousFeeTypeId)) {
								gtnBillingFringeDto.setFeesable(gtnBillingFringeListDto.getFeeRate().setScale(2, RoundingMode.HALF_UP));
								gtnBillingFringeDto.setCalculatedOn(gtnBillingFringeListDto.getSumFeesableAmount());
							}
						} else if (gtnBillingFringeListDto.getRateType().equalsIgnoreCase("PER PAYCHECK")) {
							if ((gtnBillingFringeListDto.getInvoiceSheetId() != previousInvoiceSheetId) || !gtnBillingFringeListDto.getFeeTypeId().equals(previousFeeTypeId)) {
								gtnBillingFringeDto.setFeesable(gtnBillingFringeListDto.getFeeRate().setScale(2, RoundingMode.HALF_UP));
								gtnBillingFringeDto.setCalculatedOn(gtnBillingFringeListDto.getSumFeesableAmount());
							}
						} else {
							gtnBillingFringeDto.setFeesable(BigDecimal.ZERO);
							gtnBillingFringeDto.setCalculatedOn(BigDecimal.ZERO);
							invoiceMessage.setSeverity(ERROR);
							invoiceMessage.setMessageType("GTN-FEEFRG");
							invoiceMessage.setMessage("Employee - " + gtnBillingFringeListDto.getSsn() + " - " + gtnBillingFringeListDto.getLastName() + ", " + gtnBillingFringeListDto.getFirstName() + " - Fringe Fee - Unknown Fee Rate Type '" + gtnBillingFringeListDto.getRateType());
							invoiceMessage.setInvoiceGroupId(invoiceGroupId);
							
							if (invoiceMessage.getInvoiceGroupId() == null || invoiceMessage.getInvoiceGroupId() == 0) {
								invoiceMessage.setInvoiceGroupId(null);
							}
							if (invoiceMessage.getInvoiceSheetId() == null || invoiceMessage.getInvoiceSheetId() == 0) {
								invoiceMessage.setInvoiceSheetId(null);
							}
							this.invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
							logger.info(invoiceMessage.getMessage());
							return false;
						}
						
						if (clientTotalGross.compareTo(gtnBillingFringeListDto.getNotBeforeClientTotalGross()) < 0) {
							BigDecimal originalCalculatedOnAmount = gtnBillingFringeDto.getCalculatedOn();
							gtnBillingFringeDto.setCalculatedOn(gtnBillingFringeListDto.getNotBeforeClientTotalGross().subtract(clientTotalGross));
							gtnBillingFringeDto.setFeesable(gtnBillingFringeDto.getFeesable().multiply(gtnBillingFringeDto.getCalculatedOn()).divide(originalCalculatedOnAmount, 2, RoundingMode.HALF_UP));
						}
						if (gtnBillingFringeDto.getFeesable().compareTo(BigDecimal.ZERO) > 0) {
							
							//If Annual Limit specified, check YTD
							if (gtnBillingFringeListDto.getFeeLimit().compareTo(BigDecimal.ZERO) > 0) {
								//Cap if necessary
								BigDecimal ytdFeesCalculatedOn = this.getYTDFeesCalculatedOn("US", gtnBillingFringeListDto.getState(), gtnBillingFringeListDto.getFeeTypeId());
								
								if (ytdFeesCalculatedOn.compareTo(gtnBillingFringeListDto.getFeeLimit()) >= 0) {
									gtnBillingFringeDto.setFeesable(BigDecimal.ZERO);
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
					
					if (feesableFringeListIterator.hasNext()) {
						gtnBillingFringeListDto = feesableFringeListIterator.next();
						
						if (gtnBillingFringeListDto != null) {
							
							if (!gtnBillingFringeListDto.getFeeTypeId().equals(previousFeeTypeId)) {
								// Fee Changed
								if (gtnBillingFringeDto.getFeesable().compareTo(BigDecimal.ZERO) > 0) {
									
									gtnBillingFringeDto.setIsFeeChange(true);
									gtnBillingFringeDto.setIsPersonChange(true);
									gtnBillingFringeDto.setIsPeriodChange(true);
									gtnBillingFringeDto.setIsDayChange(true);
									gtnBillingFringeDto.setIsBatchFee(false);
									gtnBillingFringeDto.setPreviousFeeTypeId(previousFeeTypeId);
									adjustInvoiceTotalsWhenNecessary(gtnBillingFringeDto);
								}
								gtnBillingFringeDto.setFeeTypePersonFee(BigDecimal.ZERO);
								gtnBillingFringeDto.setFeeTypePersonPeriodFee(BigDecimal.ZERO);
								gtnBillingFringeDto.setFeeTypePersonDayFee(BigDecimal.ZERO);
							} else if (gtnBillingFringeListDto.getEorEmployeeId() != previousEorEmployeeId) {
								// Employee Changed
								if (gtnBillingFringeDto.getFeesable().compareTo(BigDecimal.ZERO) > 0) {
									
									gtnBillingFringeDto.setIsFeeChange(false);
									gtnBillingFringeDto.setIsPersonChange(true);
									gtnBillingFringeDto.setIsPeriodChange(true);
									gtnBillingFringeDto.setIsDayChange(true);
									gtnBillingFringeDto.setIsBatchFee(false);
									gtnBillingFringeDto.setPreviousFeeTypeId(previousFeeTypeId);
									adjustInvoiceTotalsWhenNecessary(gtnBillingFringeDto);
								}
								gtnBillingFringeDto.setFeeTypePersonFee(BigDecimal.ZERO);
								gtnBillingFringeDto.setFeeTypePersonPeriodFee(BigDecimal.ZERO);
								gtnBillingFringeDto.setFeeTypePersonDayFee(BigDecimal.ZERO);
								
							} else if (gtnBillingFringeListDto.getWorkPeriod() != previousWorkPeriod) {
								
								//Period Changed
								if (gtnBillingFringeDto.getFeesable().compareTo(BigDecimal.ZERO) > 0) {
									
									gtnBillingFringeDto.setIsFeeChange(false);
									gtnBillingFringeDto.setIsPersonChange(false);
									gtnBillingFringeDto.setIsPeriodChange(true);
									gtnBillingFringeDto.setIsDayChange(true);
									gtnBillingFringeDto.setIsBatchFee(false);
									adjustInvoiceTotalsWhenNecessary(gtnBillingFringeDto);
								}
								gtnBillingFringeDto.setFeeTypePersonPeriodFee(BigDecimal.ZERO);
								gtnBillingFringeDto.setFeeTypePersonDayFee(BigDecimal.ZERO);
								
							} else if (!gtnBillingFringeListDto.getWorkStartDate().equals(previousWorkStartDate)) {
								
								//Day Changed
								if (gtnBillingFringeDto.getFeesable().compareTo(BigDecimal.ZERO) > 0) {
									
									gtnBillingFringeDto.setIsFeeChange(false);
									gtnBillingFringeDto.setIsPersonChange(false);
									gtnBillingFringeDto.setIsPeriodChange(false);
									gtnBillingFringeDto.setIsDayChange(true);
									gtnBillingFringeDto.setIsBatchFee(false);
									adjustInvoiceTotalsWhenNecessary(gtnBillingFringeDto);
								}
								gtnBillingFringeDto.setFeeTypePersonDayFee(BigDecimal.ZERO);
								
							} else if (gtnBillingFringeDto.getFeesable().compareTo(BigDecimal.ZERO) > 0) {
								
								gtnBillingFringeDto.setIsFeeChange(false);
								gtnBillingFringeDto.setIsPersonChange(false);
								gtnBillingFringeDto.setIsPeriodChange(false);
								gtnBillingFringeDto.setIsDayChange(false);
								gtnBillingFringeDto.setIsBatchFee(false);
								adjustInvoiceTotalsWhenNecessary(gtnBillingFringeDto);
							}
							gtnBillingFringeDto.setFeeTypePersonDayFee(BigDecimal.ZERO);
						}
					} else {
						gtnBillingFringeListDto = null;
						if (gtnBillingFringeDto.getFeesable().compareTo(BigDecimal.ZERO) > 0) {
							
							gtnBillingFringeDto.setIsFeeChange(true);
							gtnBillingFringeDto.setIsPersonChange(true);
							gtnBillingFringeDto.setIsPeriodChange(true);
							gtnBillingFringeDto.setIsDayChange(true);
							gtnBillingFringeDto.setIsBatchFee(false);
							adjustInvoiceTotalsWhenNecessary(gtnBillingFringeDto);
						}
 					}
					
					if (gtnBillingFringeDto.getFeesable().compareTo(BigDecimal.ZERO) > 0 || gtnBillingFringeDto.getCalculatedOn().compareTo(BigDecimal.ZERO) > 0)  {
						// insert Fees On Fringes
						
						gtnBillingFringeDto.setFeeTypeId(previousFeeTypeId);
						BeanUtils.copyProperties(gtnBillingFringeDto, billingFee);
						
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
						if (gtnBillingFringeDto != null && gtnBillingFringeDto.getPreviousDescription() != null) {
							if (gtnBillingFringeDto.getPreviousDescription().length() > 50) {
								// To avoid Data truncation - change 
								billingFee.setDescription(gtnBillingFringeDto.getPreviousDescription().substring(0, 49));
							} else {
								billingFee.setDescription(gtnBillingFringeDto.getPreviousDescription());
							}
						}
						
						billingFee.setAmountBilledOn(gtnBillingFringeDto.getCalculatedOn());
						billingFee.setAmount(gtnBillingFringeDto.getFeesable());
						billingFee.setCalculateBy(rateType);
						billingFee.setUpdateDatetime(new Date());
						billingFee.setUpdateUser(updateUser);
						billingFee.setDeleted(0);
						billingFee.setCreateDatetime(new Date());
						billingFee.setUpdateCount(0);
						billingFee.setIsFlat(0);
						billingFee.setCountry("US");
						billingFee.setWorkDate(gtnBillingFringeDto.getWorkStartDate());
						billingFee.setTaxableAmount(BigDecimal.ZERO);
						billingFee.setTaxRate(BigDecimal.ZERO);
						billingFee.setLineType("R");
						
						billingFee.setTk1Value(StringUtils.isBlank(billingFee.getTk1Value()) ? null : billingFee.getTk1Value());
						billingFee.setTk2Value(StringUtils.isBlank(billingFee.getTk2Value()) ? null : billingFee.getTk2Value());
						billingFee.setTk3Value(StringUtils.isBlank(billingFee.getTk3Value()) ? null : billingFee.getTk3Value());
						billingFee.setTk4Value(StringUtils.isBlank(billingFee.getTk4Value()) ? null : billingFee.getTk4Value());
						billingFee.setTk5Value(StringUtils.isBlank(billingFee.getTk5Value())? null : billingFee.getTk5Value());
						billingFee.setTk6Value(StringUtils.isBlank(billingFee.getTk6Value()) ? null : billingFee.getTk6Value());
						billingFee.setTk7Value(StringUtils.isBlank(billingFee.getTk7Value()) ? null : billingFee.getTk7Value());
						billingFee.setTk8Value(StringUtils.isBlank(billingFee.getTk8Value()) ? null : billingFee.getTk8Value());
						billingFee.setTk9Value(StringUtils.isBlank(billingFee.getTk9Value()) ? null : billingFee.getTk9Value());
						billingFee.setTk10Value(StringUtils.isBlank(billingFee.getTk10Value()) ? null : billingFee.getTk10Value());
						billingFee.setContractUnionScheduleOccupationId(previousContractUnionScheduleOccupationId);
						billingFee.setFringeLineId(previousFringeRuleLineId);
						
						if (billingFee.getClientProductionJobNumberId() == null || billingFee.getClientProductionJobNumberId() == 0) {
							billingFee.setClientProductionJobNumberId(null);
						}
						if (billingFee.getContractUnionScheduleOccupationId() == null || billingFee.getContractUnionScheduleOccupationId() == 0) {
							billingFee.setContractUnionScheduleOccupationId(null);
						}
						if (billingFee.getFeeTypeId() == null || billingFee.getFeeTypeId() == 0) {
							billingFee.setFeeTypeId(null);
						}
						if (billingFee.getFringeLineId() == null || billingFee.getFringeLineId() == 0) {
							billingFee.setFringeLineId(null);
						}
						if (billingFee.getWcCodeId() == null || billingFee.getWcCodeId() == 0) {
							billingFee.setWcCodeId(null);
						}
						if (billingFee.getTimecardHeaderId() == null || billingFee.getTimecardHeaderId() == 0) {
							billingFee.setTimecardHeaderId(null);
						}
						if (billingFee.getWcStateId() == null || billingFee.getWcStateId() == 0) {
							billingFee.setWcStateId(null);
						}
						
						billingDao.saveOrUpdateBillingFee(billingFee);
						
						updateYTDFees(billingFeesYTDList, "US", previousWorkState, previousFeeTypeId, gtnBillingFringeDto.getFeesable(), gtnBillingFringeDto.getCalculatedOn());
					}
				}
			}
		}
		logger.info("======================================================");
		logger.info("GTN Fringes Billing Fees End ");
		logger.info("======================================================");
		return true;
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW) 
	public boolean processFeeOnTaxes(Long invoiceGroupId, Integer clientId, Integer eorId, String payDate, Integer updateUser) {
		logger.info("processFeeOnTaxes - Started");
		int clientPayrollWeeks = 0;
		Integer previousFeeTypeId = -1;
		String previousWorkStartDate = EMPTY_STRING;
		String previousWorkState   = EMPTY_STRING;
		long previousEorEmployeeId = -1;
		BigDecimal clientTotalGross = BigDecimal.ZERO;
		List<GtnTimecardBillingDto> feesableTaxList = new ArrayList<GtnTimecardBillingDto>();
		BillingFee billingFee = new BillingFee();
		Integer previousContractUnionScheduleOccupationId = -1;
		long previousInvoiceSheetId = -1;
		int previousWorkPeriod = -1;
		
		feeTypeInvoiceFee = new HashMap<Integer, BigDecimal>();
		//Load Client Payroll Weeks
		clientPayrollWeeks =  this.gtnBillingDao.getClientPayrollWeeks(clientId); 
		
		feesableTaxList = this.gtnBillingDao.getFeesableTaxList(invoiceGroupId);
		
		if (feesableTaxList != null && !feesableTaxList.isEmpty()) {
			
			GtnTimecardBillingDto taxBillingDto = new GtnTimecardBillingDto();
			GtnTimecardBillingDto taxBillingListDto = new GtnTimecardBillingDto();
			
			taxBillingDto.setFeeTypePersonFee(BigDecimal.ZERO);
			taxBillingDto.setFeeTypePersonDayFee(BigDecimal.ZERO);
			
			Iterator<GtnTimecardBillingDto> feesableTaxListIterator = feesableTaxList.iterator();	
			taxBillingListDto = feesableTaxListIterator.next();
			
			while (taxBillingListDto != null) {
				
				logger.info("===================================================");
				//logger.info("Tax Fees - Fee Type ID: " + taxBillingListDto.getFeeTypeId() + " Employee #: " + taxBillingListDto.getSsn());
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
					taxBillingDto.setFeesable(BigDecimal.ZERO);
					taxBillingDto.setCalculatedOn(BigDecimal.ZERO);
					
					//if the fee needs the total client gross, fetch it.
					if (clientTotalGross.compareTo(BigDecimal.ZERO) == 0 && taxBillingListDto.getNotBeforeClientTotalGross().compareTo(BigDecimal.ZERO) > 0) {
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
								taxBillingDto.setCalculatedOn(BigDecimal.ZERO);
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
							taxBillingDto.setFeesable(BigDecimal.ZERO);
							taxBillingDto.setCalculatedOn(BigDecimal.ZERO);
							invoiceMessage.setSeverity(ERROR);
							invoiceMessage.setMessageType("GTN-FEETAX");
							invoiceMessage.setDeleted(0);
							invoiceMessage.setMessage("Employee - " + taxBillingListDto.getSsn() + " - " + taxBillingListDto.getLastName() + ", " + taxBillingListDto.getFirstName() + " - Tax Fee - Unknown Fee Rate Type '" + taxBillingListDto.getRateType());
							invoiceMessage.setInvoiceGroupId(invoiceGroupId);
							if (invoiceMessage.getInvoiceGroupId() == null || invoiceMessage.getInvoiceGroupId() == 0) {
								invoiceMessage.setInvoiceGroupId(null);
							}
							if (invoiceMessage.getInvoiceSheetId() == null || invoiceMessage.getInvoiceSheetId() == 0) {
								invoiceMessage.setInvoiceSheetId(null);
							}
							this.invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
							logger.info(invoiceMessage.getMessage());
							return false;
						}
						
						if (clientTotalGross.compareTo(taxBillingListDto.getNotBeforeClientTotalGross()) < 0) {
							BigDecimal originalCalculatedOn = taxBillingDto.getCalculatedOn();
							taxBillingDto.setCalculatedOn(taxBillingListDto.getNotBeforeClientTotalGross().subtract(clientTotalGross));
							taxBillingDto.setFeesable(taxBillingDto.getFeesable().multiply(taxBillingDto.getCalculatedOn()).divide(originalCalculatedOn, 2, RoundingMode.HALF_UP)); //Prorate Fee amount
						}
						
						if (taxBillingDto.getFeesable().compareTo(BigDecimal.ZERO) > 0) {
							//If Annual Limit specified, check YTD
							if (taxBillingListDto.getFeeLimit().compareTo(BigDecimal.ZERO) > 0) {
								//Cap if necessary
								BigDecimal ytdFeesCalculatedOn = this.getYTDFeesCalculatedOn("US", taxBillingListDto.getState(), taxBillingListDto.getFeeTypeId());
								if (ytdFeesCalculatedOn.compareTo(taxBillingListDto.getFeeLimit()) >= 0) {
									taxBillingDto.setFeesable(BigDecimal.ZERO);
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
					
					if (feesableTaxListIterator.hasNext()) {
						taxBillingListDto = feesableTaxListIterator.next();
						if (taxBillingListDto != null) {
							if (!taxBillingListDto.getFeeTypeId().equals(previousFeeTypeId)) {
								// Fee Changed
								if (taxBillingDto.getFeesable().compareTo(BigDecimal.ZERO) > 0) {
									
									taxBillingDto.setIsFeeChange(true);
									taxBillingDto.setIsPersonChange(true);
									taxBillingDto.setIsPeriodChange(true);
									taxBillingDto.setIsDayChange(true);
									taxBillingDto.setIsBatchFee(false);
									taxBillingDto.setPreviousFeeTypeId(previousFeeTypeId);
									adjustInvoiceTotalsWhenNecessary(taxBillingDto);
								}
								taxBillingDto.setFeeTypePersonFee(BigDecimal.ZERO);
								taxBillingDto.setFeeTypePersonPeriodFee(BigDecimal.ZERO);
								taxBillingDto.setFeeTypePersonDayFee(BigDecimal.ZERO);
							} else if (taxBillingListDto.getEorEmployeeId() != previousEorEmployeeId) {
								// Employee Changed
								if (taxBillingDto.getFeesable().compareTo(BigDecimal.ZERO) > 0) {
									
									taxBillingDto.setIsFeeChange(false);
									taxBillingDto.setIsPersonChange(true);
									taxBillingDto.setIsPeriodChange(true);
									taxBillingDto.setIsDayChange(true);
									taxBillingDto.setIsBatchFee(false);
									taxBillingDto.setPreviousFeeTypeId(previousFeeTypeId);
									adjustInvoiceTotalsWhenNecessary(taxBillingDto);
								}
								taxBillingDto.setFeeTypePersonFee(BigDecimal.ZERO);
								taxBillingDto.setFeeTypePersonPeriodFee(BigDecimal.ZERO);
								taxBillingDto.setFeeTypePersonDayFee(BigDecimal.ZERO);
								
							} else if (taxBillingListDto.getWorkPeriod() != previousWorkPeriod) {
								
								//Period Changed
								if (taxBillingDto.getFeesable().compareTo(BigDecimal.ZERO) > 0) {
									
									taxBillingDto.setIsFeeChange(false);
									taxBillingDto.setIsPersonChange(false);
									taxBillingDto.setIsPeriodChange(true);
									taxBillingDto.setIsDayChange(true);
									taxBillingDto.setIsBatchFee(false);
									adjustInvoiceTotalsWhenNecessary(taxBillingDto);
								}
								taxBillingDto.setFeeTypePersonPeriodFee(BigDecimal.ZERO);
								taxBillingDto.setFeeTypePersonDayFee(BigDecimal.ZERO);
								
							} else if (!taxBillingListDto.getWorkStartDate().equals(previousWorkStartDate)) {
								
								//Day Changed
								if (taxBillingDto.getFeesable().compareTo(BigDecimal.ZERO) > 0) {
									
									taxBillingDto.setIsFeeChange(false);
									taxBillingDto.setIsPersonChange(false);
									taxBillingDto.setIsPeriodChange(false);
									taxBillingDto.setIsDayChange(true);
									taxBillingDto.setIsBatchFee(false);
									adjustInvoiceTotalsWhenNecessary(taxBillingDto);
								}
								taxBillingDto.setFeeTypePersonDayFee(BigDecimal.ZERO);
								
							} else if (taxBillingDto.getFeesable().compareTo(BigDecimal.ZERO) > 0) {
								
								taxBillingDto.setIsFeeChange(false);
								taxBillingDto.setIsPersonChange(false);
								taxBillingDto.setIsPeriodChange(false);
								taxBillingDto.setIsDayChange(false);
								taxBillingDto.setIsBatchFee(false);
								adjustInvoiceTotalsWhenNecessary(taxBillingDto);
							}
							taxBillingDto.setFeeTypePersonDayFee(BigDecimal.ZERO);
						}
					} else {
						taxBillingListDto = null;
						if (taxBillingDto.getFeesable().compareTo(BigDecimal.ZERO) > 0) {
							
							taxBillingDto.setIsFeeChange(true);
							taxBillingDto.setIsPersonChange(true);
							taxBillingDto.setIsPeriodChange(true);
							taxBillingDto.setIsDayChange(true);
							taxBillingDto.setIsBatchFee(false);
							adjustInvoiceTotalsWhenNecessary(taxBillingDto);
						}
 					}
					
					if (taxBillingDto.getFeesable().compareTo(BigDecimal.ZERO) > 0 || taxBillingDto.getCalculatedOn().compareTo(BigDecimal.ZERO) > 0)  {
						
						
						taxBillingDto.setFeeTypeId(previousFeeTypeId);
						BeanUtils.copyProperties(taxBillingDto, billingFee);
						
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
						
						if (taxBillingDto != null && taxBillingDto.getPreviousDescription() != null) {
							if (taxBillingDto.getPreviousDescription().length() > 50) {
								// To avoid Data truncation  
								billingFee.setDescription(taxBillingDto.getPreviousDescription().substring(0, 49));
							} else {
								billingFee.setDescription(taxBillingDto.getPreviousDescription());
							}
						}
						
						billingFee.setAmountBilledOn(taxBillingDto.getCalculatedOn());
						billingFee.setAmount(taxBillingDto.getFeesable());
						billingFee.setCalculateBy(rateType);
						billingFee.setUpdateDatetime(new Date());
						billingFee.setUpdateUser(updateUser);
						billingFee.setDeleted(0);
						billingFee.setCreateDatetime(new Date());
						billingFee.setUpdateCount(0);
						billingFee.setIsFlat(0);
						billingFee.setCountry("US");
						billingFee.setWorkDate(taxBillingDto.getWorkStartDate());
						billingFee.setLineType("R");
						
						billingFee.setTk1Value(StringUtils.isBlank(billingFee.getTk1Value()) ? null : billingFee.getTk1Value());
						billingFee.setTk2Value(StringUtils.isBlank(billingFee.getTk2Value()) ? null : billingFee.getTk2Value());
						billingFee.setTk3Value(StringUtils.isBlank(billingFee.getTk3Value()) ? null : billingFee.getTk3Value());
						billingFee.setTk4Value(StringUtils.isBlank(billingFee.getTk4Value()) ? null : billingFee.getTk4Value());
						billingFee.setTk5Value(StringUtils.isBlank(billingFee.getTk5Value())? null : billingFee.getTk5Value());
						billingFee.setTk6Value(StringUtils.isBlank(billingFee.getTk6Value()) ? null : billingFee.getTk6Value());
						billingFee.setTk7Value(StringUtils.isBlank(billingFee.getTk7Value()) ? null : billingFee.getTk7Value());
						billingFee.setTk8Value(StringUtils.isBlank(billingFee.getTk8Value()) ? null : billingFee.getTk8Value());
						billingFee.setTk9Value(StringUtils.isBlank(billingFee.getTk9Value()) ? null : billingFee.getTk9Value());
						billingFee.setTk10Value(StringUtils.isBlank(billingFee.getTk10Value()) ? null : billingFee.getTk10Value());
						billingFee.setContractUnionScheduleOccupationId(previousContractUnionScheduleOccupationId);
						
						if (billingFee.getClientProductionJobNumberId() == null || billingFee.getClientProductionJobNumberId() == 0) {
							billingFee.setClientProductionJobNumberId(null);
						}
						if (billingFee.getFeeTypeId() == null || billingFee.getFeeTypeId() == 0) {
							billingFee.setFeeTypeId(null);
						}
						if (billingFee.getFringeLineId() == null || billingFee.getFringeLineId() == 0) {
							billingFee.setFringeLineId(null);
						}
						if (billingFee.getContractUnionScheduleOccupationId() == null || billingFee.getContractUnionScheduleOccupationId() == 0) {
							billingFee.setContractUnionScheduleOccupationId(null);
						}
						if (billingFee.getWcCodeId() == null || billingFee.getWcCodeId() == 0) {
							billingFee.setWcCodeId(null);
						}
						if (billingFee.getTimecardHeaderId() == null || billingFee.getTimecardHeaderId() == 0) {
							billingFee.setTimecardHeaderId(null);
						}
						if (billingFee.getWcStateId() == null || billingFee.getWcStateId() == 0) {
							billingFee.setWcStateId(null);
						}
						
						billingDao.saveOrUpdateBillingFee(billingFee);
						
						updateYTDFees(billingFeesYTDList, "US", previousWorkState, previousFeeTypeId, taxBillingDto.getFeesable(), taxBillingDto.getCalculatedOn());
					}
				}
			}
		}
		logger.info("processFeeOnTaxes Completed"); 
		
		return true;
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW) 
	public boolean processBatchLevelFee(Long invoiceGroupId, Integer clientId, Integer eorId, String payDate, Integer updateUser) {
		logger.info("processBatchLevelFee started"); 
		
		Integer clientPayrollWeeks = 0;
		Integer previousFeeTypeId = -1;
		BigDecimal clientTotalGross = BigDecimal.ZERO;
		List<GtnTimecardBillingDto> batchLevelFeeList = new ArrayList<GtnTimecardBillingDto>();
		BatchBillingFee batchBillingFee = new BatchBillingFee();
		feeTypeInvoiceFee = new HashMap<Integer, BigDecimal>();
		//Load Client Payroll Weeks
		clientPayrollWeeks =  this.gtnBillingDao.getClientPayrollWeeks(clientId); // all the time it is coming 0 in Existing
		batchLevelFeeList = this.gtnBillingDao.getBatchLevelFeeList(invoiceGroupId);
		Long previousBatchId = -1L;
		//Integer previousContractUnionScheduleOccupationId = -1;
		
		
		if (batchLevelFeeList != null && !batchLevelFeeList.isEmpty()) {
			
			GtnTimecardBillingDto batchLevelFeeListDto = new GtnTimecardBillingDto();
			GtnTimecardBillingDto batchLevelFeeDto = new GtnTimecardBillingDto();
			
			Iterator<GtnTimecardBillingDto> batchLevelFeeListIterator = batchLevelFeeList.iterator();
			batchLevelFeeListDto = batchLevelFeeListIterator.next();
			
			while (batchLevelFeeListDto != null) {
				
				batchLevelFeeDto = new GtnTimecardBillingDto();
				previousBatchId = batchLevelFeeListDto.getBatchId();
				BeanUtils.copyProperties(batchLevelFeeListDto, batchLevelFeeDto);
				
				while (batchLevelFeeListDto != null && batchLevelFeeListDto.getBatchId() == previousBatchId) {
					
					batchLevelFeeDto.setFeesable(BigDecimal.ZERO);
					batchLevelFeeDto.setCalculatedOn(BigDecimal.ZERO);
					
					if (clientTotalGross.compareTo(BigDecimal.ZERO) == 0 && batchLevelFeeListDto.getNotBeforeClientTotalGross().compareTo(BigDecimal.ZERO) > 0) {
						clientTotalGross = this.gtnBillingDao.getClientTotalGross(clientId);
					}
					
					if (clientPayrollWeeks >= batchLevelFeeListDto.getNotBeforeClientPayrollWeeks() && clientTotalGross.compareTo(batchLevelFeeListDto.getNotBeforeClientTotalGross()) >= 0) {

						if (batchLevelFeeListDto.getRateType().equalsIgnoreCase("FLAT AMOUNT")) {
							batchLevelFeeDto.setFeesable(batchLevelFeeListDto.getFeeRate().setScale(2, RoundingMode.HALF_UP));
							batchLevelFeeDto.setCalculatedOn(BigDecimal.ZERO);
						} else {
							batchLevelFeeDto.setFeesable(BigDecimal.ZERO);
							batchLevelFeeDto.setCalculatedOn(BigDecimal.ZERO);
							invoiceMessage.setSeverity(ERROR);
							invoiceMessage.setMessageType("GTN-FEEBAT");
							invoiceMessage.setDeleted(0);
							invoiceMessage.setMessage("Batch Fee - Unknown Fee Rate Type '" + batchLevelFeeListDto.getRateType() + "'");
							invoiceMessage.setInvoiceGroupId(invoiceGroupId);
							if (invoiceMessage.getInvoiceGroupId() == null || invoiceMessage.getInvoiceGroupId() == 0) {
								invoiceMessage.setInvoiceGroupId(null);
							}
							if (invoiceMessage.getInvoiceSheetId() == null || invoiceMessage.getInvoiceSheetId() == 0) {
								invoiceMessage.setInvoiceSheetId(null);
							}
							this.invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
							logger.info(invoiceMessage.getMessage());
							return false;
						}
					}
					previousFeeTypeId = batchLevelFeeListDto.getFeeTypeId();
					previousBatchId = batchLevelFeeListDto.getBatchId();
					previousRateType = batchLevelFeeListDto.getRateType();
					
					batchLevelFeeDto.setPreviousRate(batchLevelFeeListDto.getFeeRate());
					batchLevelFeeDto.setPreviousDescription(batchLevelFeeListDto.getDescription());
					batchLevelFeeDto.setPreviousCapTotalInvoiceAmount(batchLevelFeeListDto.getCapTotalInvoiceAmount());
					batchLevelFeeDto.setPreviousMinimumInvoiceAmount(batchLevelFeeListDto.getMinimumInvoiceAmount());
					
			
					if (batchLevelFeeListIterator.hasNext()) {
						batchLevelFeeListDto = batchLevelFeeListIterator.next();
						
						
						if (batchLevelFeeListDto != null) {
							if (!batchLevelFeeListDto.getFeeTypeId().equals(previousFeeTypeId)) {
								batchLevelFeeDto.setIsFeeChange(true);
								batchLevelFeeDto.setIsPersonChange(true);
								batchLevelFeeDto.setIsPeriodChange(true);
								batchLevelFeeDto.setIsDayChange(true);
								batchLevelFeeDto.setIsBatchFee(true);
								batchLevelFeeDto.setPreviousFeeTypeId(previousFeeTypeId);
								adjustInvoiceTotalsWhenNecessary(batchLevelFeeDto);
							}
						}
					} else {
						
						batchLevelFeeDto.setIsFeeChange(true);
						batchLevelFeeDto.setIsPersonChange(true);
						batchLevelFeeDto.setIsPeriodChange(true);
						batchLevelFeeDto.setIsDayChange(true);
						batchLevelFeeDto.setIsBatchFee(true);
						batchLevelFeeDto.setPreviousFeeTypeId(previousFeeTypeId);
						adjustInvoiceTotalsWhenNecessary(batchLevelFeeDto);
						batchLevelFeeListDto = null;
					}
					if (batchLevelFeeDto.getFeesable().compareTo(BigDecimal.ZERO) != 0)  {
						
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
						
						if (batchLevelFeeDto != null && batchLevelFeeDto.getPreviousDescription() != null) {
							if (batchLevelFeeDto.getPreviousDescription().length() > 50) {
								// To avoid Data truncation  
								batchBillingFee.setDescription(batchLevelFeeDto.getPreviousDescription().substring(0, 49));
							} else {
								batchBillingFee.setDescription(batchLevelFeeDto.getPreviousDescription());
							}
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
						
						batchBillingFee.setTk1Value(StringUtils.isBlank(batchBillingFee.getTk1Value()) ? null : batchBillingFee.getTk1Value());
						batchBillingFee.setTk2Value(StringUtils.isBlank(batchBillingFee.getTk2Value()) ? null : batchBillingFee.getTk2Value());
						batchBillingFee.setTk3Value(StringUtils.isBlank(batchBillingFee.getTk3Value()) ? null : batchBillingFee.getTk3Value());
						batchBillingFee.setTk4Value(StringUtils.isBlank(batchBillingFee.getTk4Value()) ? null : batchBillingFee.getTk4Value());
						batchBillingFee.setTk5Value(StringUtils.isBlank(batchBillingFee.getTk5Value()) ? null : batchBillingFee.getTk5Value());
						batchBillingFee.setTk6Value(StringUtils.isBlank(batchBillingFee.getTk6Value()) ? null : batchBillingFee.getTk6Value());
						batchBillingFee.setTk7Value(StringUtils.isBlank(batchBillingFee.getTk7Value()) ? null : batchBillingFee.getTk7Value());
						batchBillingFee.setTk8Value(StringUtils.isBlank(batchBillingFee.getTk8Value()) ? null : batchBillingFee.getTk8Value());
						batchBillingFee.setTk9Value(StringUtils.isBlank(batchBillingFee.getTk9Value()) ? null : batchBillingFee.getTk9Value());
						batchBillingFee.setTk10Value(StringUtils.isBlank(batchBillingFee.getTk10Value()) ? null : batchBillingFee.getTk10Value());
						
						gtnBillingDao.saveOrUpdateBatchLevelBillingFee(batchBillingFee);
					}
				}
			}
		}
		logger.info("processBatchLevelFee Completed"); 
		return true;
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW) 
	public boolean processFeesOnWComp(Long invoiceGroupId, Integer clientId, Integer eorId, String payDate, Integer updateUser) {
		logger.info("processFeesOnWComp Started"); 
		
		Integer clientPayrollWeeks = 0;
		Integer previousFeeTypeId = -1;
		String previousWorkStartDate = EMPTY_STRING;
		String previousWorkState   = EMPTY_STRING;
		long previousEorEmployeeId = -1;
		BigDecimal clientTotalGross = BigDecimal.ZERO;
		List<GtnTimecardBillingDto> wCompFeeList = new ArrayList<GtnTimecardBillingDto>();
		BillingFee billingFee = new BillingFee();
		
		feeTypeInvoiceFee = new HashMap<Integer, BigDecimal>();
		Integer previousContractUnionScheduleOccupationId = -1;
		long previousInvoiceSheetId = -1;
		int previousWorkPeriod = -1;
		
		//Load Client Payroll Weeks
		clientPayrollWeeks =  this.gtnBillingDao.getClientPayrollWeeks(clientId); // all the time it is coming 0 in Existing
		wCompFeeList = this.gtnBillingDao.getFeesableWCompList(invoiceGroupId);
		
		if (wCompFeeList != null && !wCompFeeList.isEmpty()) {
			
			GtnTimecardBillingDto wCompDto = new GtnTimecardBillingDto();
			GtnTimecardBillingDto wCompListDto = new GtnTimecardBillingDto();
			
			Iterator<GtnTimecardBillingDto> feesableWCompListIterator = wCompFeeList.iterator();
			wCompListDto = feesableWCompListIterator.next();
			
			while (wCompListDto != null) {
				
				wCompDto = new GtnTimecardBillingDto();
				
				
				BeanUtils.copyProperties(wCompListDto, wCompDto);
				
//				loadYTDsForFees
				List<GtnBillingFeeDto> billingFeesYTDList = this.gtnBillingDao.getBillingFeesYTDList(eorId, invoiceGroupId, wCompListDto.getEorEmployeeId(), payDate);
				
				boolean isFirstRowForEmployee = true;
				wCompDto.setLastYtdFeeForEmployee(-1);
				previousEorEmployeeId  = wCompDto.getEorEmployeeId();
				
				if (billingFeesYTDList != null && !billingFeesYTDList.isEmpty()) {
					
					for (GtnBillingFeeDto gtnBillingFeeDto : billingFeesYTDList) {
						
						wCompDto.setLastYtdFeeForEmployee(wCompDto.getLastYtdFeeForEmployee() + 1);
						wCompDto.setCountryFee(gtnBillingFeeDto.getCountry());
						wCompDto.setStateFee(gtnBillingFeeDto.getState());
						wCompDto.setFeeTypeId(gtnBillingFeeDto.getFeeTypeId());
						wCompDto.setAmountFee(gtnBillingFeeDto.getAmount());
						wCompDto.setAmountBilledOnFees(gtnBillingFeeDto.getAmountBilledOn()); // setCalculatedOnFees
					}
				}
				
				while (wCompListDto != null && previousEorEmployeeId == wCompListDto.getEorEmployeeId()) {
					wCompDto.setFeesable(BigDecimal.ZERO);
					wCompDto.setCalculatedOn(BigDecimal.ZERO);
					
					//if the fee needs the total client gross, fetch it.
					if (clientTotalGross.compareTo(BigDecimal.ZERO) == 0 && wCompListDto.getNotBeforeClientTotalGross().compareTo(BigDecimal.ZERO) > 0) {
						clientTotalGross = this.gtnBillingDao.getClientTotalGross(clientId);
					}
					
					if ((clientPayrollWeeks >= wCompListDto.getNotBeforeClientPayrollWeeks()) && (clientTotalGross.add(wCompListDto.getSumFeesableAmount()).compareTo(wCompListDto.getNotBeforeClientTotalGross()) >= 0)) {
						if (wCompListDto.getRateType().equalsIgnoreCase("PERCENT")) {
							wCompDto.setFeesable(wCompListDto.getSumFeesableAmount().multiply(wCompListDto.getFeeRate()).divide(new BigDecimal("100.00"), 2, RoundingMode.HALF_UP));
							wCompDto.setCalculatedOn(wCompListDto.getSumFeesableAmount());
						} else if (wCompListDto.getRateType().equalsIgnoreCase("FLAT AMOUNT")) {
							if (isFirstRowForEmployee || !previousFeeTypeId.equals(wCompListDto.getFeeTypeId())) {
								wCompDto.setFeesable(wCompListDto.getFeeRate().setScale(2, RoundingMode.HALF_UP));
								wCompDto.setCalculatedOn(BigDecimal.ZERO);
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
							wCompDto.setFeesable(BigDecimal.ZERO);
							wCompDto.setCalculatedOn(BigDecimal.ZERO);
							invoiceMessage.setSeverity(ERROR);
							invoiceMessage.setMessageType("GTN-FEETAX");
							invoiceMessage.setDeleted(0);
							invoiceMessage.setMessage("Employee - " + wCompListDto.getSsn() + " - " + wCompDto.getLastName() + ", " + wCompDto.getFirstName() + " - WComp - Unknown Fee Rate Type '" + wCompListDto.getRateType());
							invoiceMessage.setInvoiceGroupId(invoiceGroupId);
							if (invoiceMessage.getInvoiceGroupId() == null || invoiceMessage.getInvoiceGroupId() == 0) {
								invoiceMessage.setInvoiceGroupId(null);
							}
							if (invoiceMessage.getInvoiceSheetId() == null || invoiceMessage.getInvoiceSheetId() == 0) {
								invoiceMessage.setInvoiceSheetId(null);
							}
							this.invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
							logger.info(invoiceMessage.getMessage());
							return false;
						}
						
						if (clientTotalGross.compareTo(wCompListDto.getNotBeforeClientTotalGross()) < 0) {
							BigDecimal originalCalculatedOn = wCompDto.getCalculatedOn();
							wCompDto.setCalculatedOn(wCompListDto.getNotBeforeClientTotalGross().subtract(clientTotalGross));
							wCompDto.setFeesable(wCompDto.getFeesable().multiply(wCompDto.getCalculatedOn()).divide(originalCalculatedOn, 2, RoundingMode.HALF_UP)); //Prorate Fee amount
						}
						
						if (wCompDto.getFeesable().compareTo(BigDecimal.ZERO) > 0) {
							//If Annual Limit specified, check YTD
							if (wCompDto.getFeeLimit().compareTo(BigDecimal.ZERO) > 0) {
								//Cap if necessary
								BigDecimal ytdFeesCalculatedOn = this.getYTDFeesCalculatedOn("US", wCompListDto.getState(), wCompListDto.getFeeTypeId());
								
								if (ytdFeesCalculatedOn.compareTo(wCompListDto.getFeeLimit()) >= 0) {
									wCompDto.setFeesable(BigDecimal.ZERO);
								} else if (ytdFeesCalculatedOn.add(wCompDto.getCalculatedOn()).compareTo(wCompDto.getFeeLimit()) > 0) {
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
					
					if (feesableWCompListIterator.hasNext()) {
						wCompListDto = feesableWCompListIterator.next();
						if (wCompListDto != null) {
							if (!wCompListDto.getFeeTypeId().equals(previousFeeTypeId)) {
								// Fee Changed
								if (wCompDto.getFeesable().compareTo(BigDecimal.ZERO) > 0) {
									
									wCompDto.setIsFeeChange(true);
									wCompDto.setIsPersonChange(true);
									wCompDto.setIsPeriodChange(true);
									wCompDto.setIsDayChange(true);
									wCompDto.setIsBatchFee(false);
									wCompDto.setPreviousFeeTypeId(previousFeeTypeId);
									adjustInvoiceTotalsWhenNecessary(wCompDto);
								}
								wCompDto.setFeeTypePersonFee(BigDecimal.ZERO);
								wCompDto.setFeeTypePersonPeriodFee(BigDecimal.ZERO);
								wCompDto.setFeeTypePersonDayFee(BigDecimal.ZERO);
							} else if (wCompListDto.getEorEmployeeId() != previousEorEmployeeId) {
								// Employee Changed
								if (wCompDto.getFeesable().compareTo(BigDecimal.ZERO) > 0) {
									
									wCompDto.setIsFeeChange(false);
									wCompDto.setIsPersonChange(true);
									wCompDto.setIsPeriodChange(true);
									wCompDto.setIsDayChange(true);
									wCompDto.setIsBatchFee(false);
									wCompDto.setPreviousFeeTypeId(previousFeeTypeId);
									adjustInvoiceTotalsWhenNecessary(wCompDto);
								}
								wCompDto.setFeeTypePersonFee(BigDecimal.ZERO);
								wCompDto.setFeeTypePersonPeriodFee(BigDecimal.ZERO);
								wCompDto.setFeeTypePersonDayFee(BigDecimal.ZERO);
								
							} else if (wCompListDto.getWorkPeriod() != previousWorkPeriod) {
								
								//Period Changed
								if (wCompDto.getFeesable().compareTo(BigDecimal.ZERO) > 0) {
									
									wCompDto.setIsFeeChange(false);
									wCompDto.setIsPersonChange(false);
									wCompDto.setIsPeriodChange(true);
									wCompDto.setIsDayChange(true);
									wCompDto.setIsBatchFee(false);
									adjustInvoiceTotalsWhenNecessary(wCompDto);
								}
								wCompDto.setFeeTypePersonPeriodFee(BigDecimal.ZERO);
								wCompDto.setFeeTypePersonDayFee(BigDecimal.ZERO);
								
							} else if (!wCompListDto.getWorkStartDate().equals(previousWorkStartDate)) {
								
								//Day Changed
								if (wCompDto.getFeesable().compareTo(BigDecimal.ZERO) > 0) {
									
									wCompDto.setIsFeeChange(false);
									wCompDto.setIsPersonChange(false);
									wCompDto.setIsPeriodChange(false);
									wCompDto.setIsDayChange(true);
									wCompDto.setIsBatchFee(false);
									adjustInvoiceTotalsWhenNecessary(wCompDto);
								}
								wCompDto.setFeeTypePersonDayFee(BigDecimal.ZERO);
								
							} else if (wCompDto.getFeesable().compareTo(BigDecimal.ZERO) > 0) {
								
								wCompDto.setIsFeeChange(false);
								wCompDto.setIsPersonChange(false);
								wCompDto.setIsPeriodChange(false);
								wCompDto.setIsDayChange(false);
								wCompDto.setIsBatchFee(false);
								adjustInvoiceTotalsWhenNecessary(wCompDto);
							}
							wCompDto.setFeeTypePersonDayFee(BigDecimal.ZERO);
						}
					} else {
						wCompListDto = null;
						if (wCompDto.getFeesable().compareTo(BigDecimal.ZERO) > 0) {
							
							wCompDto.setIsFeeChange(true);
							wCompDto.setIsPersonChange(true);
							wCompDto.setIsPeriodChange(true);
							wCompDto.setIsDayChange(true);
							wCompDto.setIsBatchFee(false);
							adjustInvoiceTotalsWhenNecessary(wCompDto);
						}
 					}
					
					if (wCompDto.getFeesable().compareTo(BigDecimal.ZERO) > 0 || wCompDto.getCalculatedOn().compareTo(BigDecimal.ZERO) > 0)  {
						
						wCompDto.setFeeTypeId(previousFeeTypeId);
						BeanUtils.copyProperties(wCompDto, billingFee);
						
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
						
						
						if (wCompDto != null && wCompDto.getPreviousDescription() != null) {
							if (wCompDto.getPreviousDescription().length() > 50) {
								// To avoid Data truncation  
								billingFee.setDescription(wCompDto.getPreviousDescription().substring(0, 49));
							} else {
								billingFee.setDescription(wCompDto.getPreviousDescription());
							}
						}
						
						billingFee.setAmountBilledOn(wCompDto.getCalculatedOn());
						billingFee.setAmount(wCompDto.getFeesable());
						billingFee.setCalculateBy(rateType);
						billingFee.setUpdateDatetime(new Date());
						billingFee.setUpdateUser(updateUser);
						billingFee.setDeleted(0);
						billingFee.setCreateDatetime(new Date());
						billingFee.setUpdateCount(0);
						billingFee.setIsFlat(0);
						billingFee.setCountry("US");
						billingFee.setWorkDate(wCompDto.getWorkStartDate());
						billingFee.setTaxableAmount(BigDecimal.ZERO);
						billingFee.setLineType("R");
						
						billingFee.setTk1Value(StringUtils.isBlank(billingFee.getTk1Value()) ? null : billingFee.getTk1Value());
						billingFee.setTk2Value(StringUtils.isBlank(billingFee.getTk2Value()) ? null : billingFee.getTk2Value());
						billingFee.setTk3Value(StringUtils.isBlank(billingFee.getTk3Value()) ? null : billingFee.getTk3Value());
						billingFee.setTk4Value(StringUtils.isBlank(billingFee.getTk4Value()) ? null : billingFee.getTk4Value());
						billingFee.setTk5Value(StringUtils.isBlank(billingFee.getTk5Value()) ? null : billingFee.getTk5Value());
						billingFee.setTk6Value(StringUtils.isBlank(billingFee.getTk6Value()) ? null : billingFee.getTk6Value());
						billingFee.setTk7Value(StringUtils.isBlank(billingFee.getTk7Value()) ? null : billingFee.getTk7Value());
						billingFee.setTk8Value(StringUtils.isBlank(billingFee.getTk8Value()) ? null : billingFee.getTk8Value());
						billingFee.setTk9Value(StringUtils.isBlank(billingFee.getTk9Value()) ? null : billingFee.getTk9Value());
						billingFee.setTk10Value(StringUtils.isBlank(billingFee.getTk10Value()) ? null : billingFee.getTk10Value());
						billingFee.setContractUnionScheduleOccupationId(previousContractUnionScheduleOccupationId);
						
						if (billingFee.getClientProductionJobNumberId() == null || billingFee.getClientProductionJobNumberId() == 0) {
							billingFee.setClientProductionJobNumberId(null);
						}
						if (billingFee.getContractUnionScheduleOccupationId() == null || billingFee.getContractUnionScheduleOccupationId() == 0) {
							billingFee.setContractUnionScheduleOccupationId(null);
						}
						if (billingFee.getFeeTypeId() == null || billingFee.getFeeTypeId() == 0) {
							billingFee.setFeeTypeId(null);
						}
						if (billingFee.getFringeLineId() == null || billingFee.getFringeLineId() == 0) {
							billingFee.setFringeLineId(null);
						}
						if (billingFee.getWcCodeId() == null || billingFee.getWcCodeId() == 0) {
							billingFee.setWcCodeId(null);
						}
						if (billingFee.getTimecardHeaderId() == null || billingFee.getTimecardHeaderId() == 0) {
							billingFee.setTimecardHeaderId(null);
						}
						if (billingFee.getWcStateId() == null || billingFee.getWcStateId() == 0) {
							billingFee.setWcStateId(null);
						}
						
						billingDao.saveOrUpdateBillingFee(billingFee);
						
						updateYTDFees(billingFeesYTDList, "US", previousWorkState, previousFeeTypeId, wCompDto.getFeesable(), wCompDto.getCalculatedOn());
					}
				}
			}
		}
		logger.info("processFeesOnWComp Completed");
		return true;
	}

	private void updateYTDFees(List<GtnBillingFeeDto> billingFeesYTDList, String country, String state, Integer feeTypeId, BigDecimal fee, BigDecimal calculatedOn) { 
		logger.info("updateYTDFees Started");
		
		GtnBillingFeeDto billingFeeDto = new GtnBillingFeeDto();
		
		BigDecimal previousAmount = BigDecimal.ZERO;
		BigDecimal previousCalculatedOnFee = BigDecimal.ZERO;
		
		for (int i = 0; i < billingFeesYTDList.size(); i++) {

			billingFeeDto = billingFeesYTDList.get(i);
			
			if (billingFeeDto.getCountry().equals(country) && billingFeeDto.getState().equals(state) && (billingFeeDto.getFeeTypeId().equals(feeTypeId))) {
				
				billingFeeDto.setAmount(billingFeeDto.getAmount().add(fee));
				billingFeeDto.setAmountBilledOn(billingFeeDto.getAmountBilledOn().add(calculatedOn));
				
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
		logger.info("updateYTDFees Completed");
	}
	//------------ Delete Fees ------------------------//

	@Override
	public Integer deleteBillingfee(Long invoiceGroupId) throws Exception {
		logger.info("GtnBillingServiceImpl -> deleteBillingfee");
		return this.gtnBillingDao.deleteBillingfee(invoiceGroupId);
	}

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


	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public Integer deleteFeesTaxesByInvg(Long invoiceGroupId, Integer updateUser) throws Exception {
		logger.info("GtnBillingServiceImpl -> deleteFeesTaxesByInvg");
		return this.gtnBillingDao.deleteFeesTaxesByInvg(invoiceGroupId, updateUser);
	}

	public HashMap<Integer, BigDecimal> getFeeTypeInvoiceFee() {
		return feeTypeInvoiceFee;
	}

	public void setFeeTypeInvoiceFee(HashMap<Integer, BigDecimal> feeTypeInvoiceFee) {
		this.feeTypeInvoiceFee = feeTypeInvoiceFee;
	}
	
	private BigDecimal getFeeTypeInvoiceFee(Integer feeTypeId) {

		BigDecimal fee = BigDecimal.ZERO;
		fee = feeTypeInvoiceFee.get(feeTypeId);
		fee = fee == null ? BigDecimal.ZERO : fee;
		return fee;
	}
	
	private void incrementFeeTypeInvoiceFee(Integer feeTypeId, BigDecimal amount) {

		BigDecimal fee = BigDecimal.ZERO;
		
		if (!feeTypeInvoiceFee.isEmpty() && feeTypeInvoiceFee.containsKey(feeTypeId)) {
			fee = feeTypeInvoiceFee.get(feeTypeId); 
			
			if (fee == null) {
				fee = BigDecimal.ZERO;
			}
		}
		
		feeTypeInvoiceFee.put(feeTypeId, fee.add(amount));
	}

	/**
	 * Retrieves the fee period cap amount for a given fee type from the FeeCalculationService.
	 * Results are cached in the provided map to avoid redundant lookups.
	 *
	 * IMPORTANT: Cache key is a composite of (feeTypeId + batchId) because different batches
	 * can have different arrival dates, which map to different fee periods with different cap amounts.
	 *
	 * @param feeTypeId the fee type ID
	 * @param batchId the batch ID
	 * @param clientId the client ID
	 * @param feeTypeCapAmounts cache map for storing cap amounts
	 * @return the cap amount if available, or BigDecimal.ZERO if not found
	 */
	private BigDecimal getFeePeriodCapAmount(Integer feeTypeId, Long batchId, Integer clientId,
			HashMap<String, BigDecimal> feeTypeCapAmounts) {
		logger.info("getFeePeriodCapAmount - Started for feeTypeId: " + feeTypeId + ", batchId: " + batchId);

		// Create composite cache key: feeTypeId + batchId
		String cacheKey = feeTypeId + "_" + batchId;

		// Check if already cached
		if (feeTypeCapAmounts.containsKey(cacheKey)) {
			BigDecimal cachedAmount = feeTypeCapAmounts.get(cacheKey);
			logger.info("getFeePeriodCapAmount - Returning cached cap amount: " + cachedAmount + " for key: " + cacheKey);
			return cachedAmount;
		}

		// Retrieve from FeeCalculationService
		try {
			Optional<BigDecimal> capAmountOpt = feeCalculationService.getFeePeriodCapAmount(batchId, clientId, feeTypeId);
			BigDecimal capAmount = capAmountOpt.orElse(BigDecimal.ZERO);

			// Cache the result (including zero to avoid repeated lookups)
			feeTypeCapAmounts.put(cacheKey, capAmount);

			logger.info("getFeePeriodCapAmount - Retrieved and cached cap amount: " + capAmount + " for key: " + cacheKey);
			return capAmount;
		} catch (Exception e) {
			logger.error("getFeePeriodCapAmount - Error retrieving cap amount for feeTypeId " + feeTypeId + ", batchId: " + batchId + ": " + e.getMessage());
			// Cache zero to avoid repeated failed lookups
			feeTypeCapAmounts.put(cacheKey, BigDecimal.ZERO);
			return BigDecimal.ZERO;
		}
	}

	/**
	 * Enriches the DTO with fee period cap amount from FeeCalculationService.
	 * This allows the existing adjustPersonTotalsWhenNecessary method to use the fee period cap
	 * without requiring any modifications to its signature or logic.
	 *
	 * IMPORTANT: Fee period caps OVERRIDE any legacy cap values when present.
	 * The purpose of fee periods is to provide dynamic cap amounts that supersede
	 * the originally calculated/configured cap values.
	 *
	 * SCOPE: Fee period caps are applied at the PERSON level (per employee), not invoice level.
	 * This means each employee has their own fee period cap limit.
	 *
	 * The batchId is extracted from the DTO itself to handle scenarios where an invoice group
	 * may contain multiple batches.
	 *
	 * @param gtnTimecardBillingDto the DTO to enrich
	 * @param clientId the client ID
	 * @param feeTypeCapAmounts cache map for storing cap amounts (key: feeTypeId_batchId)
	 */
	private void enrichDtoWithFeePeriodCap(GtnTimecardBillingDto gtnTimecardBillingDto,
			Integer clientId, HashMap<String, BigDecimal> feeTypeCapAmounts) {

		Integer previousFeeTypeId = gtnTimecardBillingDto.getPreviousFeeTypeId();
		Long batchId = gtnTimecardBillingDto.getBatchId();

		if (previousFeeTypeId != null && previousFeeTypeId != -1 && batchId != null) {
			BigDecimal feePeriodCap = getFeePeriodCapAmount(previousFeeTypeId, batchId, clientId, feeTypeCapAmounts);

			// Fee period cap OVERRIDES legacy cap when present
			if (feePeriodCap.compareTo(BigDecimal.ZERO) > 0) {
				BigDecimal originalCap = gtnTimecardBillingDto.getPreviousCapPersonInvoiceAmount();

				if (originalCap.compareTo(BigDecimal.ZERO) > 0 && !originalCap.equals(feePeriodCap)) {
					logger.info("enrichDtoWithFeePeriodCap - OVERRIDING person-level legacy cap: " + originalCap
						+ " with fee period cap: " + feePeriodCap
						+ " for feeTypeId: " + previousFeeTypeId + ", batchId: " + batchId);
				} else {
					logger.info("enrichDtoWithFeePeriodCap - Setting person-level fee period cap: " + feePeriodCap
						+ " for feeTypeId: " + previousFeeTypeId + ", batchId: " + batchId);
				}

				// Apply cap at PERSON level (per employee)
				gtnTimecardBillingDto.setPreviousCapPersonInvoiceAmount(feePeriodCap);
			}
			// If no fee period cap is found (returns zero), keep the legacy cap value unchanged
		}
	}

}
