package com.capspay.service.eor.impl;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.BeansException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.AdjustTaxesDao;
import com.capspay.dto.batch.TimecardDeductionDto;
import com.capspay.dto.eor.AdjustBillingEmployeeComboDto;
import com.capspay.dto.eor.EorEmployeeDeductionDto;
import com.capspay.dto.eor.EorNetRecoupDto;
import com.capspay.dto.eor.EorTaxDto;
import com.capspay.dto.eor.PaySheetDto;
import com.capspay.dto.eor.PaymentDto;
import com.capspay.model.eor.EorTax;
import com.capspay.model.gtn.Payment;
import com.capspay.service.eor.AdjustTaxesService;
import com.capspay.service.eor.EorEmployeeService;
import com.capspay.service.timecard.DeductionService;
import com.capspay.utils.DateUtil;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static com.capspay.utils.GtnConstants.FLAT_CALCULATION;

@Service(value = "adjustTaxesService")
@Transactional
public class AdjustTaxesServiceImpl implements AdjustTaxesService {

    private static final Logger logger = LoggerFactory.getLogger(AdjustBillingServiceImpl.class);

    @Autowired
    AdjustTaxesDao adjustTaxesDao;
    
    @Autowired
	EorEmployeeService eorEmployeeService;
    
    @Autowired
	DeductionService deductionService;	

    @Override
	public List<AdjustBillingEmployeeComboDto> getAdjustEorEmployeeList(Long invoiceGroupId) throws Exception {
		logger.info("AdjustBillingServiceImpl -> getAdjustEorEmployeeList");
		List<AdjustBillingEmployeeComboDto> eorTaxEmployeeList = new ArrayList<AdjustBillingEmployeeComboDto>();
		try {
			eorTaxEmployeeList = this.adjustTaxesDao.getAdjustEorEmployeeList(invoiceGroupId);
			return eorTaxEmployeeList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

    @Override
	public List<EorTaxDto> getAdjustEorTaxList(Long invoiceGroupId, Long eorEmployeeId) throws Exception {
		logger.info("AdjustBillingServiceImpl -> getAdjustBillingList");
		List<EorTaxDto> eorTaxResultList = new ArrayList<EorTaxDto>();
		try {
			eorTaxResultList = this.adjustTaxesDao.getAdjustEorTaxList(invoiceGroupId, eorEmployeeId);
			return eorTaxResultList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

    @Override
	public List<EorTaxDto> updateEorTaxes(List<EorTaxDto> eorTaxList) throws Exception {
		logger.info("AdjustBillingServiceImpl -> updateEorTaxes");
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
					deltaAmount = deltaAmount.add(taxRow.getAmount().subtract(taxRow.getChangedAmount()));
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
						deltaRecoup = deltaAmount.subtract(netAmount); 
						recoupAmount = recoupAmount.add(deltaRecoup); 
						deltaAmount = deltaAmount.add(BigDecimal.ZERO); 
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
						paySheetNetRecoup.setAmount(recoupAmount);
						// paySheetNetRecoup.setUpdateUser(updateUser);
						 adjustTaxesDao.updateEorEmployeeDeduction(paySheetNetRecoup);

						 adjustTaxesDao.updateRecoupOffsettingDeduction(paySheetNetRecoup);

					} else if (paySheetNetRecoup.getIsAdjustmentBatch() == 1 && paySheetNetRecoup.getTimecardHeaderId() != 0) {
						insertRecoupAndOffsettingDeductions(invoiceGroupId, paySheet.getEorEmployeeId(), recoupAmount, updateUser, paySheetNetRecoup.getTimecardHeaderId());							
					}
				}

				// Get a list of payments to apply the deltaAmt to.

				List<PaymentDto> paymentRows = adjustTaxesDao.getPaymentForPaySheet(paySheetId);
				if (!paymentRows.isEmpty()) {
					for (PaymentDto paymentRow : paymentRows) {
						paymentRow.setAmount(paymentRow.getAmount().subtract(deltaAmount));
						if (paymentRow.getAmount().compareTo(BigDecimal.ZERO) < 0) {
							deltaAmount = paymentRow.getAmount().add(BigDecimal.ZERO); // easy way to make a copy
							paymentRow.setAmount(BigDecimal.ZERO);
						} else {
							deltaAmount = BigDecimal.ZERO;
						}
						paymentRow.setUpdateUser(updateUser);
						Payment payment = new Payment();
						BeanUtils.copyProperties(paymentRow, payment);
						payment.setIsDeleted(0);
						payment.setUpdateCount(paymentRow.getUpdateCount() + 1);
						payment.setUpdatedOn(new Date());
						payment.setUpdatedBy(paymentRow.getUpdateUser());
						payment.setIsSepExpense(paymentRow.getIsSepExpense());
						
						payment.setCheckNumber(paymentRow.getCheckNumber() == null ? null : paymentRow.getCheckNumber().toString());
						
						payment.setPaymentId(paymentRow.getPaymentId());
						if (payment.getBankId() == null || payment.getBankId() == 0) {
							payment.setBankId(null);
						}
						if (payment.getPaymentReissueFromId() == null || payment.getPaymentReissueFromId() == 0) {
							payment.setPaymentReissueFromId(null);
						}
						if (payment.getPaymentVoidFromId() == null || payment.getPaymentVoidFromId() == 0) {
							payment.setPaymentVoidFromId(null);
						}
						adjustTaxesDao.updatePayment(payment);

						// If deltaAmt is zero we're done
						if (deltaAmount.compareTo(BigDecimal.ZERO) == 0)
							break;
					}
				}
			} catch (BeansException e) {
				e.printStackTrace();
				throw e;
			}
		}
		return eorTaxResultList;
	}
    
