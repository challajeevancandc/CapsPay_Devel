package com.capspay.service.gtn.impl;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dto.gtn.GtnGarnishmentCreditDto;
import com.capspay.dto.gtn.GtnGarnishmentDto;
import com.capspay.dto.gtn.GtnGarnishmentRecoupDto;
import com.capspay.dto.gtn.GtnGarnishmentWorkPeriod;
import com.capspay.dto.gtn.GtnPsDeductionDto;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.service.gtn.GtnGarnishmentService;
import com.capspay.service.gtn.GtnService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.DateUtil;

@Service
@Transactional
public class GtnGarnishmentServiceImpl implements GtnGarnishmentService {

	private static final Logger logger = LoggerFactory.getLogger(GtnGarnishmentServiceImpl.class);

	@Autowired
	GtnCalculationService gtnCalculationService;
	
	
	@Autowired
	GtnService gtnService;
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW) 
	public boolean processEmployeeGarnishments(Long invoiceGroupId, String payDate, Integer updateUser) throws Exception {
		
		logger.info("processEmployeeGarnishments - Started");
		try {
			
			gtnCalculationService.saveInvoiceLog(invoiceGroupId, updateUser, "CalcGarnishment");
			List<GtnGarnishmentDto> garnishmentList = gtnCalculationService.getGarnishmentList(invoiceGroupId, payDate);
			
			List <GtnPsDeductionDto> employeeGarnishments = new ArrayList<GtnPsDeductionDto>();
			
			List<GtnGarnishmentCreditDto> employeeGarnishmentCredits = new ArrayList<GtnGarnishmentCreditDto>();
			
			if (garnishmentList != null && !garnishmentList.isEmpty()) {
				Iterator<GtnGarnishmentDto> iterator = garnishmentList.iterator();
				
				GtnGarnishmentDto garnishmentDto = iterator.next();
				
				while (garnishmentDto != null) {
					BigDecimal netAmount = garnishmentDto.getNetAmount();
					Integer eorEmployeeId = garnishmentDto.getEorEmployeeId();
					int prevGarnishmentTypeId = -1;
					
					BigDecimal totalCreditAmount = BigDecimal.ZERO;
					
					// total Garnishment including SUPPORT, STATE
					BigDecimal totalGarnishment = BigDecimal.ZERO;
					BigDecimal prevGarnishmentAmount = BigDecimal.ZERO;
					BigDecimal totalStateGarnishment = BigDecimal.ZERO;
					BigDecimal totalOtherGarnishment = BigDecimal.ZERO;
					BigDecimal totalSupportGarnishment = BigDecimal.ZERO;
					BigDecimal totalMaxSupportGarnishment = BigDecimal.ZERO;
					
					BigDecimal totalRemainingStateGarnishment = BigDecimal.ZERO;
					BigDecimal totalRemainingOtherGarnishment = BigDecimal.ZERO;
					BigDecimal totalRemainingSupportGarnishment = BigDecimal.ZERO;
					Integer prevEorEmployeeGarnishmentId = -1;
					BigDecimal ytdGarnishmentAmount = BigDecimal.ZERO;
					
					
					while (eorEmployeeId.equals(garnishmentDto.getEorEmployeeId())) {
						eorEmployeeId =  garnishmentDto.getEorEmployeeId();
						// reset garnishment credit amount if garnishment type changed
						if (prevGarnishmentTypeId != garnishmentDto.getGarnishmentTypeId()) {
							prevGarnishmentTypeId = garnishmentDto.getGarnishmentTypeId();
							totalCreditAmount = garnishmentDto.getGarnishmentCreditAmount();
							prevEorEmployeeGarnishmentId = garnishmentDto.getEorEmployeeGarnishmentId();
						}

						if ("STATE".equalsIgnoreCase(garnishmentDto.getGarnishmentType()) ||"VEHICLE".equalsIgnoreCase(garnishmentDto.getGarnishmentType())||"SHERIFF".equalsIgnoreCase(garnishmentDto.getGarnishmentType())||"DEBT".equalsIgnoreCase(garnishmentDto.getGarnishmentType())|| "OTHERS".equalsIgnoreCase(garnishmentDto.getGarnishmentType())||"EDUCATION".equalsIgnoreCase(garnishmentDto.getGarnishmentType())) {
							// It is calculated based on check date
							BigDecimal garnishmentAmount = BigDecimal.ZERO;
							BigDecimal creditAmount = BigDecimal.ZERO;
							
							BigDecimal maxGarnishmentAmt = garnishmentDto.getDisposibleIncome()
									.multiply(garnishmentDto.getMaxPeriodPct()).divide(new BigDecimal(100), RoundingMode.HALF_UP)
									.setScale(2, RoundingMode.HALF_UP);
							
							if (garnishmentDto.getPayPeriodExemptAmount().compareTo(BigDecimal.ZERO) > 0) {
								garnishmentAmount = netAmount.subtract(garnishmentDto.getPayPeriodExemptAmount());
								
								if (garnishmentDto.getPayPeriodAmount().compareTo(BigDecimal.ZERO) > 0								
										&& garnishmentAmount.compareTo(garnishmentDto.getPayPeriodAmount().subtract(garnishmentDto.getCalculatedGarnishmentPeriodAmount())) > 0) {
									garnishmentAmount = garnishmentDto.getPayPeriodAmount().subtract(garnishmentDto.getCalculatedGarnishmentPeriodAmount());
								}
							} else {
								if (garnishmentDto.getPayPeriodAmount().compareTo(BigDecimal.ZERO) > 0) {
									garnishmentAmount = garnishmentDto.getPayPeriodAmount().subtract(garnishmentDto.getCalculatedGarnishmentPeriodAmount());
								} else {
									garnishmentAmount = maxGarnishmentAmt;
								}
							}
							
							// extra check to handle negative amount during period garnishment amount
							if (garnishmentAmount.compareTo(BigDecimal.ZERO) < 0) {
								garnishmentAmount = BigDecimal.ZERO;											
							}
							
							BigDecimal amountDue = garnishmentDto.getAmountDue();
							
							// Check whether YTD crossed
							if (!(amountDue.compareTo(garnishmentDto.getYtdGarnishmentAmount().add(prevGarnishmentAmount)) <= 0 || garnishmentDto.getDisposibleIncome().compareTo(garnishmentDto.getFedMinWage()) < 0) && netAmount.compareTo(garnishmentDto.getFedMinWage()) > 0) {
								// Already met the limit, no need to process this garnishment
								// If disposible income is less than the federal minimum wage
								amountDue = amountDue.subtract(garnishmentDto.getYtdGarnishmentAmount().add(prevGarnishmentAmount));						
								// Check for DUE amount
								if (garnishmentAmount.compareTo(amountDue) > 0) {
									garnishmentAmount = amountDue;
								}
								
								// Check for partial garnishment
								if (netAmount.subtract(garnishmentAmount).compareTo(garnishmentDto.getFedMinWage()) < 0) {
									// Reduce garnishment amount
									garnishmentAmount = netAmount.subtract(garnishmentDto.getFedMinWage());
								}
								
								if ("STATE".equalsIgnoreCase(garnishmentDto.getGarnishmentType()) ||"VEHICLE".equalsIgnoreCase(garnishmentDto.getGarnishmentType())||"SHERIFF".equalsIgnoreCase(garnishmentDto.getGarnishmentType())||"DEBT".equalsIgnoreCase(garnishmentDto.getGarnishmentType())) {
									if (totalStateGarnishment.compareTo(maxGarnishmentAmt) > 0 || totalGarnishment.compareTo(maxGarnishmentAmt) > 0) {
										// Already maxed out garnishment
										garnishmentAmount = BigDecimal.ZERO;
									} else if (totalStateGarnishment.add(garnishmentAmount).compareTo(maxGarnishmentAmt) > 0) {
										// partial garnishment
										garnishmentAmount = maxGarnishmentAmt.subtract(totalStateGarnishment);
										
										if (totalGarnishment.add(garnishmentAmount).compareTo(maxGarnishmentAmt) > 0) {
											garnishmentAmount = maxGarnishmentAmt.subtract(totalGarnishment);
										}
									} else if (totalGarnishment.add(garnishmentAmount).compareTo(maxGarnishmentAmt) > 0) {
										garnishmentAmount = maxGarnishmentAmt.subtract(totalGarnishment);
									}
									
									totalStateGarnishment = totalStateGarnishment.add(garnishmentAmount);
								} else {
									if (totalOtherGarnishment.compareTo(maxGarnishmentAmt) > 0 || totalGarnishment.compareTo(maxGarnishmentAmt) > 0) {
										// Already maxed out garnishment
										garnishmentAmount = BigDecimal.ZERO;
									} else if (totalOtherGarnishment.add(garnishmentAmount).compareTo(maxGarnishmentAmt) > 0) {
										// partial garnishment
										garnishmentAmount = maxGarnishmentAmt.subtract(totalOtherGarnishment);
										
										if (totalGarnishment.add(garnishmentAmount).compareTo(maxGarnishmentAmt) > 0) {
											garnishmentAmount = maxGarnishmentAmt.subtract(totalGarnishment);
										}
									} else if (totalGarnishment.add(garnishmentAmount).compareTo(maxGarnishmentAmt) > 0) {
										garnishmentAmount = maxGarnishmentAmt.subtract(totalGarnishment);
									}
									
									totalOtherGarnishment = totalOtherGarnishment.add(garnishmentAmount);
								}
								
								// Check for any garnishment credit
								if (garnishmentAmount.compareTo(BigDecimal.ZERO) > 0 && totalCreditAmount.compareTo(BigDecimal.ZERO) > 0) {
									
									if (totalCreditAmount.compareTo(garnishmentAmount) >= 0) {
										// If more credit amount, take full garnishment.
										creditAmount = garnishmentAmount;
										garnishmentAmount = BigDecimal.ZERO;
									} else {
										// if garnishment amount is more than credit amount, take full credit amount
										creditAmount = totalCreditAmount;
										garnishmentAmount = garnishmentAmount.subtract(totalCreditAmount);
									}
									
									// update credit amount
									totalCreditAmount = totalCreditAmount.subtract(creditAmount);
									garnishmentDto.setGarnishmentCreditAmount(garnishmentDto.getGarnishmentCreditAmount().subtract(creditAmount));
											
									GtnGarnishmentCreditDto garnishmentCreditDto = new GtnGarnishmentCreditDto();
									garnishmentCreditDto.setTimecardDeductionId(null);
									garnishmentCreditDto.setAmount(creditAmount.negate());
									garnishmentCreditDto.setInvoiceGroupId(invoiceGroupId);
									garnishmentCreditDto.setIsDeleted(0);
									garnishmentCreditDto.setUpdateCount(0);
									garnishmentCreditDto.setCreatedOn(DateUtil.getFullDate());
									garnishmentCreditDto.setUpdatedOn(DateUtil.getFullDate());
									garnishmentCreditDto.setUpdatedBy(updateUser);
									
									garnishmentCreditDto.setPaySheetId(garnishmentDto.getPaySheetId());
									garnishmentCreditDto.setEorEmployeeGarnishmentId(garnishmentDto.getEorEmployeeGarnishmentId());
									garnishmentCreditDto.setGarnishmentTypeId(garnishmentDto.getGarnishmentTypeId());
									garnishmentCreditDto.setEorEmployeeId(garnishmentDto.getEorEmployeeId());
									
									employeeGarnishmentCredits.add(garnishmentCreditDto);
									
								} else if (garnishmentAmount.compareTo(BigDecimal.ZERO) == 0 && totalCreditAmount.compareTo(BigDecimal.ZERO) > 0) {
									// Only During adjustments with check cashed. Get all recoup deduction
									List<GtnGarnishmentRecoupDto> deductionList = gtnCalculationService.getGarnishmentPeriodRecoupAndNetAmountByPaySheetId(garnishmentDto.getPaySheetId(), garnishmentDto.getWorkPeriod());
									if (deductionList != null && !deductionList.isEmpty()) {
										for (GtnGarnishmentRecoupDto deductionDto : deductionList) {
											creditAmount = BigDecimal.ZERO;
											
											if (totalCreditAmount.compareTo(deductionDto.getRecoupAmount().abs()) >= 0) {
												// If more credit amount, take full offseting deduction.
												creditAmount = deductionDto.getRecoupAmount().abs();
												deductionDto.setRecoupAmount(BigDecimal.ZERO);
											} else {
												// if offseting deduction amount is more than credit amount, take full credit amount
												creditAmount = totalCreditAmount;
												deductionDto.setRecoupAmount(deductionDto.getRecoupAmount().subtract(totalCreditAmount));
											}
											
											// update credit amount
											totalCreditAmount = totalCreditAmount.subtract(creditAmount);
											garnishmentDto.setGarnishmentCreditAmount(garnishmentDto.getGarnishmentCreditAmount().subtract(creditAmount));
											
											GtnGarnishmentCreditDto garnishmentCreditDto = new GtnGarnishmentCreditDto();
											garnishmentCreditDto.setTimecardDeductionId(null);
											garnishmentCreditDto.setAmount(creditAmount.negate());
											garnishmentCreditDto.setInvoiceGroupId(invoiceGroupId);
											garnishmentCreditDto.setIsDeleted(0);
											garnishmentCreditDto.setUpdateCount(0);
											garnishmentCreditDto.setCreatedOn(DateUtil.getFullDate());
											garnishmentCreditDto.setUpdatedOn(DateUtil.getFullDate());
											garnishmentCreditDto.setUpdatedBy(updateUser);
											garnishmentCreditDto.setPaySheetId(garnishmentDto.getPaySheetId());
											garnishmentCreditDto.setEorEmployeeGarnishmentId(garnishmentDto.getEorEmployeeGarnishmentId());
											garnishmentCreditDto.setGarnishmentTypeId(garnishmentDto.getGarnishmentTypeId());
											garnishmentCreditDto.setEorEmployeeId(garnishmentDto.getEorEmployeeId());
											employeeGarnishmentCredits.add(garnishmentCreditDto);
										}
										
										// save deductions amount
										gtnService.updateOffsettingDeductions(deductionList);
									}
								
								}
								
								if (garnishmentAmount.compareTo(BigDecimal.ZERO) > 0) {
									netAmount = netAmount.subtract(garnishmentAmount);
									
									totalGarnishment = totalGarnishment.add(garnishmentAmount);
									
									// update amount due
									garnishmentDto.setAmountDue(garnishmentDto.getAmountDue().subtract(garnishmentAmount));
									
									
									GtnPsDeductionDto employeeGarnishment = new GtnPsDeductionDto();
									employeeGarnishment.setPaySheetId(garnishmentDto.getPaySheetId());
									employeeGarnishment.setAmountCalculatedOn(garnishmentDto.getNetAmount());
									employeeGarnishment.setCalcBy("FLAT");
									employeeGarnishment.setDeductionAmount(garnishmentAmount);
									employeeGarnishment.setEorEmployeeMtfId(null);
									employeeGarnishment.setEorEmployeeGarnishmentId(garnishmentDto.getEorEmployeeGarnishmentId());
									employeeGarnishment.setIsNotTaken(0);
									employeeGarnishment.setDeductionDate(DateUtil.getCurrentDate());
									employeeGarnishment.setUpdatedBy(updateUser);
									employeeGarnishment.setCreatedOn(DateUtil.getFullDate());
									employeeGarnishment.setUpdatedOn(DateUtil.getFullDate());
									employeeGarnishment.setWorkPeriod(garnishmentDto.getWorkPeriod());
									
									employeeGarnishment.setRemainingAmount(garnishmentDto.getRemainingGarnishmentAmount());
									employeeGarnishment.setGarnishmentTypeId(garnishmentDto.getGarnishmentTypeId());
									employeeGarnishment.setEorEmployeeId(garnishmentDto.getEorEmployeeId());
									
									employeeGarnishments.add(employeeGarnishment);
								}
								
								if (creditAmount.compareTo(BigDecimal.ZERO) > 0 && netAmount.compareTo(BigDecimal.ZERO) > 0) {
									netAmount = netAmount.subtract(creditAmount);
								}
								prevGarnishmentAmount = prevGarnishmentAmount.add(garnishmentAmount);
							}
						} else if ("IRS_LEVY".equalsIgnoreCase(garnishmentDto.getGarnishmentType()) || "SUPPORT".equalsIgnoreCase(garnishmentDto.getGarnishmentType()) || "CHILD_SUPPORT".equalsIgnoreCase(garnishmentDto.getGarnishmentType()) || "SPOUSE_SUPPORT".equalsIgnoreCase(garnishmentDto.getGarnishmentType())){
							// It is calculated based on work period
							BigDecimal prevIrsLevyGarnishmentAmount = BigDecimal.ZERO;
							
							List<GtnGarnishmentWorkPeriod> garnishmentWorkPeriodList = gtnCalculationService.getGarnishmentWorkPeriodList(invoiceGroupId, garnishmentDto.getEorEmployeeId(), garnishmentDto.getEorEmployeeGarnishmentId());
							
							BigDecimal subNetAmount = netAmount.divide((garnishmentWorkPeriodList == null || garnishmentWorkPeriodList.isEmpty() ? BigDecimal.ONE : new BigDecimal(garnishmentWorkPeriodList.size())), RoundingMode.HALF_UP);
							
							BigDecimal decimalAmount = netAmount.subtract(subNetAmount.multiply(new BigDecimal(garnishmentWorkPeriodList.size())));
							
							ytdGarnishmentAmount = garnishmentDto.getYtdGarnishmentAmount();
							
							for (GtnGarnishmentWorkPeriod gtnGarnishmentWorkPeriod : garnishmentWorkPeriodList) {
								
								BigDecimal garnishmentAmount = BigDecimal.ZERO;
								BigDecimal creditAmount = BigDecimal.ZERO;
								
								if ("IRS_LEVY".equalsIgnoreCase(garnishmentDto.getGarnishmentType())) {
									ytdGarnishmentAmount = ytdGarnishmentAmount.add(prevIrsLevyGarnishmentAmount);
									// Already paid for this period. Take full amount.
									if (garnishmentDto.getFinalAmount().subtract(ytdGarnishmentAmount).compareTo(subNetAmount) <= 0) {
										garnishmentAmount = garnishmentDto.getFinalAmount().subtract(ytdGarnishmentAmount);
										
										if (garnishmentDto.getFinalAmount().subtract(ytdGarnishmentAmount).compareTo(subNetAmount.subtract(garnishmentDto.getAmountDue())) > 0) {
											garnishmentAmount = subNetAmount.subtract(garnishmentDto.getAmountDue());
										}
										
										decimalAmount = BigDecimal.ZERO;
									} else {
										// If subnet is less than the due amount. apply garnishment on net amount
										// handled specially for monthly garnishment
										if ("M".equalsIgnoreCase(garnishmentDto.getPayFrequency()) && subNetAmount.compareTo(garnishmentDto.getAmountDue()) < 0) {
											garnishmentAmount = netAmount.subtract(garnishmentDto.getAmountDue());
										} else {
											// get garnishment amount based on his net amount and period net amount
											garnishmentAmount = subNetAmount.subtract(garnishmentDto.getAmountDue());
											garnishmentAmount = garnishmentAmount.add(decimalAmount);
											decimalAmount = BigDecimal.ZERO;
										}
									}
								} else {
									// Support
									// Find garnishment amount for this period
									garnishmentAmount = garnishmentDto.getDisposibleIncome()
											.multiply(garnishmentDto.getCcpaMax()).divide(new BigDecimal(100), RoundingMode.HALF_UP)
											.setScale(2, RoundingMode.HALF_UP);
									
									totalMaxSupportGarnishment = garnishmentDto.getDisposibleIncome()
											.multiply(garnishmentDto.getMaximumGarnishmentPercent()).divide(new BigDecimal(100), RoundingMode.HALF_UP)
											.setScale(2, RoundingMode.HALF_UP);
									
									BigDecimal garnishmentMaxAmount = garnishmentAmount;
									
									if (garnishmentAmount.compareTo(garnishmentDto.getPayPeriodAmount()) > 0) {
										garnishmentAmount = garnishmentDto.getPayPeriodAmount();
									}
									
									// check for period max amount
									 if (gtnGarnishmentWorkPeriod.getPeriodGarnishmentAmount().compareTo(BigDecimal.ZERO) > 0) {
										 // if already paid for this period - dont deduct garnishment
										 if (gtnGarnishmentWorkPeriod.getPeriodGarnishmentAmount().compareTo(garnishmentDto.getPayPeriodAmount()) >= 0) {
											 garnishmentAmount = BigDecimal.ZERO;	 
										 } else if ((gtnGarnishmentWorkPeriod.getPeriodGarnishmentAmount().add(garnishmentAmount)).compareTo(garnishmentDto.getPayPeriodAmount()) > 0) {
											 garnishmentAmount = garnishmentDto.getPayPeriodAmount().subtract(gtnGarnishmentWorkPeriod.getPeriodGarnishmentAmount());
										 }
									 }
									 
									 if (garnishmentAmount.compareTo(BigDecimal.ZERO) > 0) {
										 if (totalSupportGarnishment.compareTo(garnishmentMaxAmount) > 0 || totalGarnishment.compareTo(garnishmentMaxAmount) > 0) {
												// Already maxed out garnishment
												garnishmentAmount = BigDecimal.ZERO;
										} else if (totalSupportGarnishment.add(garnishmentAmount).compareTo(garnishmentMaxAmount) > 0) {
											// partial garnishment
											garnishmentAmount = garnishmentMaxAmount.subtract(totalSupportGarnishment);
										}
										 
										totalSupportGarnishment = totalSupportGarnishment.add(garnishmentAmount);
									 }
									 
									 if (garnishmentDto.getPayPeriodAmount().compareTo(BigDecimal.ZERO) > 0 
											 && gtnGarnishmentWorkPeriod.getPeriodGarnishmentAmount().add(garnishmentAmount).compareTo(garnishmentDto.getPayPeriodAmount()) < 0) { 
										 garnishmentDto.setRemainingGarnishmentAmount(garnishmentDto.getPayPeriodAmount().subtract(gtnGarnishmentWorkPeriod.getPeriodGarnishmentAmount().add(garnishmentAmount)));
										 totalRemainingSupportGarnishment = totalRemainingSupportGarnishment.add(garnishmentDto.getRemainingGarnishmentAmount());
									 }
								}

								// Check for any garnishment credit
								if (garnishmentAmount.compareTo(BigDecimal.ZERO) > 0 && totalCreditAmount.compareTo(BigDecimal.ZERO) > 0) {
									
									if (totalCreditAmount.compareTo(garnishmentAmount) >= 0) {
										// If more credit amount, take full garnishment.
										creditAmount = garnishmentAmount;
										garnishmentAmount = BigDecimal.ZERO;
									} else {
										// if garnishment amount is more than credit amount, take full credit amount
										creditAmount = totalCreditAmount;
										garnishmentAmount = garnishmentAmount.subtract(totalCreditAmount);
									}

									// update credit amount
									totalCreditAmount = totalCreditAmount.subtract(creditAmount);
									garnishmentDto.setGarnishmentCreditAmount(garnishmentDto.getGarnishmentCreditAmount().subtract(creditAmount));
											
									GtnGarnishmentCreditDto garnishmentCreditDto = new GtnGarnishmentCreditDto();
									garnishmentCreditDto.setTimecardDeductionId(null);
									garnishmentCreditDto.setAmount(creditAmount.negate());
									garnishmentCreditDto.setInvoiceGroupId(invoiceGroupId);
									garnishmentCreditDto.setIsDeleted(0);
									garnishmentCreditDto.setUpdateCount(0);
									garnishmentCreditDto.setCreatedOn(DateUtil.getFullDate());
									garnishmentCreditDto.setUpdatedOn(DateUtil.getFullDate());
									garnishmentCreditDto.setUpdatedBy(updateUser);
									garnishmentCreditDto.setPaySheetId(garnishmentDto.getPaySheetId());
									garnishmentCreditDto.setEorEmployeeGarnishmentId(garnishmentDto.getEorEmployeeGarnishmentId());
									garnishmentCreditDto.setGarnishmentTypeId(garnishmentDto.getGarnishmentTypeId());
									garnishmentCreditDto.setEorEmployeeId(garnishmentDto.getEorEmployeeId());
									employeeGarnishmentCredits.add(garnishmentCreditDto);
								} else if (garnishmentAmount.compareTo(BigDecimal.ZERO) == 0 && totalCreditAmount.compareTo(BigDecimal.ZERO) > 0) {
									// Only During adjustments with check cashed. Get all recoup deduction
									List<GtnGarnishmentRecoupDto> deductionList = gtnCalculationService.getGarnishmentPeriodRecoupAndNetAmountByPaySheetId(garnishmentDto.getPaySheetId(), gtnGarnishmentWorkPeriod.getWorkPeriod());
									if (deductionList != null && !deductionList.isEmpty()) {
										for (GtnGarnishmentRecoupDto deductionDto : deductionList) {
											creditAmount = BigDecimal.ZERO;
											
											BigDecimal actaulGarnishmentAmount = deductionDto.getNetAmount().subtract(garnishmentDto.getAmountDue());
											
											if (totalCreditAmount.compareTo(deductionDto.getRecoupAmount().abs()) >= 0) {
												// If more credit amount, take full offseting deduction.
												creditAmount = deductionDto.getRecoupAmount().abs();
												deductionDto.setRecoupAmount(BigDecimal.ZERO);
											} else {
												// if offseting deduction amount is more than credit amount, take full credit amount
												creditAmount = totalCreditAmount;
												deductionDto.setRecoupAmount(deductionDto.getRecoupAmount().subtract(totalCreditAmount));
											}
											
											// check cached. remove period garnishment amount
											if (creditAmount.compareTo(garnishmentDto.getAmountDue()) >= 0) {
												creditAmount = actaulGarnishmentAmount;
											}
											
											// update credit amount
											totalCreditAmount = totalCreditAmount.subtract(creditAmount);
											garnishmentDto.setGarnishmentCreditAmount(garnishmentDto.getGarnishmentCreditAmount().subtract(creditAmount));
											
											GtnGarnishmentCreditDto garnishmentCreditDto = new GtnGarnishmentCreditDto();
											garnishmentCreditDto.setTimecardDeductionId(null);
											garnishmentCreditDto.setAmount(creditAmount.negate());
											garnishmentCreditDto.setInvoiceGroupId(invoiceGroupId);
											garnishmentCreditDto.setIsDeleted(0);
											garnishmentCreditDto.setUpdateCount(0);
											garnishmentCreditDto.setCreatedOn(DateUtil.getFullDate());
											garnishmentCreditDto.setUpdatedOn(DateUtil.getFullDate());
											garnishmentCreditDto.setUpdatedBy(updateUser);
											garnishmentCreditDto.setPaySheetId(garnishmentDto.getPaySheetId());
											garnishmentCreditDto.setEorEmployeeGarnishmentId(garnishmentDto.getEorEmployeeGarnishmentId());
											garnishmentCreditDto.setGarnishmentTypeId(garnishmentDto.getGarnishmentTypeId());
											garnishmentCreditDto.setEorEmployeeId(garnishmentDto.getEorEmployeeId());
											employeeGarnishmentCredits.add(garnishmentCreditDto);
										}
										
										// save deductions amount
										gtnService.updateOffsettingDeductions(deductionList);
									}
									
								}



								// Proceed only if it has garnishment amount
								if (garnishmentAmount.compareTo(BigDecimal.ZERO) > 0) {
									netAmount = netAmount.subtract(garnishmentAmount);
									if ("IRS_LEVY".equalsIgnoreCase(garnishmentDto.getGarnishmentType())) {
										prevIrsLevyGarnishmentAmount = garnishmentAmount;
									}
									totalGarnishment = totalGarnishment.add(garnishmentAmount);
									// update amount due
									GtnPsDeductionDto employeeGarnishment = new GtnPsDeductionDto();
									employeeGarnishment.setPaySheetId(garnishmentDto.getPaySheetId());
									employeeGarnishment.setAmountCalculatedOn(garnishmentDto.getNetAmount());
									employeeGarnishment.setCalcBy("FLAT");
									employeeGarnishment.setDeductionAmount(garnishmentAmount);
									employeeGarnishment.setEorEmployeeMtfId(null);
									employeeGarnishment.setEorEmployeeGarnishmentId(garnishmentDto.getEorEmployeeGarnishmentId());
									employeeGarnishment.setIsNotTaken(0);
									employeeGarnishment.setDeductionDate(DateUtil.getCurrentDate());
									employeeGarnishment.setUpdatedBy(updateUser);
									employeeGarnishment.setCreatedOn(DateUtil.getFullDate());
									employeeGarnishment.setUpdatedOn(DateUtil.getFullDate());
									employeeGarnishment.setWorkPeriod(gtnGarnishmentWorkPeriod.getWorkPeriod());
									
									employeeGarnishment.setRemainingAmount(garnishmentDto.getRemainingGarnishmentAmount());
									employeeGarnishment.setGarnishmentTypeId(garnishmentDto.getGarnishmentTypeId());
									employeeGarnishment.setEorEmployeeId(garnishmentDto.getEorEmployeeId());
									
									employeeGarnishments.add(employeeGarnishment);
								}
								
								if (creditAmount.compareTo(BigDecimal.ZERO) > 0 && netAmount.compareTo(BigDecimal.ZERO) > 0) {
									netAmount = netAmount.subtract(creditAmount);
								}
							}
							
						}
					
						if (iterator.hasNext()) {
							garnishmentDto = iterator.next();
						} else {
							garnishmentDto = null;
							// break;
						}
						
						if (garnishmentDto == null || (eorEmployeeId.equals(garnishmentDto.getEorEmployeeId()) && !prevEorEmployeeGarnishmentId.equals(garnishmentDto.getEorEmployeeGarnishmentId()))) {
							prevGarnishmentAmount = BigDecimal.ZERO;
							if (garnishmentDto != null) {
								prevEorEmployeeGarnishmentId = garnishmentDto.getEorEmployeeGarnishmentId();
							}
						}
						
						if (garnishmentDto == null || !eorEmployeeId.equals(garnishmentDto.getEorEmployeeId()) 
								|| (eorEmployeeId.equals(garnishmentDto.getEorEmployeeId()) && prevGarnishmentTypeId != garnishmentDto.getGarnishmentTypeId())) {
							prevGarnishmentAmount = BigDecimal.ZERO;
							// Check for remaining garnishment
							if (prevGarnishmentTypeId == 5 && totalRemainingSupportGarnishment.compareTo(BigDecimal.ZERO) > 0) {
								
								if (totalRemainingSupportGarnishment.add(totalSupportGarnishment).compareTo(totalMaxSupportGarnishment) > 0) {
									totalRemainingSupportGarnishment = totalMaxSupportGarnishment.subtract(totalSupportGarnishment);
								}
								// Support -- Commented As per comment on #3252 - 2017-10-11 20:37 by Sara
								// Iterate calculated garnishment and reassign garnishment amount
								/*for (GtnPsDeductionDto employeeGarnishment : employeeGarnishments) { 
									if (employeeGarnishment.getGarnishmentTypeId() == prevGarnishmentTypeId											
											&& eorEmployeeId.equals(employeeGarnishment.getEorEmployeeId())
											&& employeeGarnishment.getRemainingAmount().compareTo(BigDecimal.ZERO) > 0) {
										
										if (totalRemainingSupportGarnishment.compareTo(employeeGarnishment.getRemainingAmount()) >= 0) {
											// add remaining garnishment 
											employeeGarnishment.setDeductionAmount(employeeGarnishment.getDeductionAmount().add(employeeGarnishment.getRemainingAmount()));
											totalRemainingSupportGarnishment = totalRemainingSupportGarnishment.subtract(employeeGarnishment.getRemainingAmount());
											employeeGarnishment.setRemainingAmount(BigDecimal.ZERO);
										} else {
											// Partial
											employeeGarnishment.setDeductionAmount(employeeGarnishment.getDeductionAmount().add(totalRemainingSupportGarnishment));
											employeeGarnishment.setRemainingAmount(employeeGarnishment.getRemainingAmount().subtract(totalRemainingSupportGarnishment));
											totalRemainingSupportGarnishment = BigDecimal.ZERO;
											break;
										}
									}
								}*/
							} else if (prevGarnishmentTypeId == 4 && totalRemainingStateGarnishment.compareTo(BigDecimal.ZERO) > 0) {
								// State
							} else if (prevGarnishmentTypeId == 3 && totalRemainingOtherGarnishment.compareTo(BigDecimal.ZERO) > 0) {
								// Other
							}							
						}
						
						
						if (garnishmentDto == null) {
							break;
						}
					}
					prevGarnishmentAmount = BigDecimal.ZERO;
				}
			}
			
			
			if (employeeGarnishments != null && !employeeGarnishments.isEmpty()) {
				// insert garnishments and update ps_paysheet and ps_payment
				gtnService.processGarnishments(invoiceGroupId, employeeGarnishments);
			}
			
			if (employeeGarnishmentCredits != null && !employeeGarnishmentCredits.isEmpty()) {
				// insert garnishments credits and update ps_paysheet and ps_payment
				gtnService.processGarnishmentCredits(invoiceGroupId, employeeGarnishmentCredits); //cant be done in single call done previously
			}
			logger.info("processEmployeeGarnishments - completed");
			return true;
			
		} catch (Exception e) {
			logger.error(e.getLocalizedMessage());
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			gtnCalculationService.saveInvoiceMessage(invoiceGroupId, "GTN-TAX", ApplicationConstants.ERROR,  updateUser, "Error while processing garnishment for invoice group id " + invoiceGroupId);
		}
		
		logger.info("processEmployeeGarnishments - errored");
		return false;
	}
}
