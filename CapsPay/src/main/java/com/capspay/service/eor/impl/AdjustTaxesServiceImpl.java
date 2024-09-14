package com.capspay.service.eor.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static com.capspay.utils.GtnConstants.FLAT_CALCULATION;
import static com.capspay.utils.GtnConstants.PAYMENT_TYPE_CHECK;
import static com.capspay.utils.GtnConstants.PAYMENT_TYPE_DD;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import com.capspay.utils.CommonUtil;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.BeansException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.AdjustTaxesDao;
import com.capspay.dao.gtn.GtnCalculationDao;
import com.capspay.dto.batch.TimecardDeductionDto;
import com.capspay.dto.eor.AdjustBillingEmployeeComboDto;
import com.capspay.dto.eor.EorEmployeeDeductionDto;
import com.capspay.dto.eor.EorNetRecoupDto;
import com.capspay.dto.eor.EorTaxDto;
import com.capspay.dto.eor.PaySheetDto;
import com.capspay.dto.gtn.GtnEmployeePaymentDto;
import com.capspay.model.eor.EorTax;
import com.capspay.model.gtn.Payment;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.eor.AdjustTaxesService;
import com.capspay.service.eor.EorEmployeeService;
import com.capspay.service.gtn.impl.GtnServiceHelper;
import com.capspay.service.timecard.DeductionService;
import com.capspay.utils.DateUtil;

@Service(value = "adjustTaxesService")
@Transactional
public class AdjustTaxesServiceImpl  extends ConcurrencyControllServiceUtility implements AdjustTaxesService {

    private static final Logger logger = LoggerFactory.getLogger(AdjustBillingServiceImpl.class);

    @Autowired
    AdjustTaxesDao adjustTaxesDao;
    
    @Autowired
	EorEmployeeService eorEmployeeService;
    
    @Autowired
	DeductionService deductionService;	
    
	@Autowired
	GtnCalculationDao gtnCalculationDao;
    
