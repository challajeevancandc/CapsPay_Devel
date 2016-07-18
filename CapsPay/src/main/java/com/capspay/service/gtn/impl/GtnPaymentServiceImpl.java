package com.capspay.service.gtn.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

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

import com.capspay.dto.gtn.GtnEmployeePaymentDto;
import com.capspay.dto.gtn.GtnPaymentDto;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.service.gtn.GtnPaymentService;
import com.capspay.service.gtn.GtnService;
import com.capspay.utils.ApplicationConstants;

@Service
@Transactional
public class GtnPaymentServiceImpl implements GtnPaymentService {
	
	private static final Logger logger = LoggerFactory.getLogger(GtnPaymentServiceImpl.class);

	@Autowired
	GtnCalculationService gtnCalculationService;
	
	@Autowired
	GtnService gtnService;
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW) 
	public boolean processEmployeePayments(Long invoiceGroupId, Integer updateUser) throws Exception {
		logger.info("processEmployeePayments - Started");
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
			String prevLastName = null;
			String prevSsn = null;
			
			BigDecimal netZeroDeduction = BigDecimal.ZERO;
			BigDecimal savedVoidedReturnedNet = BigDecimal.ZERO;
			BigDecimal savedCashedNet = BigDecimal.ZERO;
			
			boolean isBillableDeduction  = false;
			int deductionTypeId = 1;
			
			while (paymentData != null) {
				
				if (prevPaySheetId != paymentData.getPaySheetId()) {
					expenseNet = BigDecimal.ZERO;;
					totalExpenseAmount = BigDecimal.ZERO;
				}
				
				if (paymentData.getEorEmployeeId() > 0) {
					if (!paymentData.getSsn().equals(prevSsn)) {
						savedCashedNet = BigDecimal.ZERO;
					}
					
					prevEorEmployeeId = paymentData.getEmployeeTypeId();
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
            		
					while (paymentData != null && paymentData.getPaySheetId() == prevPaySheetId 
							&& ( paymentData.getIsTaxable() == prevIsTaxable || paymentData.getIsPayExpenseSepCheck() == 0 || paymentData.getRowType() != 1
									|| paymentData.getIsAllowSeparatePayCheck() == 0)) {
            			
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
            				
            				// Zero net pay
            				prevNetZeroTimecardHeaderId = paymentData.getTimecardHeaderId();
            				
            				
							
						} else if (paymentData.getRowType() == 2) {
							// Taxes
							net = net.subtract(paymentData.getEmployeeTaxes());
							employeeTaxes = employeeTaxes.add(paymentData.getEmployeeTaxes());
							
						} else if (paymentData.getRowType() == 3) {
							// Garnishments & MTFs
							net = net.subtract(paymentData.getEmployeeGarnishmentMtf());
							
						} else if (paymentData.getRowType() == 4) {
							// Deductions
							
							if (paymentData.getIsZeroNet() == 0) {
								// Regular deductions
								
								net = net.subtract(paymentData.getEmployeeDeductions());
								deductions = deductions.add(paymentData.getEmployeeDeductions());
										
							} else {
								// Zero net deductions
								zeroNetDeduction = true;
								prevNetZeroTimecardHeaderId = paymentData.getTimecardHeaderId();
								netZeroDeduction = net;
								deductions = deductions.add(net);
								
								net = BigDecimal.ZERO;
								
								if (paymentData.getIsBillableDeduction() == 1) {
									isBillableDeduction = true;
									deductionTypeId = paymentData.getDeductionTypeId();
									
									
								}
								
							}
						} else if (paymentData.getRowType() == 99) {
							// Voided Net
							if (prevEorEmployeeId != paymentData.getEorEmployeeId() || prevAdjustmentType.equalsIgnoreCase("WRONG_EMPLOYEE")) {
								// Moving across EOR Employees
								voidedReturnedNet = voidedReturnedNet.add(paymentData.getEmployeeVoidedNet());
							} else if (paymentData.getEmployeeVoidedNet().compareTo(BigDecimal.ZERO) < 0) {
								net = net.subtract(paymentData.getEmployeeVoidedNet());
							}
						} else if (paymentData.getRowType() == 5) {
							// FWT Only
							
							totalFwt = totalFwt.add(paymentData.getEmployeeTaxes());
							
							// TODO: FWT Feature for void
						} else if (paymentData.getRowType() == 6) {
							// FWT Only
							
							totalFwt = totalFwt.add(paymentData.getEmployeeTaxes());
							
							// TODO: FWT Feature for void
						}
						
						// move to next record
						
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
            		}
            		
					if (voidedReturnedNet.compareTo(BigDecimal.ZERO) != 0) {
						// TODO: Adjustments
					} else if ("WRONG_EMPLOYEE".equalsIgnoreCase(prevAdjustmentType) && "ChkCashedW".equalsIgnoreCase(prevVoidType)
							&& prevIsVoidCheck == 0 && savedVoidedReturnedNet.compareTo(BigDecimal.ZERO) != 0) {
						// TODO: Adjustments
					}
					
					if (net.compareTo(BigDecimal.ZERO) < 0) {
						
						if ("WRONG_EMPLOYEE".equalsIgnoreCase(prevAdjustmentType) && "ChkCashedW".equalsIgnoreCase(prevVoidType) && prevIsVoidCheck == 0) {
							// TODO: Adjustments
							savedCashedNet = net;
            				net = BigDecimal.ZERO;
						} else if (prevIsNetReturned == 1) {
							// TODO: Adjustments
							
							// Add deduction for previously cashed amount
						}
					} else if (savedCashedNet.compareTo(BigDecimal.ZERO) < 0) {
						//Add deduction for previously cashed amount
						// TODO: Adjustments
						
					}
					
					BigDecimal offsetToFwt = BigDecimal.ZERO;	
        			BigDecimal offsetToSwt = BigDecimal.ZERO;
        			
        			if (net.compareTo(BigDecimal.ZERO) < 0 && !"Void".equalsIgnoreCase(prevVoidType) && prevIsVoidCheck == 0 && prevIsNetReturned == 0) {
        				// Reduce FWT & SWT
        			} else if (zeroNetDeduction) {
        				// Normal check amount
						BigDecimal deductionAmount = totalExpenseAmount.add(netZeroDeduction);
						
						// Update Zero-Net Deductions
						updatePaySheetNet(prevPaySheetId, BigDecimal.ZERO, updateUser);
	
						// update ps_payment table for zero net check.
						
						zeroNetDeduction = false;
        			}
        			
        			
        			if (prevIsAdjustment == 1 && "WRONG_EMPLOYEE".equalsIgnoreCase(prevAdjustmentType) && row1Net.compareTo(BigDecimal.ZERO) < 0) {
        				// TODO: Adjustment logic
        			} else {
        				// Update Pay Sheet with Net
        				updatePaySheetNet(prevPaySheetId, expenseNet.add(net), updateUser);
        			}
        			
        			if (net.compareTo(BigDecimal.ZERO) > 0 || (net.compareTo(BigDecimal.ZERO) == 0 && prevIsVoidCheck ==0)) {
        				// Insert Calculated Payment
        				checkForPayments(invoiceGroupId, prevEorEmployeeId, prevSsn, prevName, prevPaySheetId, prevIsPayExpenseSepCheck, net, updateUser);
        			} else if (net.compareTo(BigDecimal.ZERO) < 0 && !"Void".equalsIgnoreCase(prevVoidType) && prevIsVoidCheck == 0 && prevIsNetReturned == 0) {
        				if (net.compareTo(deductions) < 0) {
        					gtnCalculationService.saveInvoiceMessage(invoiceGroupId, "GTN-PAYMNT", ApplicationConstants.ERROR, updateUser, 
    								"Employee - " + prevName + " SSN " + prevSsn + " - Insufficient Funds (" + net.abs().setScale(2,  RoundingMode.HALF_UP) + "), reduce Deduction(s) for Invoice Group " + invoiceGroupId);
        				} else {
        					gtnCalculationService.saveInvoiceMessage(invoiceGroupId, "GTN-PAYMNT", ApplicationConstants.ERROR, updateUser, 
    								"Employee - " + prevName + " SSN " + prevSsn + " - Insufficient Funds (" + net.abs().setScale(2,  RoundingMode.HALF_UP) + ") for Invoice Group " + invoiceGroupId);
        				}
						
        				return false;
        			}
            	}
			}
		}
		logger.info("processEmployeePayments - Completed");
		return true;
	}
	
	private void updatePaySheetNet(final Long paySheetId, BigDecimal netAmount, int updateUser) throws Exception {
		gtnService.updatePaySheetNet(paySheetId, netAmount, updateUser);
	}
	
	private void checkForPayments(final Long invoiceGroupId, final Integer eorEmployeeId, 
			final String ssn, final String employeeName, final Long paySheetId, int isPayExpenseSepCheck, BigDecimal totalNet, int updateUser) throws Exception {
		logger.info("checkForPayments - Started");
		List<GtnEmployeePaymentDto> employeeBankAccounts = gtnCalculationService.getEorEmployeePaymentList(invoiceGroupId, eorEmployeeId);
		
		BigDecimal net = totalNet;
		
		int paymentNumber = 1;
		List<GtnEmployeePaymentDto> employeeCheckInfo = new ArrayList<GtnEmployeePaymentDto>();
		
		if (employeeBankAccounts != null && !employeeBankAccounts.isEmpty()) {
			// Eor employee has Payment set up 
			for (GtnEmployeePaymentDto gtnEmployeePaymentDto : employeeBankAccounts) {
				
				if (net.compareTo(BigDecimal.ZERO) > 0) {
					
					if (gtnEmployeePaymentDto.getLimitAmount().compareTo(BigDecimal.ZERO) > 0 && net.compareTo(gtnEmployeePaymentDto.getLimitAmount()) >= 0) {
						employeeCheckInfo.add(saveToPaymentDto(paymentNumber++, paySheetId, "D", gtnEmployeePaymentDto.getLimitAmount(), gtnEmployeePaymentDto.getLimitAmount(), 
								isPayExpenseSepCheck, gtnEmployeePaymentDto.getBankName(), gtnEmployeePaymentDto.getBankRoute(), gtnEmployeePaymentDto.getAccountType(), gtnEmployeePaymentDto.getBankAccount(), updateUser));
						
						net = net.subtract(gtnEmployeePaymentDto.getLimitAmount());
					} else {
						employeeCheckInfo.add(saveToPaymentDto(paymentNumber++, paySheetId, "D", net, gtnEmployeePaymentDto.getLimitAmount(), 
								isPayExpenseSepCheck, gtnEmployeePaymentDto.getBankName(), gtnEmployeePaymentDto.getBankRoute(), gtnEmployeePaymentDto.getAccountType(), gtnEmployeePaymentDto.getBankAccount(), updateUser));
						net = BigDecimal.ZERO;
					}
					
				} else {
					break;
				}
			}
			
			if (net.compareTo(BigDecimal.ZERO) > 0) {
			 	// Insert any remaining amount or initial zero amount as a Check @ Work Week level
				employeeCheckInfo.add(saveToPaymentDto(paymentNumber, paySheetId, "C", net, BigDecimal.ZERO, 0, EMPTY_STRING, EMPTY_STRING, EMPTY_STRING, EMPTY_STRING, updateUser));
			}
		} else {
			// No payment set up. Let print live check
			employeeCheckInfo.add(saveToPaymentDto(paymentNumber, paySheetId, "C", net, BigDecimal.ZERO, 0, EMPTY_STRING, EMPTY_STRING, EMPTY_STRING, EMPTY_STRING, updateUser));
		}
		
		if (!employeeCheckInfo.isEmpty()) {
			// Save All check information.
			gtnService.saveEmployeeCheck(employeeCheckInfo);
		}
		logger.info("checkForPayments - Completed");
	}

	// Temporary saved to Dto
	public GtnEmployeePaymentDto saveToPaymentDto(int paymentNumber, final Long paySheetId,  final String paymentType, BigDecimal netAmount, BigDecimal limitAmount, int isExpense, 
			final String bankName, final String bankRoute, final String accountType, final String BankAccount, 
			int updateUser) {
		logger.info("saveToPaymentDto - Started");
		GtnEmployeePaymentDto employeePayment = new GtnEmployeePaymentDto();
		employeePayment.setPaymentNumber(paymentNumber);
		employeePayment.setPaySheetId(paySheetId);
		employeePayment.setPaymentType(paymentType);
		employeePayment.setNetAmount(netAmount);
		employeePayment.setUpdatedBy(updateUser);
		employeePayment.setLimitAmount(limitAmount);
		employeePayment.setBankAccount(BankAccount);
		employeePayment.setBankName(bankName);
		employeePayment.setBankRoute(bankRoute);
		employeePayment.setAccountType(accountType);
		logger.info("saveToPaymentDto - Completed");
		return employeePayment;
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
 