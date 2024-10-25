package com.capspay.service.eor.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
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

import com.capspay.dao.eor.AdjustDeductionsDao;
import com.capspay.dao.eor.AdjustTaxesDao;
import com.capspay.dao.gtn.GtnCalculationDao;
import com.capspay.dto.eor.AdjustBillingEmployeeComboDto;
import com.capspay.dto.eor.AdjustDeductionTaxDto;
import com.capspay.dto.eor.PaySheetDto;
import com.capspay.dto.gtn.GtnEmployeePaymentDto;
import com.capspay.model.batch.TimecardDeduction;
import com.capspay.model.gtn.Payment;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.eor.AdjustDeductionsService;
import com.capspay.service.gtn.impl.GtnServiceHelper;
import com.capspay.utils.DateUtil;

@Service(value = "adjustDeductionsService")
@Transactional
public class AdjustDeductionsServiceImpl extends ConcurrencyControllServiceUtility implements AdjustDeductionsService {

    private static final Logger logger = LoggerFactory.getLogger(AdjustBillingServiceImpl.class);

    @Autowired
    AdjustDeductionsDao adjustDeductionsDao;
    
    @Autowired
    AdjustTaxesDao adjustTaxesDao;
    
    @Autowired
	GtnCalculationDao gtnCalculationDao;
     
    @Override
	public List<AdjustBillingEmployeeComboDto> getAdjustEorEmployeeList(Long invoiceGroupId) throws Exception {
		logger.info("AdjustDeductionsServiceImpl -> getAdjustEorEmployeeList");
		List<AdjustBillingEmployeeComboDto> eorTaxEmployeeList = new ArrayList<AdjustBillingEmployeeComboDto>();
		try {
			eorTaxEmployeeList = this.adjustDeductionsDao.getAdjustEorEmployeeList(invoiceGroupId);
			return eorTaxEmployeeList;
		} catch (Exception e) {
			throw e;
		}
	}
    
    @Override
	public List<AdjustDeductionTaxDto> getAdjustPostTaxDeductionList(Long invoiceGroupId, Long eorEmployeeId) throws Exception {
		logger.info("AdjustDeductionsServiceImpl -> getAdjustPostTaxDeductionList");
		List<AdjustDeductionTaxDto> postTaxDeductionResultList = new ArrayList<AdjustDeductionTaxDto>();
		try {
			postTaxDeductionResultList = this.adjustDeductionsDao.getAdjustPostTaxDeductionList(invoiceGroupId, eorEmployeeId);
			return postTaxDeductionResultList;
		} catch (Exception e) {
			throw e;
		}
	}
    