    @Override
	public List<AdjustBillingEmployeeComboDto> getAdjustEorEmployeeList(Long invoiceGroupId) throws Exception {
		logger.info("AdjustTaxesServiceImpl -> getAdjustEorEmployeeList");
		List<AdjustBillingEmployeeComboDto> eorTaxEmployeeList = new ArrayList<AdjustBillingEmployeeComboDto>();
		try {
			eorTaxEmployeeList = this.adjustTaxesDao.getAdjustEorEmployeeList(invoiceGroupId);
			return eorTaxEmployeeList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

    @Override
	public List<EorTaxDto> getAdjustEorTaxList(Long invoiceGroupId, Long eorEmployeeId) throws Exception {
		logger.info("AdjustTaxesServiceImpl -> getAdjustBillingList");
		List<EorTaxDto> eorTaxResultList = new ArrayList<EorTaxDto>();
		try {
			eorTaxResultList = this.adjustTaxesDao.getAdjustEorTaxList(invoiceGroupId, eorEmployeeId);
			return eorTaxResultList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

    @Override
    @Transactional (propagation = Propagation.REQUIRES_NEW) 
	public List<EorTaxDto> updateEorTaxes(List<EorTaxDto> eorTaxList) throws Exception {
		logger.info("AdjustTaxesServiceImpl -> updateEorTaxes");
		Integer updateUser = eorTaxList.get(0).getUpdateUser();
		BigDecimal deltaAmount = BigDecimal.ZERO;
		BigDecimal netAmount = BigDecimal.ZERO;
		BigDecimal deltaRecoup = BigDecimal.ZERO;
		BigDecimal recoupAmount = BigDecimal.ZERO;
		BigDecimal startingRecoupAmount = BigDecimal.ZERO;
		Map<Long, List<EorTaxDto>> paySheetList = new HashMap<Long, List<EorTaxDto>>();
		List<EorTaxDto> eorTaxResultList = new ArrayList<EorTaxDto>();
		EorTax eorTax = new EorTax();
		
		for (EorTaxDto taxRow : eorTaxList) {
			if (paySheetList.containsKey(taxRow.getPaySheetId())) {
				paySheetList.get(taxRow.getPaySheetId()).add(taxRow);
			} else {
				List<EorTaxDto> taxRows = new ArrayList<EorTaxDto>();
				taxRows.add(taxRow);
				paySheetList.put(taxRow.getPaySheetId(), taxRows);
			}
		}
		for (Long paySheetId : paySheetList.keySet()) {
			try {
				PaySheetDto paySheet = adjustTaxesDao.getPaysheetDetailsById(paySheetId);
				// Fetch the paysheet net and recoup amount
				Long invoiceGroupId = paySheet.getInvoiceGroupId();
				Map<String, Long> params = new HashMap<String, Long>();
				params.put("invoiceGroupId", invoiceGroupId);
				params.put("paySheetId", paySheetId);

				EorNetRecoupDto paySheetNetRecoup = adjustTaxesDao.getEorNetRecoupDetails(invoiceGroupId, paySheetId);

				netAmount = paySheet.getNetAmount().add(BigDecimal.ZERO); // make a copy

				recoupAmount = paySheetNetRecoup.getRecoupAmount().add(BigDecimal.ZERO);
				startingRecoupAmount = paySheetNetRecoup.getRecoupAmount().add(BigDecimal.ZERO);

				// Determine the delta amount and update the ps_eor_tax rows
				for (EorTaxDto taxRow : paySheetList.get(paySheetId)) {
					EorTax et = new EorTax();
					et = getEntityById(EorTax.class, taxRow.getEorTaxId());
					deltaAmount = deltaAmount.add(taxRow.getAmount().subtract(et.getAmount()));
					taxRow.setAmount(taxRow.getAmount());
				    taxRow.setUpdateUser(updateUser);
					BeanUtils.copyProperties(taxRow, eorTax);
					if (eorTax.getTaxTypeId() == null || eorTax.getTaxTypeId() == 0) {
						eorTax.setTaxTypeId(null);
					}
					if (eorTax.getTimecardHeaderVoidId() == null || eorTax.getTimecardHeaderVoidId() == 0) {
						eorTax.setTimecardHeaderVoidId(null);
					}
					eorTax.setUpdateDatetime(new Date());
					adjustTaxesDao.updateEorTaxes(eorTax);

				}
				if (deltaAmount.compareTo(BigDecimal.ZERO) > 0) {
					// tax diff is pos, so decrease net && maybe add to recoup

					if (netAmount.subtract(deltaAmount).compareTo(BigDecimal.ZERO) >= 0) {
						// deltaAmt is ok to reduce net
						netAmount = netAmount.subtract(deltaAmount); 
					} else {
						// amt to add to recoup
						if (recoupAmount.compareTo(BigDecimal.ZERO) != 0) {
							deltaRecoup = deltaAmount.add(BigDecimal.ZERO);
							recoupAmount = recoupAmount.add(deltaRecoup); 
							deltaAmount = BigDecimal.ZERO; 
						} else {
							deltaRecoup = deltaAmount.subtract(netAmount); 
							recoupAmount = recoupAmount.add(deltaRecoup);
							deltaAmount = deltaAmount.add(BigDecimal.ZERO); 
						}						
						netAmount = BigDecimal.ZERO;
					}

				} else {
					// tax diff is neg, so decrease recoup && maybe add to net
					if (recoupAmount.add(deltaAmount).compareTo(BigDecimal.ZERO) >= 0) {
						deltaRecoup = deltaAmount.add(BigDecimal.ZERO);
						recoupAmount = recoupAmount.add(deltaRecoup); 
						deltaAmount = BigDecimal.ZERO;
						// leave net alone - just adjusting recoup
					} else {
						deltaAmount = deltaAmount.add(recoupAmount);
						netAmount = netAmount.subtract(deltaAmount);
						deltaRecoup = (BigDecimal.ZERO).subtract(recoupAmount); 
						recoupAmount = BigDecimal.ZERO;
					}
				}

				if (deltaAmount.compareTo(BigDecimal.ZERO) != 0) {
					// Update the paysheet net amount
					paySheet.setNetAmount(paySheet.getNetAmount().subtract(deltaAmount));
					// paySheet.setUpdateUser(updateUser);
					int updated = adjustTaxesDao.updatePaySheetNet(paySheet);
					if (updated != 1) {
						throw new Exception("Unable to update PsPaySheet " + paySheetId);
					}
				}
				
				
				if (deltaRecoup.compareTo(BigDecimal.ZERO) != 0) {
					if (startingRecoupAmount.compareTo(BigDecimal.ZERO) != 0) {
						// if there already was a recoup, update the
						// eor-employee deduction and the offsetting
						// timecard-deduction						
						saveOrUpdateEmployeeDeduction(invoiceGroupId, paySheet.getEorEmployeeId(), recoupAmount, updateUser, paySheetNetRecoup.getEorEmployeeDeductionId());						
						saveOrUpdateRecoupOffsetDeduction(invoiceGroupId, recoupAmount, updateUser, paySheetNetRecoup.getTimecardHeaderId(), paySheetNetRecoup.getTimecardDeductionId());
					} else if (paySheetNetRecoup.getIsAdjustmentBatch() == 1 && paySheetNetRecoup.getTimecardHeaderId() != 0) {
						saveOrUpdateEmployeeDeduction(invoiceGroupId, paySheet.getEorEmployeeId(), recoupAmount, updateUser, null);						
						saveOrUpdateRecoupOffsetDeduction(invoiceGroupId, recoupAmount, updateUser, paySheetNetRecoup.getTimecardHeaderId(), null);												
					}
				}

				// Delete old ps payments
				gtnCalculationDao.deletePsPaymentsByPaySheetId(paySheetId);
				checkForPayments(invoiceGroupId, paySheet.getEorEmployeeId().intValue(), paySheetId, paySheet.getCheckNumber(), 0, paySheet.getNetAmount(), updateUser);
				
			} catch (BeansException e) {
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				throw e;
			}
		}
		return eorTaxResultList;
	}
    
    public void checkForPayments(final Long invoiceGroupId, final Integer eorEmployeeId, final Long paySheetId, Integer checkNumber, int isPayExpenseSepCheck, BigDecimal totalNet, int updateUser) throws Exception {
		logger.info("checkForPayments - Started");
		
		int paymentNumber = 1;
		List<GtnEmployeePaymentDto> employeeCheckInfo = new ArrayList<GtnEmployeePaymentDto>();
		
		if (totalNet.compareTo(BigDecimal.ZERO) == 0) { 
			employeeCheckInfo.add(GtnServiceHelper.saveToPaymentDto(paymentNumber, paySheetId, PAYMENT_TYPE_CHECK, BigDecimal.ZERO, BigDecimal.ZERO, 0, EMPTY_STRING, EMPTY_STRING, EMPTY_STRING, EMPTY_STRING, updateUser, 1));
		} else {
			List<GtnEmployeePaymentDto> employeeBankAccounts = gtnCalculationDao.getEorEmployeePaymentList(invoiceGroupId, eorEmployeeId);
			
			BigDecimal net = totalNet;
			
			if (employeeBankAccounts != null && !employeeBankAccounts.isEmpty()) {
				// Eor employee has Payment set up 
				for (GtnEmployeePaymentDto gtnEmployeePaymentDto : employeeBankAccounts) {
					
					if (net.compareTo(BigDecimal.ZERO) > 0) {
						
						if (gtnEmployeePaymentDto.getLimitAmount().compareTo(BigDecimal.ZERO) > 0 && net.compareTo(gtnEmployeePaymentDto.getLimitAmount()) >= 0) {
							employeeCheckInfo.add(GtnServiceHelper.saveToPaymentDto(paymentNumber++, paySheetId, PAYMENT_TYPE_DD, gtnEmployeePaymentDto.getLimitAmount(), gtnEmployeePaymentDto.getLimitAmount(), 
									isPayExpenseSepCheck, gtnEmployeePaymentDto.getBankName(), gtnEmployeePaymentDto.getBankRoute(), gtnEmployeePaymentDto.getAccountType(), gtnEmployeePaymentDto.getBankAccount(), updateUser, 1));
							
							net = net.subtract(gtnEmployeePaymentDto.getLimitAmount());
						}else if (gtnEmployeePaymentDto.getPercentAmount().compareTo(0) > 0 && net.compareTo(BigDecimal.valueOf(gtnEmployeePaymentDto.getPercentAmount())) >= 0) {
							employeeCheckInfo.add(GtnServiceHelper.saveToPaymentDto(paymentNumber++, paySheetId, PAYMENT_TYPE_DD, BigDecimal.valueOf(gtnEmployeePaymentDto.getPercentAmount()).multiply(totalNet).divide(new BigDecimal(100)), BigDecimal.valueOf(gtnEmployeePaymentDto.getPercentAmount()).multiply(totalNet).divide(new BigDecimal(100)), 
									isPayExpenseSepCheck, gtnEmployeePaymentDto.getBankName(), gtnEmployeePaymentDto.getBankRoute(), gtnEmployeePaymentDto.getAccountType(), gtnEmployeePaymentDto.getBankAccount(), updateUser, 1));
							net = net.subtract(BigDecimal.valueOf(gtnEmployeePaymentDto.getPercentAmount()).multiply(totalNet).divide(new BigDecimal(100)));
						}else {
							employeeCheckInfo.add(GtnServiceHelper.saveToPaymentDto(paymentNumber++, paySheetId, PAYMENT_TYPE_DD, net, gtnEmployeePaymentDto.getLimitAmount(), 
									isPayExpenseSepCheck, gtnEmployeePaymentDto.getBankName(), gtnEmployeePaymentDto.getBankRoute(), gtnEmployeePaymentDto.getAccountType(), gtnEmployeePaymentDto.getBankAccount(), updateUser, 1));
							net = BigDecimal.ZERO;
						}
						
					} else {
						break;
					}
				}
				
				if (net.compareTo(BigDecimal.ZERO) > 0) {
				 	// Insert any remaining amount or initial zero amount as a Check @ Work Week level
					employeeCheckInfo.add(GtnServiceHelper.saveToPaymentDto(paymentNumber, paySheetId, PAYMENT_TYPE_CHECK, net, BigDecimal.ZERO, 0, EMPTY_STRING, EMPTY_STRING, EMPTY_STRING, EMPTY_STRING, updateUser, 1));
				}
			} else {
				// No payment set up. Let print live check
				employeeCheckInfo.add(GtnServiceHelper.saveToPaymentDto(paymentNumber, paySheetId, PAYMENT_TYPE_CHECK, net, BigDecimal.ZERO, 0, EMPTY_STRING, EMPTY_STRING, EMPTY_STRING, EMPTY_STRING, updateUser, 1));
			}
		}
		
		if (!employeeCheckInfo.isEmpty()) {
			// Save All check information.
			for (GtnEmployeePaymentDto gtnEmployeePaymentDto : employeeCheckInfo) {
				Payment payment = new Payment();
				
				payment.setPaySheetId(gtnEmployeePaymentDto.getPaySheetId());
				payment.setPaymentType(gtnEmployeePaymentDto.getPaymentType());
				payment.setPaymentStatus(gtnEmployeePaymentDto.getPaymentStatus());
				payment.setPaymentNumber(gtnEmployeePaymentDto.getPaymentNumber());
				payment.setAmount(gtnEmployeePaymentDto.getNetAmount());
			
				if (checkNumber != null && checkNumber != 0) {
					payment.setCheckNumber(EMPTY_STRING + checkNumber);
				} else {
					payment.setCheckNumber(EMPTY_STRING);	
				}
				
				payment.setBankName(gtnEmployeePaymentDto.getBankName());
				payment.setBankAccount(gtnEmployeePaymentDto.getBankAccount());
				payment.setBankRoute(gtnEmployeePaymentDto.getBankRoute());
				payment.setAccountType(gtnEmployeePaymentDto.getAccountType());
				payment.setLimitAmount(gtnEmployeePaymentDto.getLimitAmount());
				payment.setIsSepExpense(gtnEmployeePaymentDto.getIsSepExpense());
				payment.setIsDeleted(0);
				payment.setUpdateCount(0);
				payment.setCreatedOn(DateUtil.getFullDate());
				payment.setUpdatedOn(DateUtil.getFullDate());
				payment.setUpdatedBy(gtnEmployeePaymentDto.getUpdatedBy());
				
				//change condition to get checkprintedOn instead of isfinalizedOn
				if (payment.getAmount() != null && payment.getAmount().compareTo(BigDecimal.ZERO) == 0) {
					DateUtil du=new DateUtil();
					String checkPrintedOn = gtnCalculationDao.getCheckPrintedDate(paySheetId);
					if(!"".equals(CommonUtil.nullCheck(checkPrintedOn))) {
						payment.setClearedDateTime(du.parseDate(checkPrintedOn));
						payment.setPaymentStatus("C");
					}
				}

				if (payment.getBankId() == null || payment.getBankId() == 0) {
					payment.setBankId(null);
				}
				if (payment.getPaymentReissueFromId() == null || payment.getPaymentReissueFromId() == 0) {
					payment.setPaymentReissueFromId(null);
				}
				if (payment.getPaymentVoidFromId() == null || payment.getPaymentVoidFromId() == 0) {
					payment.setPaymentVoidFromId(null);
				}
				gtnCalculationDao.savePayment(payment);
				logger.debug("saveEmployeeCheck - Completed");
			}
		}
		BigDecimal checkAmount = gtnCalculationDao.getEorEmployeeCheckAmount(invoiceGroupId,eorEmployeeId,paySheetId);
		if(checkAmount == null) {
			throw new Exception("This change would create a Negative Net Total which is not allowed!");
		}
		if (totalNet.compareTo(checkAmount) != 0) {
			BigDecimal diffAmount = totalNet.subtract(checkAmount);
			gtnCalculationDao.updateEorEmployeeCheckAmount(invoiceGroupId,eorEmployeeId,diffAmount);
		}
		
		logger.info("checkForPayments - Completed");
	}

	private void saveOrUpdateRecoupOffsetDeduction(final Long invoiceGroupId, final BigDecimal recoupAmount,
			final Integer updateUser, final Long timecardHeaderId, final Long timecardDeductionId) throws Exception {
		
		Integer deductionTypeId = 1139;
		TimecardDeductionDto timecardDeductionDto = new TimecardDeductionDto();
		
		timecardDeductionDto.setAmountCalculatedOn(recoupAmount.negate());
		timecardDeductionDto.setCalculateRate(recoupAmount.negate());
		
		timecardDeductionDto.setUpdateDatetime(DateUtil.getFullDate());
		timecardDeductionDto.setUpdateUser(updateUser);
		
		if (timecardDeductionId != null && timecardDeductionId.longValue() > 0) {
			timecardDeductionDto.setTimecardDeductionId(timecardDeductionId);				
		} else {
			timecardDeductionDto.setUpdateCount(0);
		}
		
		timecardDeductionDto.setDeductionTypeId(deductionTypeId);
		timecardDeductionDto.setNote("System Generated 1-Time Offsetting Deduction for Invoice Group - " + invoiceGroupId);
		timecardDeductionDto.setTimecardHeaderId(timecardHeaderId);
		timecardDeductionDto.setCreateDatetime(DateUtil.getFullDate());
		timecardDeductionDto.setAmount(recoupAmount.negate());
		
		timecardDeductionDto.setCalculateBy(FLAT_CALCULATION);
		timecardDeductionDto.setCalculatedOn(FLAT_CALCULATION);
		timecardDeductionDto.setIsNotTaken(0);
		timecardDeductionDto.setIsOneTimeDeduction(1);
		timecardDeductionDto.setIsZeroNetCheck(0);
		timecardDeductionDto.setDeleted(0);
		
		timecardDeductionDto.setCreateDatetime(DateUtil.getFullDate());
		
		deductionService.saveOrUpdateTimecardDeduction(timecardDeductionDto, true);		
	}

	private void saveOrUpdateEmployeeDeduction(final Long invoiceGroupId, final Long eorEmployeeId,
			final BigDecimal recoupAmount, final Integer updateUser, final Integer eorEmployeeDeductionId) throws Exception {
		Integer recoupDeductionTypeId = 897;
		
		EorEmployeeDeductionDto recoupDeduction = new EorEmployeeDeductionDto();
		
		recoupDeduction.setCapLifetimeAmount(recoupAmount);
		recoupDeduction.setCalculateRate(recoupAmount);
		
		recoupDeduction.setUpdateDatetime(DateUtil.getFullDate());
		recoupDeduction.setUpdateUser(updateUser);
		
		if (eorEmployeeDeductionId != null && eorEmployeeDeductionId.intValue() > 0) {
			recoupDeduction.setEorEmployeeDeductionId(eorEmployeeDeductionId);						
		} else {
			recoupDeduction.setUpdateCount(0);			
		}		
		
		recoupDeduction.setDeductionTypeId(recoupDeductionTypeId);
		recoupDeduction.setDescription("System Generated Recoup Deduction for Invoice Group - " + invoiceGroupId);
		recoupDeduction.setEorEmployeeId(eorEmployeeId.intValue());
		recoupDeduction.setCreateDatetime(DateUtil.getFullDate());
		
		recoupDeduction.setCalculateBy(FLAT_CALCULATION);
		recoupDeduction.setCalculateOn(FLAT_CALCULATION);
		recoupDeduction.setPriority(1);
		
		recoupDeduction.setBankAccount(EMPTY_STRING);
		recoupDeduction.setBankRoute(EMPTY_STRING);
		recoupDeduction.setDeleted(0);		
		recoupDeduction.setIsActive(0);
		recoupDeduction.setInActiveReason("AWAITING");					
		recoupDeduction.setCreateDatetime(DateUtil.getFullDate());			
		recoupDeduction.setInvoiceGroupId(invoiceGroupId);
		
		eorEmployeeService.saveOrUpdateEorEmployeeDeduction(recoupDeduction, true);
		
	}
	
	@Override
	public void updateInvoiceTotals(Long invoiceGroupId, Integer updateUser) throws Exception {
		logger.info("AdjustTaxesServiceImpl -> updateInvoiceTotals");
		adjustTaxesDao.updateInvoiceTotals(invoiceGroupId, updateUser);
		
	}

    public void setAdjustTaxesDao(AdjustTaxesDao adjustTaxesDao) {
        this.adjustTaxesDao = adjustTaxesDao;
    }

	
    
}
