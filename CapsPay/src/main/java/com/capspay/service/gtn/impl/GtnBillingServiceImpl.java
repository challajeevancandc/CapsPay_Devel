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
	
	public void processFeeOnGross(Long invoiceGroupId, Integer clientId, Integer eorId, String payDate, Integer lastYtdFeeForEmployee, Integer maximumYtdFeeForEmployee, Integer updateUser, Integer updateCount) {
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
					}
					
					gtnTimecardBillingDto.setFeeTypePersonFee(new BigDecimal("0.00"));
					gtnTimecardBillingDto.setFeeTypePersonPeriodFee(new BigDecimal("0.00"));
					gtnTimecardBillingDto.setFeeTypePersonDayFee(new BigDecimal("0.00"));
					
					logger.info("===================================================");
					logger.info("Fees for Employee #: " + gtnTimecardBillingListDto.getSsn());
					logger.info("===================================================");
					
					if (gtnTimecardBillingDto.getEorEmployeeId() == previousEorEmployeeId) {
						
						if (previousFeeTypeId != gtnTimecardBillingDto.getFeeTypeId()) {
							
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
						
						if ((clientPayrollWeeks >= gtnTimecardBillingDto.getNotBeforeClientPayrollWeeks()) && 
								(clientTotalGross.add(gtnTimecardBillingDto.getSumFeesableAmount()).compareTo(gtnTimecardBillingDto.getNotBeforeClientTotalGross()) >= 0)) {
							
							if (gtnTimecardBillingDto.getRateType().equalsIgnoreCase("PERCENT")) {
								
								gtnTimecardBillingDto.setFeesable(gtnTimecardBillingDto.getSumFeesableAmount().multiply(gtnTimecardBillingDto.getFeeRate()).divide(new BigDecimal("100.00"), 2, RoundingMode.HALF_UP));
								gtnTimecardBillingDto.setCalculatedOn(gtnTimecardBillingDto.getSumFeesableAmount());
								
							} else if (gtnTimecardBillingDto.getRateType().equalsIgnoreCase("FLAT AMOUNT")) {
								
								if (!previousFeeTypeId.equals(gtnTimecardBillingDto.getFeeTypeId()) || isFirstRowForEmployee) {
									gtnTimecardBillingDto.setFeesable(gtnTimecardBillingDto.getFeeRate().setScale(2, RoundingMode.HALF_UP));
									gtnTimecardBillingDto.setCalculatedOn(new BigDecimal("0"));
								}
							} else if (gtnTimecardBillingDto.getRateType().equalsIgnoreCase("PER PAID DAY")) {
								
								if (!gtnTimecardBillingDto.getWorkStartDate().equals(previousWorkStartDate) || !previousFeeTypeId.equals(gtnTimecardBillingDto.getFeeTypeId())) {
									
									gtnTimecardBillingDto.setFeesable(gtnTimecardBillingDto.getFeeRate().setScale(2, RoundingMode.HALF_UP));
									gtnTimecardBillingDto.setCalculatedOn(gtnTimecardBillingDto.getSumFeesableAmount());
									
								}
							} else if (gtnTimecardBillingDto.getRateType().equalsIgnoreCase("PER PAYCHECK")) {
								
								if (isFirstRowForEmployee || !previousFeeTypeId.equals(gtnTimecardBillingDto.getFeeTypeId())) {
									
									gtnTimecardBillingDto.setFeesable(gtnTimecardBillingDto.getFeeRate().setScale(2, RoundingMode.HALF_UP));
									gtnTimecardBillingDto.setCalculatedOn(gtnTimecardBillingDto.getSumFeesableAmount());
								}
							} else if (gtnTimecardBillingDto.getRateType().equalsIgnoreCase("PER TIMECARD")) {
								
								if (!gtnTimecardBillingDto.getWorkPeriod().equals(previousWorkPeriod) || !previousFeeTypeId.equals(gtnTimecardBillingDto.getFeeTypeId())) {
									
									gtnTimecardBillingDto.setFeesable(gtnTimecardBillingDto.getFeeRate().setScale(2, RoundingMode.HALF_UP));
									gtnTimecardBillingDto.setCalculatedOn(gtnTimecardBillingDto.getSumFeesableAmount());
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
						
						if (clientTotalGross.compareTo(gtnTimecardBillingDto.getNotBeforeClientTotalGross()) < 0) {
							
							BigDecimal originalAmountCalculatedOn = gtnTimecardBillingDto.getCalculatedOn();
							gtnTimecardBillingDto.setCalculatedOn(gtnTimecardBillingDto.getNotBeforeClientTotalGross().subtract(clientTotalGross));
							gtnTimecardBillingDto.setFeesable(gtnTimecardBillingDto.getFeesable().multiply(gtnTimecardBillingDto.getCalculatedOn()).divide(originalAmountCalculatedOn, 2, RoundingMode.HALF_UP));
						}
						
						if (gtnTimecardBillingDto.getFeesable().compareTo(new BigDecimal("0.00")) > 0) {
							//If Annual Limit specified, check YTD
							
							if (gtnTimecardBillingDto.getFeeLimit() != null && gtnTimecardBillingDto.getFeeLimit().compareTo(new BigDecimal("0.00")) > 0) {
								
								BigDecimal ytdFeesCalculatedOn = this.getYTDFeesCalculatedOn("US", gtnTimecardBillingDto.getState(), gtnTimecardBillingDto.getWcCodeId());
								
								if (ytdFeesCalculatedOn.compareTo(gtnTimecardBillingDto.getFeeLimit()) >= 0) {
									gtnTimecardBillingDto.setFeesable(new BigDecimal("0.00"));
								} else if (ytdFeesCalculatedOn.add(gtnTimecardBillingDto.getCalculatedOn()).compareTo(gtnTimecardBillingDto.getFeeLimit()) > 0) {
									BigDecimal originalCalculatedOn = gtnTimecardBillingDto.getCalculatedOn();
									gtnTimecardBillingDto.setCalculatedOn(gtnTimecardBillingDto.getFeeLimit().subtract(ytdFeesCalculatedOn));
									gtnTimecardBillingDto.setFeesable(gtnTimecardBillingDto.getFeeLimit().multiply(gtnTimecardBillingDto.getCalculatedOn()).divide(originalCalculatedOn, 2, RoundingMode.HALF_UP));
								}
							}
						}
						
						previousInvoiceSheetId = gtnTimecardBillingDto.getInvoiceSheetId();
						previousTimecardHeaderId = gtnTimecardBillingDto.getTimecardHeaderId();
						previousFeeTypeId = gtnTimecardBillingDto.getFeeTypeId();
						previousScheduleOccupationId = gtnTimecardBillingDto.getContractUnionScheduleOccupationId();
						previousWorkPeriod = gtnTimecardBillingDto.getWorkPeriod();
						previousStartOfWeek = gtnTimecardBillingDto.getStartOfWeek();
						previousWorkStartDate = gtnTimecardBillingDto.getWorkStartDate();
						//gtnTimecardBillingDto.getState();
						
						clientTotalGross = clientTotalGross.add(gtnTimecardBillingDto.getSumFeesableAmount()); // check sumFEesable amnt frm SP
						
						i = i + 1;
						if (i < feesableGrossNonFlatList.size()) {
							
							gtnTimecardBillingListDto = feesableGrossNonFlatList.get(i);
							
							gtnTimecardBillingListDto.setPreviousMinimumPersonDayInvoiceAmount(new BigDecimal("0.00"));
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
							gtnTimecardBillingListDto.setPreviousMinimumPersonDayInvoiceAmount(gtnTimecardBillingDto.getMinimumPersonDayInvoiceAmount());
							
							
							isFirstRowForEmployee = false;

							if (gtnTimecardBillingListDto != null) {
								
								gtnTimecardBillingListDto.setFeesable(gtnTimecardBillingDto.getFeesable());
								if (gtnTimecardBillingListDto.getFeeTypeId() != previousFeeTypeId) {
									
									/*gtnTimecardBillingListDto.setFeesable(new BigDecimal("0.00"));
									gtnTimecardBillingListDto.setCalculatedOn(new BigDecimal("0.00"));*/
									
									//Fee changed
									if (gtnTimecardBillingListDto.getFeesable().compareTo(new BigDecimal("0.00")) > 0) {
										
										gtnTimecardBillingListDto.setIsFeeChange(true);
										gtnTimecardBillingListDto.setIsPersonChange(true);
										gtnTimecardBillingListDto.setIsPeriodChange(true);
										gtnTimecardBillingListDto.setIsDayChange(true);
										gtnTimecardBillingListDto.setIsBatchFee(false);
										adjustInvoiceTotalsWhenNecessary(gtnTimecardBillingListDto);
									}
									
									gtnTimecardBillingListDto.setFeeTypePersonFee(new BigDecimal("0.00"));
									gtnTimecardBillingListDto.setFeeTypePersonPeriodFee(new BigDecimal("0.00"));
									gtnTimecardBillingListDto.setFeeTypePersonDayFee(new BigDecimal("0.00"));
									
								} else if (gtnTimecardBillingListDto.getEorEmployeeId() != previousEorEmployeeId) {
									//Employee changed
									if (gtnTimecardBillingListDto.getFeesable().compareTo(new BigDecimal("0.0")) > 0) {
										
										gtnTimecardBillingListDto.setIsFeeChange(false);
										gtnTimecardBillingListDto.setIsPersonChange(true);
										gtnTimecardBillingListDto.setIsPeriodChange(true);
										gtnTimecardBillingListDto.setIsDayChange(true);
										gtnTimecardBillingListDto.setIsBatchFee(false);
										
										adjustInvoiceTotalsWhenNecessary(gtnTimecardBillingListDto);
										
										gtnTimecardBillingListDto.setFeeTypePersonFee(new BigDecimal("0.00"));
										gtnTimecardBillingListDto.setFeeTypePersonPeriodFee(new BigDecimal("0.00"));
										gtnTimecardBillingListDto.setFeeTypePersonDayFee(new BigDecimal("0.00"));
										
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
										
										gtnTimecardBillingListDto.setFeeTypePersonPeriodFee(new BigDecimal("0.00"));
										gtnTimecardBillingListDto.setFeeTypePersonDayFee(new BigDecimal("0.00"));
										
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
										
										gtnTimecardBillingListDto.setFeeTypePersonDayFee(new BigDecimal("0.00"));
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
						
						// ===================================================================================================
						/*String lineType = "F";
						Integer taxtypeId = null;
						Integer wcCodeId = null;
						
						
						if (gtnTimecardBillingDto.getFeesable().compareTo(new BigDecimal("0.00")) > 0) {
							
							if (gtnTimecardBillingDto.getPreviousDistribution().compareTo(new BigDecimal("100")) != 0) {
								
								if (gtnTimecardBillingDto.getPreviousTaxTypeId() > 0) {
									lineType = "T";
									taxtypeId = gtnTimecardBillingDto.getPreviousTaxTypeId();
								} else if (gtnTimecardBillingDto.getPreviousOverheadType().equals("WC")) {
									lineType = "W";
									wcCodeId= this.gtnBillingDao.getWcCodeId();
								}
								
								System.out.println(lineType);
								System.out.println(taxtypeId);
								System.out.println(wcCodeId);
								
							}
						}*/
						// ===================================================================================================
						// Save Info
						gtnTimecardBillingDto.setBillingFeeId(null);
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
						billingFee.setTaxRate(new BigDecimal("0.00"));
						billingDao.saveOrUpdateBillingFee(billingFee);
						// UpdateYtdFees
					}
				}
			}
			
		} catch (BeansException e) {
			e.printStackTrace();
		}
	}
	
	private void adjustInvoiceTotalsWhenNecessary(GtnTimecardBillingDto gtnTimecardBillingDto) {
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
				//incrementFeeTypeInvoiceFee(previousFeeTypeId, gtnTimecardBillingDto.getFeesable());
				
				feeTypeInvoiceFee.put(previousFeeTypeId, gtnTimecardBillingDto.getFeesable());
			}

		} else {
			feeTypeInvoiceFee.put(previousFeeTypeId, gtnTimecardBillingDto.getFeesable());
		}
	}
	
	private void adjustPersonTotalsWhenNecessary(GtnTimecardBillingDto gtnTimecardBillingDto) {
		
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
	public void processFeeOnFringes(Long invoiceGroupId, Integer clientId, Integer eorId, String payDate, Integer lastYtdFeeForEmployee, Integer maximumYtdFeeForEmployee, Integer updateUser, Integer updateCount) {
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
					
				}
				
				
			}
		}
	}
}
