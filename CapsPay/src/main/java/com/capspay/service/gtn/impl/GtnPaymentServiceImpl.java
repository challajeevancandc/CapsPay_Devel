package com.capspay.service.gtn.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static com.capspay.utils.GtnConstants.ADJUSTMENT_TYPE_VOID;
import static com.capspay.utils.GtnConstants.ADJUSTMENT_TYPE_WRONG_EMPLOYEE;
import static com.capspay.utils.GtnConstants.FLAT_CALCULATION;
import static com.capspay.utils.GtnConstants.PAYMENT_TYPE_CHECK;
import static com.capspay.utils.GtnConstants.PAYMENT_TYPE_DD;
import static com.capspay.utils.GtnConstants.VOID_TYPE_CHECK_CASHED;
import static com.capspay.utils.GtnConstants.VOID_TYPE_CHECK_CASHED_W;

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

import com.capspay.dao.common.CommonDao;
import com.capspay.dto.batch.TimecardDeductionDto;
import com.capspay.dto.eor.EorEmployeeDeductionDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.gtn.GtnEmployeePaymentDto;
import com.capspay.dto.gtn.GtnPaymentDto;
import com.capspay.dto.gtn.GtnPaymentTaxDto;
import com.capspay.dto.gtn.GtnReissuePaymentDto;
import com.capspay.model.eor.BillingDeduction;
import com.capspay.service.eor.EorEmployeeService;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.service.gtn.GtnPaymentService;
import com.capspay.service.gtn.GtnService;
import com.capspay.service.timecard.DeductionService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.DateUtil;

@Service
@Transactional
public class GtnPaymentServiceImpl implements GtnPaymentService {
	
	private static final Logger logger = LoggerFactory.getLogger(GtnPaymentServiceImpl.class);

	@Autowired
	GtnCalculationService gtnCalculationService;
	
	@Autowired
	GtnService gtnService;
	
	@Autowired
	DeductionService deductionService;
	
	@Autowired
	EorEmployeeService eorEmployeeService;
	