    private void insertRecoupAndOffsettingDeductions(final Long invoiceGroupId, final Long eorEmployeeId, final BigDecimal recoupAmount, final Integer updateUser, final Long timecardHeaderId) throws Exception {
    	Integer recoupDeductionTypeId = 897;
		Integer deductionTypeId = 1139;
		
		EorEmployeeDeductionDto recoupDeduction = new EorEmployeeDeductionDto();
		
		recoupDeduction.setDeductionTypeId(recoupDeductionTypeId);
		recoupDeduction.setDescription("System Generated Recoup Deduction for Invoice Group - " + invoiceGroupId);
		recoupDeduction.setEorEmployeeId(eorEmployeeId.intValue());
		recoupDeduction.setCreateDatetime(DateUtil.getFullDate());
		recoupDeduction.setCapLifetimeAmount(recoupAmount);
		recoupDeduction.setCalculateRate(recoupAmount);
		recoupDeduction.setCalculateBy(FLAT_CALCULATION);
		recoupDeduction.setCalculateOn(FLAT_CALCULATION);
		recoupDeduction.setPriority(1);
		
		recoupDeduction.setBankAccount(EMPTY_STRING);
		recoupDeduction.setBankRoute(EMPTY_STRING);
		recoupDeduction.setDeleted(0);
		recoupDeduction.setUpdateCount(0);
		recoupDeduction.setIsActive(0);
		recoupDeduction.setInActiveReason("AWAITING");
				
		recoupDeduction.setCreateDatetime(DateUtil.getFullDate());
		recoupDeduction.setUpdateDatetime(DateUtil.getFullDate());
		recoupDeduction.setUpdateUser(updateUser);
		recoupDeduction.setInvoiceGroupId(invoiceGroupId);
		
		eorEmployeeService.saveOrUpdateEorEmployeeDeduction(recoupDeduction);
		
		TimecardDeductionDto tcd = new TimecardDeductionDto();
		tcd.setDeductionTypeId(deductionTypeId);
		tcd.setNote("System Generated 1-Time Offsetting Deduction for Invoice Group - " + invoiceGroupId);
		tcd.setTimecardHeaderId(timecardHeaderId);
		tcd.setCreateDatetime(DateUtil.getFullDate());
		tcd.setAmount(recoupAmount.negate());
		tcd.setAmountCalculatedOn(recoupAmount.negate());
		tcd.setCalculateRate(recoupAmount.negate());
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
		
    }

    public void setAdjustTaxesDao(AdjustTaxesDao adjustTaxesDao) {
        this.adjustTaxesDao = adjustTaxesDao;
    }
    
}