    @Override
    @Transactional (propagation = Propagation.REQUIRES_NEW) 
	public List<AdjustDeductionTaxDto> updatePostTaxDeductions(List<AdjustDeductionTaxDto> deductionTaxList) throws Exception {
		logger.info("AdjustDeductionsServiceImpl -> updatePostTaxDeductions");
		Integer updateUser = deductionTaxList.get(0).getUpdateUser();
		BigDecimal deltaAmount = BigDecimal.ZERO;
		BigDecimal netAmount = BigDecimal.ZERO;
		Map<Long, List<AdjustDeductionTaxDto>> paySheetList = new HashMap<Long, List<AdjustDeductionTaxDto>>();
		TimecardDeduction timecardDeduction = new TimecardDeduction();
		
		for (AdjustDeductionTaxDto postTaxDeductionRow : deductionTaxList) {
			if (paySheetList.containsKey(postTaxDeductionRow.getPaySheetId())) {
				paySheetList.get(postTaxDeductionRow.getPaySheetId()).add(postTaxDeductionRow);
			} else {
				List<AdjustDeductionTaxDto> taxRows = new ArrayList<AdjustDeductionTaxDto>();
				taxRows.add(postTaxDeductionRow);
				paySheetList.put(postTaxDeductionRow.getPaySheetId(), taxRows);
			}
		}
		for (Map.Entry<Long, List<AdjustDeductionTaxDto>> entry : paySheetList.entrySet()) {
			Long paySheetId = entry.getKey();
			try {
				PaySheetDto paySheet = adjustTaxesDao.getPaysheetDetailsById(paySheetId);
				Long invoiceGroupId = paySheet.getInvoiceGroupId();

				for (AdjustDeductionTaxDto postTaxDeductionRow : paySheetList.get(paySheetId)) {
					TimecardDeduction tcDed = new TimecardDeduction();
					tcDed = getEntityById(TimecardDeduction.class, postTaxDeductionRow.getTimecardDeductionId());
					deltaAmount = deltaAmount.add(postTaxDeductionRow.getAmount().subtract(tcDed.getAmount()));
					postTaxDeductionRow.setAmount(postTaxDeductionRow.getAmount());
				    postTaxDeductionRow.setUpdateUser(updateUser);
					BeanUtils.copyProperties(postTaxDeductionRow, timecardDeduction);
					
					if (timecardDeduction.getEorEmployeeMinorTrustFundId() == null || timecardDeduction.getEorEmployeeMinorTrustFundId() == 0) {
						timecardDeduction.setEorEmployeeMinorTrustFundId(null);
					}
					if (timecardDeduction.getClientProductionJobNumberId() == null || timecardDeduction.getClientProductionJobNumberId() == 0) {
						timecardDeduction.setClientProductionJobNumberId(null);
					}
					if (timecardDeduction.getContractUnionDeductionId() == null || timecardDeduction.getContractUnionDeductionId() == 0) {
						timecardDeduction.setContractUnionDeductionId(null);
					}
					if (timecardDeduction.getEorEmployeeDeductionId() == null || timecardDeduction.getEorEmployeeDeductionId() == 0) {
						timecardDeduction.setEorEmployeeDeductionId(null);
					}
					if (timecardDeduction.getEorEmployeeGarnishmentId() == null || timecardDeduction.getEorEmployeeGarnishmentId() == 0) {
						timecardDeduction.setEorEmployeeGarnishmentId(null);
					}
					if (timecardDeduction.getBatchDeductionId() == null || timecardDeduction.getBatchDeductionId() == 0) {
						timecardDeduction.setBatchDeductionId(null);
					}
					if (timecardDeduction.getDeductionTypeId() == null || timecardDeduction.getDeductionTypeId() == 0) {
						timecardDeduction.setDeductionTypeId(null);
					}
					if (timecardDeduction.getDeductionDate().isEmpty()) {
						timecardDeduction.setDeductionDate(null);
					}
					if (timecardDeduction.getVendorId() == null || timecardDeduction.getVendorId() == 0) {
						timecardDeduction.setVendorId(null);
					}
					timecardDeduction.setWireTemplateId(tcDed.getWireTemplateId());
					timecardDeduction.setUpdateDatetime(new Date());
					adjustDeductionsDao.updatePostTaxDeductions(timecardDeduction);
					adjustDeductionsDao.updatePostTaxAdjustBillingDeductions(timecardDeduction.getDeductionTypeId(), timecardDeduction.getTimecardHeaderId(), timecardDeduction.getAmount().negate(), updateUser);
				}
				
				if (deltaAmount.compareTo(BigDecimal.ZERO) > 0) {
					if (netAmount.subtract(deltaAmount).compareTo(BigDecimal.ZERO) >= 0) {
						netAmount = netAmount.subtract(deltaAmount); 
					} else {			
						netAmount = BigDecimal.ZERO;
					}
				} else {
					netAmount = netAmount.subtract(deltaAmount);
				}

				if (deltaAmount.compareTo(BigDecimal.ZERO) != 0) {
					// Update the paysheet net amount
					if (paySheet.getNetAmount().subtract(deltaAmount).compareTo(BigDecimal.ZERO) >= 0) {
						paySheet.setNetAmount(paySheet.getNetAmount().subtract(deltaAmount));
					}
					// paySheet.setUpdateUser(updateUser);
					int updated = adjustTaxesDao.updatePaySheetNet(paySheet);
					if (updated != 1) {
						throw new Exception("Unable to update PsPaySheet " + paySheetId);
					}
				}
				
				// Delete old ps payments
				gtnCalculationDao.deletePsPaymentsByPaySheetId(paySheetId);
				checkForPayments(invoiceGroupId, paySheet.getEorEmployeeId().intValue(), paySheetId, paySheet.getCheckNumber(), 0, paySheet.getNetAmount(), updateUser);
			} catch (BeansException e) {
				throw e;
			}
		}
		return deductionTaxList;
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
				logger.info("saveEmployeeCheck - Completed");
			}
		}
		BigDecimal checkAmount = gtnCalculationDao.getEorEmployeeCheckAmount(invoiceGroupId,eorEmployeeId,paySheetId);
		if (totalNet.compareTo(checkAmount) != 0) {
			BigDecimal diffAmount = totalNet.subtract(checkAmount);
			gtnCalculationDao.updateEorEmployeeCheckAmount(invoiceGroupId,eorEmployeeId,diffAmount);
		}
		
		logger.info("checkForPayments - Completed");
	}

	public void setAdjustDeductionsDao(AdjustDeductionsDao adjustDeductionsDao) {
		this.adjustDeductionsDao = adjustDeductionsDao;
	}
}