	@Autowired
	CommonDao commonDao;
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW) 
	public boolean processEmployeePayments(Long invoiceGroupId, Integer updateUser, int isFinalized, PreInvoiceAuditDto invGrpDetails) throws Exception {
		logger.info("processEmployeePayments - Started");
		gtnService.saveInvoiceLog(invoiceGroupId, updateUser, "ProcessPayment", invGrpDetails);
		List<GtnPaymentDto> paymentList = gtnCalculationService.getPaymentList(invoiceGroupId);
		
		if (paymentList != null && !paymentList.isEmpty()) {
			BigDecimal expenseNet = BigDecimal.ZERO;;
			BigDecimal totalExpenseAmount = BigDecimal.ZERO;
			
			Iterator<GtnPaymentDto> paymentListIterator = paymentList.iterator();
			
			GtnPaymentDto paymentData = paymentListIterator.next();
			
			int prevIsPayExpenseSepCheck = 0;
			int prevIsVoidCheck = 0;
			long prevPaySheetId = 0;
			
			int prevIsAdjustment = 0;
			long prevTimecardHeaderId = 0;
			long prevNetZeroTimecardHeaderId = 0;
			
			String prevAdjustmentType = null;
			String prevVoidType = null;
			int prevIsNetReturned = 0;
			int isReduceFwtToAvoidRecoup = 0;
			int isReduceSwtToAvoidRecoup = 0;
			int prevIsTaxable;
			
			int prevEorEmployeeId = 0;
			String prevName = null;
			String prevSsn = null;
			
			BigDecimal netZeroDeduction = BigDecimal.ZERO;
			BigDecimal savedVoidedReturnedNet = BigDecimal.ZERO;
			BigDecimal savedCashedNet = BigDecimal.ZERO;
			
			boolean isBillableDeduction  = false;
			Integer deductionTypeId = 1;
			int prevEmployeeTypeId = 0;
			BigDecimal prevEmployeeNet = BigDecimal.ZERO;
			Integer isTaxOverride = 0;
			Integer isNetCheck = 0;
			
			while (paymentData != null) {
				
				String tk1 = EMPTY_STRING;
				String tk2 = EMPTY_STRING;
				String tk3 = EMPTY_STRING;
				String tk4 = EMPTY_STRING;
				String tk5 = EMPTY_STRING;
				String tk6 = EMPTY_STRING;
				String tk7 = EMPTY_STRING;
				String tk8 = EMPTY_STRING;
				String tk9 = EMPTY_STRING;
				String tk10 = EMPTY_STRING;
				
				
				if (prevPaySheetId != paymentData.getPaySheetId()) {
					expenseNet = BigDecimal.ZERO;;
					totalExpenseAmount = BigDecimal.ZERO;
				}
				
				if (paymentData.getEorEmployeeId() > 0) {
					if (!paymentData.getSsn().equals(prevSsn)) {
						savedCashedNet = BigDecimal.ZERO;
					}
					
					prevEorEmployeeId = paymentData.getEorEmployeeId();
					prevSsn = paymentData.getSsn();
					prevName = paymentData.getEmployeeName();
					
				}
				
				
				prevPaySheetId = paymentData.getPaySheetId();
            	prevIsPayExpenseSepCheck = paymentData.getIsPayExpenseSepCheck();
            	prevIsVoidCheck = paymentData.getIsVoidCheck();
				
				
            	if (paymentData.getRowType() == 1) {
            		prevIsAdjustment = paymentData.getIsAdjustment();
                	prevTimecardHeaderId = paymentData.getTimecardHeaderId();
                	prevAdjustmentType = paymentData.getAdjustmentType();
                	prevVoidType = paymentData.getVoidType();
                	prevIsNetReturned = paymentData.getIsNetReturned();
            		isReduceFwtToAvoidRecoup = paymentData.getIsReduceFwtToAvoidRecoup();
            		isReduceSwtToAvoidRecoup = paymentData.getIsReduceSwtToAvoidRecoup();
            	}
            	
            	prevIsTaxable = paymentData.getIsTaxable();
            	
            	BigDecimal net = BigDecimal.ZERO;
            	BigDecimal row1Net = BigDecimal.ZERO;
            	BigDecimal voidedReturnedNet = BigDecimal.ZERO;
            	BigDecimal deductions = BigDecimal.ZERO;
            	BigDecimal totalFwt = BigDecimal.ZERO;
            	BigDecimal totalSwt = BigDecimal.ZERO;
            	BigDecimal employeeTaxes = BigDecimal.ZERO;
            	boolean zeroNetDeduction = false;
            	boolean isCreateRecoupForExcessAmount = false;
            	
            	List<GtnPaymentTaxDto> sitTaxIdList = new ArrayList<GtnPaymentTaxDto>();
            	List<GtnPaymentTaxDto> fitTaxIdList = new ArrayList<GtnPaymentTaxDto>();
            	
				if (paymentData.getIsTaxable() == 0 && paymentData.getIsPayExpenseSepCheck() == 1
						&& paymentData.getRowType() == 1 && paymentData.getIsAllowSeparatePayCheck() == 1) {
            		// Separate check amount
					

					if (paymentListIterator.hasNext()) {
						
						prevPaySheetId = paymentData.getPaySheetId();
                    	prevIsPayExpenseSepCheck = paymentData.getIsPayExpenseSepCheck();
                    	prevIsVoidCheck = paymentData.getIsVoidCheck();
                    	prevIsAdjustment = paymentData.getIsAdjustment();
                    	prevIsTaxable = paymentData.getIsTaxable();
                    	
						paymentData = paymentListIterator.next();
					} else {
						paymentData = null;
					}
					
					expenseNet = expenseNet.add(net);
					totalExpenseAmount = totalExpenseAmount.add(net);
					
            	} else {
            		// Iterate through gross amount, deductions, taxes and calculte net amount
            		List<GtnPaymentTaxDto> modifiedTaxList = new ArrayList<GtnPaymentTaxDto>();
            		prevEmployeeTypeId = paymentData.getEmployeeTypeId();
            		boolean isOffsetCreatedForCorp = false;
            		boolean isOffsetCreatedForW2 = false;
					while (paymentData != null && paymentData.getPaySheetId() == prevPaySheetId
							&& (paymentData.getIsTaxable() == prevIsTaxable || paymentData.getIsPayExpenseSepCheck() == 0 || paymentData.getRowType() != 1 || paymentData.getIsAllowSeparatePayCheck() == 0)) {
						
						if (paymentData.getRowType() == 1) {
							// Gross wages
							prevEorEmployeeId = paymentData.getEorEmployeeId();
            				prevSsn = paymentData.getSsn();
            				prevName = paymentData.getEmployeeName();
                        	prevTimecardHeaderId = paymentData.getTimecardHeaderId();
                        	prevIsVoidCheck = paymentData.getIsVoidCheck();
                        	prevIsNetReturned = paymentData.getIsNetReturned();
	                    	prevIsAdjustment = paymentData.getIsAdjustment();
	                    	prevAdjustmentType = paymentData.getAdjustmentType();
	                    	prevVoidType = paymentData.getVoidType();
            				row1Net = paymentData.getEmployeeGross();
            				net = net.add(row1Net);
            				isReduceFwtToAvoidRecoup = paymentData.getIsReduceFwtToAvoidRecoup();
            				isReduceSwtToAvoidRecoup = paymentData.getIsReduceSwtToAvoidRecoup();
            				isTaxOverride = paymentData.getIsTaxOverride();
            				// Zero net pay
            				prevNetZeroTimecardHeaderId = paymentData.getTimecardHeaderId();
            				
            				
							
						} else if (paymentData.getRowType() == 2) {
							// Taxes
							net = net.subtract(paymentData.getEmployeeTaxes());
							employeeTaxes = employeeTaxes.add(paymentData.getEmployeeTaxes());
							isNetCheck = isTaxOverride == 0 ? isTaxOverride : net.compareTo(BigDecimal.ZERO) > 0 ? 0 : 1;
						} else if (paymentData.getRowType() == 3) {
							// Garnishments & MTFs
							net = net.subtract(paymentData.getEmployeeGarnishmentMtf());
							
						} else if (paymentData.getRowType() == 4) {
							// Deductions
							
							if (paymentData.getIsZeroNet() == 0) {
								// Regular deductions
								net = net.subtract(paymentData.getEmployeeDeductions());
								deductions = deductions.add(paymentData.getEmployeeDeductions());
										
							} else if(paymentData.getIsZeroNet() == 1 &&  isNetCheck == 0){
								// Zero net deductions
								zeroNetDeduction = true;
								prevNetZeroTimecardHeaderId = paymentData.getTimecardHeaderId();
								netZeroDeduction = net;
								deductions = deductions.add(net);
								
								net = BigDecimal.ZERO;
								
								if (paymentData.getIsBillableDeduction() == 1) {
									isBillableDeduction = true;
									deductionTypeId = paymentData.getDeductionTypeId();
									
									tk1 = paymentData.getTk1();
									tk2 = paymentData.getTk2();
									tk3 = paymentData.getTk3();
									tk4 = paymentData.getTk4();
									tk5 = paymentData.getTk5();
									tk6 = paymentData.getTk6();
									tk7 = paymentData.getTk7();
									tk8 = paymentData.getTk8();
									tk9 = paymentData.getTk9();
									tk10 = paymentData.getTk10();
									
								} else {
									isBillableDeduction = false;
									
									tk1 = EMPTY_STRING;
									tk2 = EMPTY_STRING;
									tk3 = EMPTY_STRING;
									tk4 = EMPTY_STRING;
									tk5 = EMPTY_STRING;
									tk6 = EMPTY_STRING;
									tk7 = EMPTY_STRING;
									tk8 = EMPTY_STRING;
									tk9 = EMPTY_STRING;
									tk10 = EMPTY_STRING;
								}
								
							}
						} else if (paymentData.getRowType() == 99) {
							// Voided Net
							if (prevEorEmployeeId != paymentData.getEorEmployeeId() || prevAdjustmentType.equalsIgnoreCase(ADJUSTMENT_TYPE_WRONG_EMPLOYEE)) {
								// Moving across EOR Employees
								voidedReturnedNet = voidedReturnedNet.add(paymentData.getEmployeeVoidedNet());
							} else if (paymentData.getEmployeeVoidedNet().compareTo(BigDecimal.ZERO) < 0 && isNetCheck == 0) {
								net = net.subtract(paymentData.getEmployeeVoidedNet());
							}
						} else if (paymentData.getRowType() == 5) {
							// FWT Only
							totalFwt = totalFwt.add(paymentData.getEmployeeTaxes());
							
							GtnPaymentTaxDto fitTaxId = new GtnPaymentTaxDto();
							
							fitTaxId.setTaxId(paymentData.getPsEorTaxId());
							fitTaxId.setAmount(paymentData.getEmployeeTaxes());
							
							fitTaxIdList.add(fitTaxId);
							
						} else if (paymentData.getRowType() == 6) {
							// FWT Only
							
							totalSwt = totalSwt.add(paymentData.getEmployeeTaxes());
							
							GtnPaymentTaxDto sitTax = new GtnPaymentTaxDto();
							
							sitTax.setTaxId(paymentData.getPsEorTaxId());
							sitTax.setAmount(paymentData.getEmployeeTaxes());
							
							sitTaxIdList.add(sitTax);
							
						}
						
						if ((paymentData.getEmployeeGross().compareTo(BigDecimal.ZERO) > 0 && paymentData.getEmployeeTypeId() == 1) 
								|| (paymentData.getEmployeeGross().compareTo(BigDecimal.ZERO) < 0 && paymentData.getEmployeeTypeId() == 2)) {
							//Only for Corp- W2
							isCreateRecoupForExcessAmount = true;
						}
						
						// move to next record
						if (paymentListIterator.hasNext()) {
							
							prevPaySheetId = paymentData.getPaySheetId();
	                    	prevIsPayExpenseSepCheck = paymentData.getIsPayExpenseSepCheck();
	                    	prevIsTaxable = paymentData.getIsTaxable();
	                    	
							paymentData = paymentListIterator.next();
						} else {
							paymentData = null;
						}
            		}
            		
					
					// Wrong employee (W2-Corp or Corp-W2
					if (voidedReturnedNet.compareTo(BigDecimal.ZERO) != 0) {
						if (ADJUSTMENT_TYPE_WRONG_EMPLOYEE.equalsIgnoreCase(prevAdjustmentType) && VOID_TYPE_CHECK_CASHED_W.equalsIgnoreCase(prevVoidType) && prevIsVoidCheck == 1) {
							// Defer recoup to Target EOR Employee 
            				savedVoidedReturnedNet = voidedReturnedNet;
						}
					} else if (ADJUSTMENT_TYPE_WRONG_EMPLOYEE.equalsIgnoreCase(prevAdjustmentType) && VOID_TYPE_CHECK_CASHED_W.equalsIgnoreCase(prevVoidType)
							&& prevIsVoidCheck == 0 && savedVoidedReturnedNet.compareTo(BigDecimal.ZERO) != 0) {
						// Put Offset on Target EOR Employee
            			net = net.subtract(savedVoidedReturnedNet);
        				savedVoidedReturnedNet = BigDecimal.ZERO;
        				
        				boolean isSuccess = insertOffsettingDeductions(invoiceGroupId, prevSsn, prevName, prevTimecardHeaderId, savedCashedNet,
								"System Generated 1-Time Offsetting Deduction for previously Cashed amount for Invoice Group - " + invoiceGroupId, updateUser);
        				
        				if (!isSuccess) {
        					gtnCalculationService.saveInvoiceMessage(invoiceGroupId, "GTN-PAYMNT", ApplicationConstants.ERROR, updateUser, 
            						"Employee - " + prevName + " SSN " + prevSsn + " - Failed to create 1-Time Offsetting Deduction for Invoice Group " + invoiceGroupId);	
        					return false;
        				}
        				
					}
					
					if (net.compareTo(BigDecimal.ZERO) < 0) { //satisfying multiple conditions possible ?
						
						if (ADJUSTMENT_TYPE_WRONG_EMPLOYEE.equalsIgnoreCase(prevAdjustmentType) && VOID_TYPE_CHECK_CASHED.equalsIgnoreCase(prevVoidType) && prevIsVoidCheck == 0) {
							savedCashedNet = net;
            				net = BigDecimal.ZERO;
            				
            				if (prevEmployeeTypeId == 2) {
            					isOffsetCreatedForCorp = true;
            				} else if (prevEmployeeTypeId == 1) {
            					isOffsetCreatedForW2 = true;
            				}
            				
            				boolean isSuccess = insertOffsettingDeductions(invoiceGroupId, prevSsn, prevName, prevTimecardHeaderId, savedCashedNet,
									"System Generated 1-Time Offsetting Deduction for previously Cashed amount for Invoice Group - " + invoiceGroupId, updateUser);
            				if (!isSuccess) {
            					gtnCalculationService.saveInvoiceMessage(invoiceGroupId, "GTN-PAYMNT", ApplicationConstants.ERROR, updateUser, 
                						"Employee - " + prevName + " SSN " + prevSsn + " - Failed to create 1-Time Offsetting Deduction for Invoice Group " + invoiceGroupId);	
            					return false;
            				}
            				
						} else if (prevIsNetReturned == 1) {
							savedCashedNet = net;
            				net = BigDecimal.ZERO;
							// Add deduction for previously cashed amount
            				
							boolean isSuccess = insertOffsettingDeductions(invoiceGroupId, prevSsn, prevName, prevTimecardHeaderId, savedCashedNet,
									"System Generated 1-Time Offsetting Deduction for previously Cashed /Returned amount for Invoice Group - " + invoiceGroupId, updateUser);
            				
            				if (!isSuccess) {
            					gtnCalculationService.saveInvoiceMessage(invoiceGroupId, "GTN-PAYMNT", ApplicationConstants.ERROR, updateUser, 
                						"Employee - " + prevName + " SSN " + prevSsn + " - Failed to create 1-Time Offsetting Deduction for Invoice Group " + invoiceGroupId);	
            					return false;
            				}
						}
					} else if (savedCashedNet.compareTo(BigDecimal.ZERO) < 0 && prevIsNetReturned == 0) {
						//Add deduction for previously cashed amount
						boolean isSuccess = insertOffsettingDeductions(invoiceGroupId, prevSsn, prevName, prevTimecardHeaderId, savedCashedNet.abs(),
								"System Generated 1-Time Offsetting Deduction for previously Cashed amount for Invoice Group - " + invoiceGroupId, updateUser);
						isOffsetCreatedForW2 = true;
						if (isSuccess) {
            				//Reduce Net by previously Cashed amount
            				net = net.add(savedCashedNet);
            			} else {
            				gtnCalculationService.saveInvoiceMessage(invoiceGroupId, "GTN-PAYMNT", ApplicationConstants.ERROR, updateUser, 
            						"Employee - " + prevName + " SSN " + prevSsn + " - Failed to create 1-Time Offsetting Deduction for Invoice Group " + invoiceGroupId);	
            				return false;
            			}
					}
					
					if (ADJUSTMENT_TYPE_WRONG_EMPLOYEE.equalsIgnoreCase(prevAdjustmentType) && VOID_TYPE_CHECK_CASHED.equalsIgnoreCase(prevVoidType) && prevIsVoidCheck == 0 
							&& (net.compareTo(BigDecimal.ZERO) != 0 || savedCashedNet.compareTo(net) < 0) && prevIsNetReturned == 0) {
						//Only for Corp- W2
						if (isCreateRecoupForExcessAmount && prevEmployeeTypeId == 2) {
							BigDecimal recoupAmount = BigDecimal.ZERO;
							BigDecimal offsetAmount = BigDecimal.ZERO;
							
							if (net.compareTo(BigDecimal.ZERO) != 0) {
								recoupAmount = prevEmployeeNet.abs().subtract(net.abs());
								offsetAmount = net.abs();
							} else {
								recoupAmount = prevEmployeeNet.abs().subtract(savedCashedNet.abs());
								offsetAmount = savedCashedNet.abs();
							}
							
							boolean isRecoupCreated = insertRecoupAndOffsettingDeductions(invoiceGroupId, prevEorEmployeeId, prevSsn, prevName, prevTimecardHeaderId, recoupAmount.abs(), offsetAmount, updateUser, false, isOffsetCreatedForCorp);
							net = BigDecimal.ZERO;
							if (isRecoupCreated) {
								gtnCalculationService.saveInvoiceMessage(invoiceGroupId, "GTN-PAYMNT", ApplicationConstants.WARNING, updateUser, 
	    								"Employee - " + prevName + " SSN " + prevSsn + " - Recoup Deduction will be created for Invoice Group " + invoiceGroupId);
							} else {
								gtnCalculationService.saveInvoiceMessage(invoiceGroupId, "GTN-PAYMNT", ApplicationConstants.ERROR, updateUser, 
	    								"Employee - " + prevName + " SSN " + prevSsn + " - Failed to create Recoup Deduction for Invoice Group " + invoiceGroupId);
								return false;
							}
						} else if (prevEmployeeTypeId == 1 && !isOffsetCreatedForW2 && net.compareTo(BigDecimal.ZERO) != 0) {
							// Create Offset for W2
							prevEmployeeNet = net;
            				net = BigDecimal.ZERO;
							boolean isSuccess = insertOffsettingDeductions(invoiceGroupId, prevSsn, prevName, prevTimecardHeaderId, prevEmployeeNet,
									"System Generated 1-Time Offsetting Deduction for previously Cashed amount for Invoice Group - " + invoiceGroupId, updateUser);
							
							if (!isSuccess) {
            					gtnCalculationService.saveInvoiceMessage(invoiceGroupId, "GTN-PAYMNT", ApplicationConstants.ERROR, updateUser, 
                						"Employee - " + prevName + " SSN " + prevSsn + " - Failed to create 1-Time Offsetting Deduction for Invoice Group " + invoiceGroupId);	
            					return false;
            				}
						}
					}
					
					BigDecimal offsetToFwt = BigDecimal.ZERO;	
        			BigDecimal offsetToSwt = BigDecimal.ZERO;
        			
        			if (net.compareTo(BigDecimal.ZERO) < 0 && !ADJUSTMENT_TYPE_VOID.equalsIgnoreCase(prevVoidType) && prevIsVoidCheck == 0 && prevIsNetReturned == 0) {
        				// Reduce FWT & SWT
        				if (totalFwt.compareTo(BigDecimal.ZERO) > 0 && isReduceFwtToAvoidRecoup == 1 && isTaxOverride == 0
        						&& (totalFwt.compareTo(net.abs()) >= 0 || (isReduceSwtToAvoidRecoup == 1 && totalFwt.add(totalSwt).compareTo(net.abs()) >= 0)))  {
        					
        					for (GtnPaymentTaxDto fitTaxId : fitTaxIdList) {
        						BigDecimal originalAmount = fitTaxId.getAmount();
            					BigDecimal newAmount = BigDecimal.ZERO;
            					
            					if (net.abs().compareTo(fitTaxId.getAmount()) > 0) {
            						newAmount = BigDecimal.ZERO;
            						net = net.subtract(fitTaxId.getAmount().multiply(new BigDecimal(-1)));
            					} else {
            						newAmount = fitTaxId.getAmount().subtract(net.abs());
            						net = BigDecimal.ZERO;
            					}
            					
            					fitTaxId.setAmount(newAmount);
            					modifiedTaxList.add(fitTaxId);
            					offsetToFwt = offsetToFwt.add(originalAmount).subtract(newAmount);
            					
            					if (net.compareTo(BigDecimal.ZERO) == 0) {
            						break;
            					}
        					}
        					
        					// update PS_EOR_TAX FIT AMOUNT
        					gtnCalculationService.saveInvoiceMessage(invoiceGroupId, "GTN-PAYMNT", ApplicationConstants.WARNING, updateUser, 
            						"Employee - " + prevName + " SSN " + prevSsn + "  -  FWT reduced by " + offsetToFwt + (net.compareTo(BigDecimal.ZERO) < 0 ? " to reduce the" : " to avoid creating a") 
            												+ "  recoup deduction for Invoice Group " + invoiceGroupId);	
        				}
        				
        				if (net.compareTo(BigDecimal.ZERO) < 0 && totalSwt.compareTo(BigDecimal.ZERO) > 0 
        						&& isReduceSwtToAvoidRecoup == 1 && totalSwt.compareTo(net.abs()) > 0 && isTaxOverride == 0) {
        					
        					for (GtnPaymentTaxDto sitTax : sitTaxIdList) {
        						BigDecimal originalAmount = sitTax.getAmount();
            					BigDecimal newAmount = BigDecimal.ZERO;
            					
            					if (net.abs().compareTo(sitTax.getAmount()) > 0) {
            						newAmount = BigDecimal.ZERO;
            						net = net.subtract(sitTax.getAmount().multiply(new BigDecimal(-1)));
            					} else {
            						newAmount = sitTax.getAmount().subtract(net.abs());
            						net = BigDecimal.ZERO;
            					}
            					
            					offsetToSwt = offsetToSwt.add(originalAmount).subtract(newAmount);
            					
            					sitTax.setAmount(newAmount);
            					modifiedTaxList.add(sitTax);
            					
            					if (net.compareTo(BigDecimal.ZERO) == 0) {
            						break;
            					}
							}
        					
        					gtnCalculationService.saveInvoiceMessage(invoiceGroupId, "GTN-PAYMNT", ApplicationConstants.WARNING, updateUser, 
            						"Employee - " + prevName + " SSN " + prevSsn + "  -  SWT reduced by " + offsetToSwt + (net.compareTo(BigDecimal.ZERO) < 0 ? " to reduce the" : " to avoid creating a") 
            												+ "  recoup deduction for Invoice Group " + invoiceGroupId);
        				}
        				
        				
        				if (prevIsAdjustment == 1) {
        					// Only try auto recoup where there are no Deductions and it's an Adjustment
        					
        					if (net.compareTo(BigDecimal.ZERO) < 0 && deductions.compareTo(net.abs()) < 0 
        							&& !ADJUSTMENT_TYPE_VOID.equalsIgnoreCase(prevVoidType) && prevIsVoidCheck == 0 && prevIsNetReturned == 0) {
        						// If still less than zero create "Re-coup" Deduction
        						
        						boolean isRecoupCreated = insertRecoupAndOffsettingDeductions(invoiceGroupId, prevEorEmployeeId, prevSsn, prevName, prevTimecardHeaderId, net.abs(), BigDecimal.ZERO, updateUser, true, false);
        						
        						if (isRecoupCreated) {
        							net = BigDecimal.ZERO;
        							gtnCalculationService.saveInvoiceMessage(invoiceGroupId, "GTN-PAYMNT", ApplicationConstants.WARNING, updateUser, 
            								"Employee - " + prevName + " SSN " + prevSsn + " - Recoup Deduction will be created for Invoice Group " + invoiceGroupId);
        						} else {
        							gtnCalculationService.saveInvoiceMessage(invoiceGroupId, "GTN-PAYMNT", ApplicationConstants.ERROR, updateUser, 
            								"Employee - " + prevName + " SSN " + prevSsn + " - Failed to create Recoup Deduction for Invoice Group " + invoiceGroupId);
        							return false;
        						}
        						
        						
        					} else if (net.compareTo(BigDecimal.ZERO) < 0 && !ADJUSTMENT_TYPE_VOID.equalsIgnoreCase(prevVoidType) && prevIsVoidCheck == 0 && prevIsNetReturned == 0) {
        						String errMsg = isTaxOverride == 1 ? "reduce Deduction(s)/Tax Override(s) for Invoice Group" : "reduce Deduction(s) for Invoice Group";
    							gtnCalculationService.saveInvoiceMessage(invoiceGroupId, "GTN-PAYMNT", ApplicationConstants.ERROR, updateUser, 
        								"Employee - " + prevName + " SSN " + prevSsn.replace(prevSsn.substring(0, 5), "XXX-XX-") + " - Insufficient Funds (" + net.abs().setScale(2,  RoundingMode.HALF_UP) + "), "+errMsg+" " + invoiceGroupId);
    							// Update Pay Sheet with Net
    	        				updatePaySheetNet(prevPaySheetId, net, updateUser);
    							return false;
        					}
        				} else if (net.compareTo(BigDecimal.ZERO) < 0) {
    						String errMsg = isTaxOverride == 1 ? "reduce Deduction(s)/Tax Override(s) for Invoice Group" : "reduce Deduction(s) for Invoice Group";
							gtnCalculationService.saveInvoiceMessage(invoiceGroupId, "GTN-PAYMNT", ApplicationConstants.ERROR, updateUser, 
    								"Employee - " + prevName + " SSN " + prevSsn.replace(prevSsn.substring(0, 5), "XXX-XX-") + " - Insufficient Funds (" + net.abs().setScale(2,  RoundingMode.HALF_UP) + "), "+errMsg+" " + invoiceGroupId);
							// Update Pay Sheet with Net
	        				updatePaySheetNet(prevPaySheetId, net, updateUser);
        					return false;
        				}
        				
        			} else if (zeroNetDeduction) {
        				// Normal check amount
						BigDecimal deductionAmount = totalExpenseAmount.add(netZeroDeduction).add(net);
						
						updatePaySheetZeroNetDeduction(invoiceGroupId, prevPaySheetId, prevName, prevSsn,
								deductionTypeId, prevNetZeroTimecardHeaderId, deductionAmount, isBillableDeduction, tk1,
								tk2, tk3, tk4, tk5, tk6, tk7, tk8, tk9, tk10, updateUser);
						
						// Update Zero-Net Deductions
						updatePaySheetNet(prevPaySheetId, BigDecimal.ZERO, updateUser);
	
						net = BigDecimal.ZERO;
						// update ps_payment table for zero net check.
						zeroNetDeduction = false;
        			}
        			
        			
        			if (prevIsAdjustment == 1 && ADJUSTMENT_TYPE_WRONG_EMPLOYEE.equalsIgnoreCase(prevAdjustmentType) && row1Net.compareTo(BigDecimal.ZERO) < 0) {
        				// skip update for negative pay-sheet of wrong-employee pair
        			} else {
        				// Update Pay Sheet with Net
        				updatePaySheetNet(prevPaySheetId, expenseNet.add(net), updateUser);
        			}
        			
        			if (net.compareTo(BigDecimal.ZERO) > 0 || (net.compareTo(BigDecimal.ZERO) == 0 && prevIsVoidCheck ==0)) {
        				// Insert Calculated Payment
        				checkForPayments(invoiceGroupId, prevEorEmployeeId, prevSsn, prevName, prevPaySheetId, prevIsPayExpenseSepCheck, net, updateUser, isFinalized);
        			} else if (net.compareTo(BigDecimal.ZERO) < 0 && !ADJUSTMENT_TYPE_VOID.equalsIgnoreCase(prevVoidType) && prevIsVoidCheck == 0 && prevIsNetReturned == 0) {
        				String errMsg = isTaxOverride == 1 ? "reduce Deduction(s)/Tax Override(s) for Invoice Group" : "reduce Deduction(s) for Invoice Group";
						gtnCalculationService.saveInvoiceMessage(invoiceGroupId, "GTN-PAYMNT", ApplicationConstants.ERROR, updateUser, 
								"Employee - " + prevName + " SSN " + prevSsn.replace(prevSsn.substring(0, 5), "XXX-XX-") + " - Insufficient Funds (" + net.abs().setScale(2,  RoundingMode.HALF_UP) + "), "+errMsg+" " + invoiceGroupId);
        				
        				return false;
        			} else if (net.compareTo(BigDecimal.ZERO) < 0 && isTaxOverride == 1) {
        				String errMsg = isTaxOverride == 1 ? "reduce Deduction(s)/Tax Override(s) for Invoice Group" : "reduce Deduction(s) for Invoice Group";
						gtnCalculationService.saveInvoiceMessage(invoiceGroupId, "GTN-PAYMNT", ApplicationConstants.ERROR, updateUser, 
								"Employee - " + prevName + " SSN " + prevSsn.replace(prevSsn.substring(0, 5), "XXX-XX-") + " - Insufficient Funds (" + net.abs().setScale(2,  RoundingMode.HALF_UP) + "), "+errMsg+" " + invoiceGroupId);
        				
        				return false;
        			}
        			
        			// SAVE PS_EOR_TAX Tables (FIT & SIT) 
        			if (modifiedTaxList != null && !modifiedTaxList.isEmpty()) {
        				gtnService.updatePsEorTaxes(modifiedTaxList);   //can be done here at final.
        			}
        			
            	}
			}
		}
		logger.info("processEmployeePayments - Completed");
		return true;
	}
	
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW) 
	public boolean processReissuePayments(Long invoiceGroupId, Integer updateUser, int isFinalized) throws Exception {
		logger.info("processReissuePayments - started");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "Studio", "New Token Creation", updateUser.toString());
		List<GtnReissuePaymentDto> reissuePayments = gtnCalculationService.getReissueEmployeeDetails(invoiceGroupId);
		
		// checkpayments method out of for loop
		
		// Take latest information from eor employee
		try {
		if (reissuePayments != null && !reissuePayments.isEmpty()) {
			for (GtnReissuePaymentDto gtnReissuePaymentDto : reissuePayments) {
				checkForPayments(invoiceGroupId, gtnReissuePaymentDto.getEorEmployeeId(), gtnReissuePaymentDto.getSsn(),
						gtnReissuePaymentDto.getEmployeeName(), gtnReissuePaymentDto.getPaySheetId(),
						gtnReissuePaymentDto.getIsPayExpenseSepCheck(), gtnReissuePaymentDto.getTotalNet(), updateUser, isFinalized);
			}
		}
		//logger.info("processReissuePayments - Completed");
		commonDao.saveAPILog(methodName, "GTN", "Completed", updateUser.toString());
		}catch(Exception e){
			commonDao.saveAPILog(methodName, "GTN", "Exception Message"+e.getStackTrace(), updateUser.toString());
			throw e;
		}
		return true;
	}
	
	
	private void updatePaySheetNet(final Long paySheetId, BigDecimal netAmount, int updateUser) throws Exception {
		gtnService.updatePaySheetNet(paySheetId, netAmount, updateUser);
	}
	
	private void checkForPayments(final Long invoiceGroupId, final Integer eorEmployeeId, 
			final String ssn, final String employeeName, final Long paySheetId, int isPayExpenseSepCheck, BigDecimal totalNet, int updateUser, int isFinalized) throws Exception {
		logger.info("checkForPayments - Started");
		
		int paymentNumber = 1;
		List<GtnEmployeePaymentDto> employeeCheckInfo = new ArrayList<GtnEmployeePaymentDto>();
		
		if (totalNet.compareTo(BigDecimal.ZERO) == 0) { 
			employeeCheckInfo.add(GtnServiceHelper.saveToPaymentDto(paymentNumber, paySheetId, PAYMENT_TYPE_CHECK, BigDecimal.ZERO, BigDecimal.ZERO, 0, EMPTY_STRING, EMPTY_STRING, EMPTY_STRING, EMPTY_STRING, updateUser, isFinalized));
		} else {
			List<GtnEmployeePaymentDto> employeeBankAccounts = gtnCalculationService.getEorEmployeePaymentList(invoiceGroupId, eorEmployeeId);
			boolean liveCheckOnly = gtnCalculationService.getBatchLiveChecksOnlyStatus(invoiceGroupId); // move out of for loop
			BigDecimal net = totalNet;
			if (employeeBankAccounts != null && !employeeBankAccounts.isEmpty() && !liveCheckOnly) {
				// Eor employee has Payment set up 
				for (GtnEmployeePaymentDto gtnEmployeePaymentDto : employeeBankAccounts) {
					
					if (net.compareTo(BigDecimal.ZERO) > 0) {//redundant check
						
						if (gtnEmployeePaymentDto.getLimitAmount().compareTo(BigDecimal.ZERO) > 0 && net.compareTo(gtnEmployeePaymentDto.getLimitAmount()) >= 0) {
							employeeCheckInfo.add(GtnServiceHelper.saveToPaymentDto(paymentNumber++, paySheetId, PAYMENT_TYPE_DD, gtnEmployeePaymentDto.getLimitAmount(), gtnEmployeePaymentDto.getLimitAmount(), 
									isPayExpenseSepCheck, gtnEmployeePaymentDto.getBankName(), gtnEmployeePaymentDto.getBankRoute(), gtnEmployeePaymentDto.getAccountType(), gtnEmployeePaymentDto.getBankAccount(), updateUser, isFinalized));
							net = net.subtract(gtnEmployeePaymentDto.getLimitAmount());
						}else if (gtnEmployeePaymentDto.getPercentAmount().compareTo(0) > 0 && net.compareTo(BigDecimal.valueOf(gtnEmployeePaymentDto.getPercentAmount())) >= 0) {
								employeeCheckInfo.add(GtnServiceHelper.saveToPaymentDto(paymentNumber++, paySheetId, PAYMENT_TYPE_DD, BigDecimal.valueOf(gtnEmployeePaymentDto.getPercentAmount()).multiply(totalNet).divide(new BigDecimal(100)), BigDecimal.valueOf(gtnEmployeePaymentDto.getPercentAmount()).multiply(totalNet).divide(new BigDecimal(100)), 
										isPayExpenseSepCheck, gtnEmployeePaymentDto.getBankName(), gtnEmployeePaymentDto.getBankRoute(), gtnEmployeePaymentDto.getAccountType(), gtnEmployeePaymentDto.getBankAccount(), updateUser, isFinalized));
								net = net.subtract(BigDecimal.valueOf(gtnEmployeePaymentDto.getPercentAmount()).multiply(totalNet).divide(new BigDecimal(100)));
							}
						 else {
							employeeCheckInfo.add(GtnServiceHelper.saveToPaymentDto(paymentNumber++, paySheetId, PAYMENT_TYPE_DD, net, gtnEmployeePaymentDto.getLimitAmount(), 
									isPayExpenseSepCheck, gtnEmployeePaymentDto.getBankName(), gtnEmployeePaymentDto.getBankRoute(), gtnEmployeePaymentDto.getAccountType(), gtnEmployeePaymentDto.getBankAccount(), updateUser, isFinalized));
							net = BigDecimal.ZERO;
						}
						
					} else {
						break;
					}
				}
				if (net.compareTo(BigDecimal.ZERO) > 0) {
				 	// Insert any remaining amount or initial zero amount as a Check @ Work Week level
					employeeCheckInfo.add(GtnServiceHelper.saveToPaymentDto(paymentNumber, paySheetId, PAYMENT_TYPE_CHECK, net, BigDecimal.ZERO, 0, EMPTY_STRING, EMPTY_STRING, EMPTY_STRING, EMPTY_STRING, updateUser, isFinalized));
				}
			} else {
				// No payment set up. Let print live check
				employeeCheckInfo.add(GtnServiceHelper.saveToPaymentDto(paymentNumber, paySheetId, PAYMENT_TYPE_CHECK, net, BigDecimal.ZERO, 0, EMPTY_STRING, EMPTY_STRING, EMPTY_STRING, EMPTY_STRING, updateUser, isFinalized));
			}
		}
		
		if (!employeeCheckInfo.isEmpty()) {
			// Save All check information.
			gtnService.saveEmployeeCheck(employeeCheckInfo);
		}
		BigDecimal checkAmount = gtnCalculationService.getEorEmployeeCheckAmount(invoiceGroupId,eorEmployeeId,paySheetId);
		if (totalNet.compareTo(checkAmount) != 0) {
			BigDecimal diffAmount = totalNet.subtract(checkAmount);
			gtnCalculationService.updateEorEmployeeCheckAmount(invoiceGroupId,eorEmployeeId,diffAmount);
		}
		logger.info("checkForPayments - Completed");
	}

	
	private boolean insertOffsettingDeductions(final Long invoiceGroupId, final String ssn, final String employeeName, final Long timecardHeaderId, final BigDecimal recoupAmount, final String recoupeMessage, final Integer updateUser) {
		try {
			Integer deductionTypeId = 1139;
			
			TimecardDeductionDto tcd = new TimecardDeductionDto();
			tcd.setDeductionTypeId(deductionTypeId);
			tcd.setNote(recoupeMessage);
			tcd.setTimecardHeaderId(timecardHeaderId);
			tcd.setCreateDatetime(DateUtil.getFullDate());
			tcd.setAmount(recoupAmount);
			tcd.setAmountCalculatedOn(recoupAmount);
			tcd.setCalculateRate(recoupAmount);
			tcd.setAmountCalculatedOn(BigDecimal.ZERO);
			tcd.setCalculateBy(FLAT_CALCULATION);
			tcd.setCalculatedOn(FLAT_CALCULATION);
			tcd.setIsNotTaken(0);
			tcd.setIsOneTimeDeduction(1);
			tcd.setIsZeroNetCheck(0);
			tcd.setDeleted(0);
			tcd.setUpdateCount(0);
			tcd.setCreateDatetime(DateUtil.getFullDate());
			tcd.setUpdateDatetime(DateUtil.getFullDate());
			tcd.setUpdateUser(updateUser);
			
			deductionService.saveOrUpdateTimecardDeduction(tcd);
			
			gtnCalculationService.saveInvoiceMessage(invoiceGroupId, "GTN-PAYMNT", ApplicationConstants.WARNING, updateUser, 
					"Employee - " + employeeName + " SSN " + ssn + " - System Generated 1-Time Offsetting Deduction for previously Cashed amount for Invoice Group " + invoiceGroupId);
			return true;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			gtnCalculationService.saveInvoiceMessage(invoiceGroupId, "GTN-PAYMNT", ApplicationConstants.ERROR, updateUser, 
					"Employee - " + employeeName + " SSN " + ssn + " - Exception in insertOffsettingDeductions for Invoice Group " + invoiceGroupId);
		}

		return false;
	}
	
	private boolean insertRecoupAndOffsettingDeductions(final Long invoiceGroupId, final Integer eorEmployeeId, final String ssn, final String employeeName, final Long timecardHeaderId, final BigDecimal recoupAmount, final BigDecimal offsetAmount, final Integer updateUser, final boolean isnegate, final boolean isOffsetCreated) {
		
		try {
			// 

			Integer recoupDeductionTypeId = 897;
			Integer deductionTypeId = 1139;
			
			EorEmployeeDeductionDto recoupDeduction = new EorEmployeeDeductionDto();
			
			recoupDeduction.setDeductionTypeId(recoupDeductionTypeId);
			recoupDeduction.setDescription("System Generated Recoup Deduction for Invoice Group - " + invoiceGroupId);
			recoupDeduction.setEorEmployeeId(eorEmployeeId);
			recoupDeduction.setCreateDatetime(DateUtil.getFullDate());
			recoupDeduction.setCapLifetimeAmount(recoupAmount);
			recoupDeduction.setCalculateRate(recoupAmount);
			recoupDeduction.setCalculateBy(FLAT_CALCULATION);
			recoupDeduction.setCalculateOn(FLAT_CALCULATION);
			recoupDeduction.setPriority(1);
			recoupDeduction.setEffectiveDate(DateUtil.getCurrentDate());
			recoupDeduction.setBankAccount(EMPTY_STRING);
			recoupDeduction.setBankRoute(EMPTY_STRING);
			recoupDeduction.setDeleted(1);
			recoupDeduction.setUpdateCount(0);
			recoupDeduction.setInActiveReason("AWAITING");
			
			recoupDeduction.setCreateDatetime(DateUtil.getFullDate());
			recoupDeduction.setUpdateDatetime(DateUtil.getFullDate());
			recoupDeduction.setUpdateUser(updateUser);
			recoupDeduction.setInvoiceGroupId(invoiceGroupId);
			
			eorEmployeeService.saveOrUpdateEorEmployeeDeduction(recoupDeduction, true);
			
			if (!isOffsetCreated) {
				TimecardDeductionDto tcd = new TimecardDeductionDto();
				tcd.setDeductionTypeId(deductionTypeId);
				tcd.setNote("System Generated 1-Time Offsetting Deduction for Invoice Group - " + invoiceGroupId);
				tcd.setTimecardHeaderId(timecardHeaderId);
				tcd.setCreateDatetime(DateUtil.getFullDate());
				if (isnegate) {
					tcd.setAmount(recoupAmount.negate());
					tcd.setAmountCalculatedOn(recoupAmount.negate());
					tcd.setCalculateRate(recoupAmount.negate());
				} else {
					tcd.setAmount(offsetAmount);
					tcd.setAmountCalculatedOn(offsetAmount);
					tcd.setCalculateRate(offsetAmount);
				}
				tcd.setCalculateBy(FLAT_CALCULATION);
				tcd.setCalculatedOn(FLAT_CALCULATION);
				tcd.setIsNotTaken(0);
				tcd.setIsOneTimeDeduction(1);
				tcd.setIsZeroNetCheck(0);
				tcd.setDeleted(0);
				tcd.setUpdateCount(0);
				tcd.setCreateDatetime(DateUtil.getFullDate());
				tcd.setUpdateDatetime(DateUtil.getFullDate());
				tcd.setUpdateUser(updateUser);
				
				deductionService.saveOrUpdateTimecardDeduction(tcd);
				
				gtnCalculationService.saveInvoiceMessage(invoiceGroupId, "GTN-PAYMNT", ApplicationConstants.WARNING, updateUser, 
						"Employee - " + employeeName + " SSN " + ssn + " - System Generated Net Recoup and 1-Time Offsetting  Deduction for Invoice Group " + invoiceGroupId);
			}
			
			return true;
		
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			gtnCalculationService.saveInvoiceMessage(invoiceGroupId, "GTN-PAYMNT", ApplicationConstants.ERROR, updateUser, 
					"Employee - " + employeeName + " SSN " + ssn + " - Exception in insertRecoupAndOffsettingDeductions for Invoice Group " + invoiceGroupId);
		}
		
		return false;
	}
	
	private boolean updatePaySheetZeroNetDeduction(Long invoiceGroupId, Long paySheetId, String employeeName, String ssn, Integer deductionTypeId, Long timecardHeaderId, BigDecimal amount, boolean isBillableDeduction,
			final String tk1, final String tk2, final String tk3, final String tk4, final String tk5, final String tk6,
			final String tk7, final String tk8, final String tk9, final String tk10, Integer updateUser) {
		try {
			gtnService.updatePaySheetZeroNetDeduction(paySheetId, amount);
			
			if (isBillableDeduction) {
				BillingDeduction billingDeduction = new BillingDeduction();
				
				billingDeduction.setCalculateBy(FLAT_CALCULATION);
				
				billingDeduction.setDeductionTypeId(deductionTypeId);
				billingDeduction.setTimecardHeaderId(timecardHeaderId);
				billingDeduction.setAmount(amount.multiply(new BigDecimal(-1)));
				billingDeduction.setAmountBilledOn(amount.multiply(new BigDecimal(-1)));
				billingDeduction.setUpdateUser(updateUser);
				
				billingDeduction.setTk1Value(tk1);
				billingDeduction.setTk2Value(tk2);
				billingDeduction.setTk3Value(tk3);
				billingDeduction.setTk4Value(tk4);
				billingDeduction.setTk5Value(tk5);
				billingDeduction.setTk6Value(tk6);
				billingDeduction.setTk7Value(tk7);
				billingDeduction.setTk8Value(tk8);
				billingDeduction.setTk9Value(tk9);
				billingDeduction.setTk10Value(tk10);
				billingDeduction.setCountry("US");
				billingDeduction.setState(EMPTY_STRING);
				
				billingDeduction.setDeleted(0);
				billingDeduction.setCreateDatetime(DateUtil.getFullDate());
				billingDeduction.setUpdateDatetime(DateUtil.getFullDate());
				billingDeduction.setUpdateCount(0);
				billingDeduction.setIsFlat(1);
				
				
				if (deductionTypeId == null || deductionTypeId == 0) {
					billingDeduction.setDeductionTypeId(null);
				}
				if (timecardHeaderId == null || timecardHeaderId == 0) {
					billingDeduction.setTimecardHeaderId(null);
				}
				if (billingDeduction.getClientProductionJobNumberId() == null || billingDeduction.getClientProductionJobNumberId() == 0) {
					billingDeduction.setClientProductionJobNumberId(null);
				}
				if (billingDeduction.getContractUnionScheduleOccupationId() == null || billingDeduction.getContractUnionScheduleOccupationId() == 0) {
					billingDeduction.setContractUnionScheduleOccupationId(null);
				}
				
				deductionService.saveOrUpdateBillingDeduction(billingDeduction);
			}
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			gtnCalculationService.saveInvoiceMessage(invoiceGroupId, "GTN-PAYMNT", ApplicationConstants.ERROR, updateUser, 
					"Employee - " + employeeName + " SSN " + ssn + " - Exception in updatePaySheetZeroNetDeduction for Invoice Group " + invoiceGroupId);
		}
		
		return false;
	}
	
	public GtnCalculationService getGtnCalculationService() {
		return gtnCalculationService;
	}

	public void setGtnCalculationService(GtnCalculationService gtnCalculationService) {
		this.gtnCalculationService = gtnCalculationService;
	}

	public GtnService getGtnService() {
		return gtnService;
	}

	public void setGtnService(GtnService gtnService) {
		this.gtnService = gtnService;
	}
}
 