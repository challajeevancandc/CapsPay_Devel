package com.capspay.service.gtn.impl;

import static com.capspay.utils.GtnConstants.STR_FICA;
import static com.capspay.utils.GtnConstants.STR_MEDI;
import static com.capspay.utils.GtnConstants.STR_ZERO;
import static com.capspay.utils.GtnConstants.TAX_CODE_FICA;
import static com.capspay.utils.GtnConstants.TAX_CODE_FIT;
import static com.capspay.utils.GtnConstants.TAX_CODE_FUTA;
import static com.capspay.utils.GtnConstants.TAX_CODE_FUTA_SUPP;
import static com.capspay.utils.GtnConstants.TAX_CODE_MEDICARE;
import static com.capspay.utils.GtnConstants.TAX_CODE_MEDICARE2;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.apache.commons.lang.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.PreInvoiceAuditDao;
import com.capspay.dao.gtn.GtnCalculationDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dto.gtn.AdjustmentDto;
import com.capspay.dto.gtn.GtnBatchInfoDto;
import com.capspay.dto.gtn.GtnDeductionDto;
import com.capspay.dto.gtn.GtnEmployeePaymentDto;
import com.capspay.dto.gtn.MtdLocalTaxLimitData;
import com.capspay.dto.gtn.GtnGrossData;
import com.capspay.dto.gtn.GtnGrossYtdData;
import com.capspay.dto.gtn.GtnTaxTypeDto;
import com.capspay.dto.gtn.GtnYtdTaxGrossDto;
import com.capspay.dto.gtn.PostGtnDto;
import com.capspay.model.gtn.Invoice;
import com.capspay.model.gtn.InvoiceGroup;
import com.capspay.model.gtn.Payment;
import com.capspay.model.projects.Batch;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.gtn.GtnBillingService;
import com.capspay.service.gtn.GtnBillingTaxService;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.service.gtn.GtnDeductionService;
import com.capspay.service.gtn.GtnEorTaxService;
import com.capspay.service.gtn.GtnService;
import com.capspay.service.gtn.WorkersCompensationBillingService;
import com.capspay.utils.DateUtil;

@Service
@Transactional
public class GtnServiceImpl extends ConcurrencyControllServiceUtility implements GtnService {

	private static final Logger logger = LoggerFactory.getLogger(GtnServiceImpl.class);
	
	@Autowired
	PreInvoiceAuditDao preInvoiceAuditDao;
	
	@Autowired
	GtnCalculationService gtnCalculationService;
	
	@Autowired
	GtnEorTaxService eorTaxService;
	
	@Autowired
	GtnDeductionService deductionService;
	
	@Autowired
	GtnBillingService gtnBillingService;
	
	@Autowired
	GtnBillingTaxService billingTaxService;
	
	@Autowired
	BatchDao batchDao;
	
	@Autowired
	WorkersCompensationBillingService workersCompensationBillingService;
	
	@Autowired
	GtnCalculationDao gtnCalculationDao;
	
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public GtnBatchInfoDto createInvoiceGroup(Long batchId, Integer updateUser, String payDate) throws Exception {
		logger.info("createInvoiceGroup - Started");
		
		// Read batch information 
		GtnBatchInfoDto batchInfo = getBatchInfo(batchId);
		Long invoiceGroupId;
		
		if (StringUtils.isBlank(payDate)) {
			payDate = DateUtil.getCurrentDate();
		}
		
		if (batchInfo.getInvoiceGroupId() != null && batchInfo.getInvoiceGroupId() > 0) {
			// Old batch has already invoice Id and invoice group associated.
			// Reuse them
			invoiceGroupId = batchInfo.getInvoiceGroupId();
			
			InvoiceGroup invoiceGroup = getEntityById(InvoiceGroup.class, invoiceGroupId);
			invoiceGroup.setIsDeleted(0);
			invoiceGroup.setPayDate(payDate);
			invoiceGroup.setStatus("Running");
			invoiceGroup.setFinalizedDate(null);
			invoiceGroup.setBankId(null);
			invoiceGroup.setBankDdId(null);
			invoiceGroup.setIsOnHold(1);
			invoiceGroup.setCreatedOn(DateUtil.getFullDate());
			invoiceGroup.setUpdatedOn(DateUtil.getFullDate());
			invoiceGroup.setUpdatedBy(updateUser);
			preInvoiceAuditDao.saveOrUpdateInvoiceGroup(invoiceGroup);
			
			Invoice inv = getEntityById(Invoice.class, batchInfo.getInvoiceId());
			inv.setInvoiceGroupId(invoiceGroupId);
			inv.setCreatedOn(DateUtil.getFullDate());
			inv.setUpdatedOn(DateUtil.getFullDate());
			inv.setUpdatedBy(updateUser);
			inv.setIsDeleted(0);
			inv = preInvoiceAuditDao.saveOrUpdateInvoice(inv);
		} else {
			// create a fresh invoice, invoice group
			InvoiceGroup invoiceGroup = new InvoiceGroup();
			invoiceGroup.setEorId(batchInfo.getEorId());
			invoiceGroup.setClientId(batchInfo.getClientId());
			invoiceGroup.setProjectId(batchInfo.getProjectId());
			invoiceGroup.setOfficeId(batchInfo.getOfficeId());
			invoiceGroup.setInvoiceOfficeId(batchInfo.getInvoiceOfficeId());
			invoiceGroup.setWcGroupId(batchInfo.getWcGroupId());
			invoiceGroup.setDueDate(batchInfo.getDueDate());
			
			
			invoiceGroup.setPayDate(payDate);
			invoiceGroup.setStatus("Running");
			invoiceGroup.setFinalizedDate(null);
			invoiceGroup.setBankId(null);
			invoiceGroup.setBankDdId(null);
			invoiceGroup.setIsOnHold(1);
			invoiceGroup.setCreatedOn(DateUtil.getFullDate());
			invoiceGroup.setUpdatedOn(DateUtil.getFullDate());
			invoiceGroup.setUpdatedBy(updateUser);
			invoiceGroup = preInvoiceAuditDao.saveOrUpdateInvoiceGroup(invoiceGroup);
			
			invoiceGroupId = invoiceGroup.getInvoiceGroupId();
			//payDate = invoiceGroup.getPayDate();
			// Create Invoice
			
			Invoice inv = createInvoice(batchInfo.getEorId(), invoiceGroup.getInvoiceGroupId(), updateUser);
			batchInfo.setInvoiceId(inv.getInvoiceId());
			
		}
		
		// Reload batch and update batch information
			Batch pb = getEntityById(Batch.class, batchId);
			
			
			pb.setInvoiceId(batchInfo.getInvoiceId());
			pb.setUpdateCount(pb.getUpdateCount() + 1);
			pb.setUpdateUser(updateUser);
			pb.setUpdateDatetime(DateUtil.getFullDate());
			pb.setBatchStatus("Invoiced");
			
			batchDao.saveOrUpdateBatch(pb);
		
		batchInfo.setInvoiceGroupId(invoiceGroupId);
		logger.info("createInvoiceGroup - Completed");
		return batchInfo;
	}
	

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public GtnBatchInfoDto createInvoiceGroupForConsolidatedBatches(List<Long> batchIdList, String invoiceDate, Integer isOneInvoicePerBatch, Integer updateUser) throws Exception {
		logger.info("createInvoiceGroupForConsolidatedBatches - Started");
		Long invoiceGroupId = null;
		GtnBatchInfoDto batchInfo = null;
		for (Long batchId : batchIdList) {
			if (invoiceGroupId == null || invoiceGroupId == 0) {
				batchInfo = getBatchInfo(batchId);	
				batchInfo = createInvoiceGroup(batchId, updateUser, invoiceDate);
				invoiceGroupId = batchInfo.getInvoiceGroupId();
				batchInfo.setInvoiceGroupId(invoiceGroupId);
			} else {
				// Reload batch and update batch information
				Batch pb = getEntityById(Batch.class, batchId);

				if (isOneInvoicePerBatch == 1) {
					// Create Invoice for each batch
					createInvoice(batchInfo.getEorId(), invoiceGroupId, updateUser);
				} else {
					pb.setInvoiceId(batchInfo.getInvoiceId());
				}
				pb.setBatchStatus("Invoiced");
				pb.setUpdateCount(pb.getUpdateCount() + 1);
				pb.setUpdateUser(updateUser);
				pb.setUpdateDatetime(DateUtil.getFullDate());
				
				batchDao.saveOrUpdateBatch(pb);
			}
		}
		logger.info("createInvoiceGroupForConsolidatedBatches - Completed");
		return batchInfo;
	}
	
	private Invoice createInvoice(Integer eorId, Long invoiceGroupId, Integer updateUser) {
		logger.info("createInvoice - Started");
		Invoice inv = new Invoice();
		
		// Create Invoice
		String invoiceNumber = null;
		if (eorId == 1) {
			invoiceNumber = preInvoiceAuditDao.getCapsInvoiceSequenceNumber();
		} else {
			invoiceNumber = preInvoiceAuditDao.getPaiInvoiceSequenceNumber();
		}
					
		
		inv.setInvoiceGroupId(invoiceGroupId);
		inv.setInvoiceNumber(invoiceNumber);
		inv.setCreatedOn(DateUtil.getFullDate());
		inv.setUpdatedOn(DateUtil.getFullDate());
		inv.setUpdatedBy(updateUser);
		
		inv = preInvoiceAuditDao.saveOrUpdateInvoice(inv);
		logger.info("createInvoice - Completed");
		return inv;
	}
	
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public int runPreGtnByInvoiceGroupId(final Long invoiceGroupId, final Integer updateUser, int isFinalized) {
		logger.info("GtnServiceImpl -> runPreGtnByInvoiceGroupId");
		return preInvoiceAuditDao.runPreGtnByInvoiceGroupId(invoiceGroupId, updateUser, isFinalized);
	}
	
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	@Override
	public void updateTimecardsWithPaySheetId(final Long invoiceGroupId, final Integer updateUser) throws Exception {
		logger.info("GtnServiceImpl -> updateTimecardsWithPaySheetId");
		// Update PayCards By InvoiceGroupId
		preInvoiceAuditDao.updateTimecardsWithPaySheetByInvoiceGroup(invoiceGroupId, updateUser);
	}
	
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	@Override
	public void deleteFeesTaxesByInvg(final Long invoiceGroupId, final Integer updateUser) throws Exception {
		logger.info("GtnServiceImpl -> deleteFeesTaxesByInvg");
		gtnBillingService.deleteFeesTaxesByInvg(invoiceGroupId, updateUser);
	}
	
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	@Override
	public Map<Integer, List<GtnDeductionDto>>  calculateGtnDeductions(final Long invoiceGroupId, final Integer updateUser, String payDate) throws Exception {
		logger.info("GtnServiceImpl -> calculateGtnDeductions");
		return deductionService.calculateGtnDeductions(invoiceGroupId, payDate,updateUser);
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW) 
	public boolean calculatedEorTaxes(final Integer eorId, final Long invoiceGroupId, final String payDate, 
			Map<Integer, List<GtnDeductionDto>> deductionList, Map<String, MtdLocalTaxLimitData> mtdLocalTaxLimitData, final Integer updateUser) throws Exception {
		logger.info("GtnServiceImpl -> calculatedEorTaxes");
		return eorTaxService.processEmployees(eorId, invoiceGroupId, payDate, deductionList, mtdLocalTaxLimitData, updateUser);
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW) 
	public boolean calculatedBillingTaxes(final Integer eorId, final Long invoiceGroupId, final String payDate, 
			Map<Integer, List<GtnDeductionDto>> deductionList, Map<String, MtdLocalTaxLimitData> mtdLocalTaxLimitData, final Integer updateUser) throws Exception {
		logger.info("GtnServiceImpl -> calculatedBillingTaxes");
		return billingTaxService.processEmployees(eorId, invoiceGroupId, payDate, deductionList, mtdLocalTaxLimitData, updateUser);
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW) 
	public boolean calculatedWorkersComp(final Integer eorId, final Long invoiceGroupId, final String payDate, final Integer updateUser) throws Exception {
		logger.info("GtnServiceImpl -> calculatedWorkersComp");
		return workersCompensationBillingService.processEmployees(invoiceGroupId, payDate, eorId, updateUser);
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void updateTaxIdsByInvoiceGroup(final Long invoiceGroupId, final Integer updateUser) throws Exception {
		logger.info("GtnServiceImpl -> updateTaxIdsByInvoiceGroup");
		preInvoiceAuditDao.updateTaxIdsByInvoiceGroup(invoiceGroupId, updateUser);
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public PostGtnDto runPostGtnByInvoiceGroupId(PostGtnDto postGtnDto) throws Exception {
		logger.info("GtnServiceImpl -> runPostGtnByInvoiceGroupId");
		return preInvoiceAuditDao.runPostGtnByInvoiceGroupId(postGtnDto);
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public PostGtnDto runProrateBillingProcess(PostGtnDto postGtnDto) throws Exception {
		logger.info("GtnServiceImpl -> runProrateBillingProcess");
		return preInvoiceAuditDao.runSplitBillingByInvGroup(postGtnDto);
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW) 
	public void deleteInvoiceMessage(Long invoiceGroupId) throws Exception {
		preInvoiceAuditDao.deleteInvoiceMessage(invoiceGroupId);
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW) 
	public GtnBatchInfoDto getBatchInfo(final Long batchId) throws Exception {
		logger.info("GtnServiceImpl -> getBatchInfo");
		return gtnCalculationService.getBatchInfo(batchId);
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void createPaySheetsByInvoiceGroup(final Long invoiceGroupId, final Integer updateUser, final String payDate) throws Exception {
		logger.info("GtnServiceImpl -> createPaySheetsByInvoiceGroup");
		preInvoiceAuditDao.createPaySheetsByInvoiceGroup(invoiceGroupId, updateUser, payDate);
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void updateInvoiceGroupStatus(final Long invoiceGroupId, final Integer updateUser, final String payDate, final String status, int isFinalized) throws Exception {
		logger.info("GtnServiceImpl -> updateInvoiceGroupStatus");
		InvoiceGroup ig = getEntityById(InvoiceGroup.class, invoiceGroupId);
		ig.setUpdateCount(ig.getUpdateCount() + 1);
		ig.setUpdatedBy(updateUser);
		ig.setStatus(status);
		ig.setPayDate(payDate);
		ig.setIsFinalized(isFinalized);
		
		if (isFinalized == 1) {
			ig.setFinalizedDate(DateUtil.getFullDate());
		} else {
			ig.setFinalizedDate(null);
		}
		preInvoiceAuditDao.saveOrUpdateInvoiceGroup(ig);
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public boolean processFeeOnTaxes(final Long invoiceGroupId, final Integer clientId, final Integer eorId, final String payDate, final Integer updateUser) throws Exception {
		logger.info("GtnServiceImpl -> processFeeOnTaxes");
		return gtnBillingService.processFeeOnTaxes(invoiceGroupId, clientId, eorId, payDate, updateUser);
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public boolean processFeesOnWComp(final Long invoiceGroupId, final Integer clientId, final Integer eorId, final String payDate, final Integer updateUser) throws Exception {
		logger.info("GtnServiceImpl -> processFeesOnWComp");
		return gtnBillingService.processFeesOnWComp(invoiceGroupId, clientId, eorId, payDate, updateUser);
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public boolean processFeeOnGross(final Long invoiceGroupId, final Integer clientId, final Integer eorId, final String payDate, final Integer updateUser) throws Exception {
		logger.info("GtnServiceImpl -> processFeeOnGross");
		return gtnBillingService.processFeeOnGross(invoiceGroupId, clientId, eorId, payDate, updateUser);
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public boolean processFeeOnFringes(final Long invoiceGroupId, final Integer clientId, final Integer eorId, final String payDate, final Integer updateUser) throws Exception {
		logger.info("GtnServiceImpl -> processFeeOnFringes");
		return gtnBillingService.processFeeOnFringes(invoiceGroupId, clientId, eorId, payDate, updateUser);
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public boolean processBatchLevelFee(final Long invoiceGroupId, final Integer clientId, final Integer eorId, final String payDate, final Integer updateUser) throws Exception {
		logger.info("GtnServiceImpl -> processBatchLevelFee");
		return gtnBillingService.processBatchLevelFee(invoiceGroupId, clientId, eorId, payDate, updateUser);
		
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void deleteTimecardDeductionsByInvoiceGroup(Long invoiceGroupId, Integer updateUser) throws Exception {
		deductionService.deleteTimecardDeductionsByInvoiceGroup(invoiceGroupId, updateUser);
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void saveEmployeeCheck(List<GtnEmployeePaymentDto> employeeChecks) throws Exception {
		logger.info("saveEmployeeCheck - Started");
		for (GtnEmployeePaymentDto gtnEmployeePaymentDto : employeeChecks) {
			Payment payment = new Payment();
			
			payment.setPaySheetId(gtnEmployeePaymentDto.getPaySheetId());
			payment.setPaymentType(gtnEmployeePaymentDto.getPaymentType());
			payment.setPaymentStatus(gtnEmployeePaymentDto.getPaymentStatus());
			payment.setPaymentNumber(gtnEmployeePaymentDto.getPaymentNumber());
			payment.setAmount(gtnEmployeePaymentDto.getNetAmount());
			payment.setCheckNumber("");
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
			
			gtnCalculationDao.savePayment(payment);
			logger.info("saveEmployeeCheck - Completed");
		}
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void deleteEmployeeCheckPayments(final Long invoiceGroupId) throws Exception {
		logger.info("GtnServiceImpl -> deleteEmployeeCheck");
		gtnCalculationDao.deleteEmployeeCheckPayments(invoiceGroupId);
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void updatePaySheetNet(final Long paySheetId, BigDecimal netAmount, int updateUser) throws Exception {
		logger.info("GtnServiceImpl -> updatePaySheetNet");
		gtnCalculationDao.updatePaySheet(paySheetId, netAmount, updateUser);
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void saveOrUpdateMinorTrustFunds(Long invoiceGroupId, String payDate, Integer updateUser) throws Exception {
		logger.info("GtnServiceImpl -> saveOrUpdateMinorTrustFunds");
		gtnCalculationDao.saveOrUpdateMinorTrustFunds(invoiceGroupId, payDate, updateUser);
	}


	@Override
	public String reIssueChecks(Long invoiceGroupId, String payDate, Integer updateUser) {
		logger.info("GtnServiceImpl -> reIssueChecks");
		return gtnCalculationDao.reIssueChecks(invoiceGroupId, payDate, updateUser);
	}	
	@Override
	public Map<String, MtdLocalTaxLimitData> getMtdLocalTaxLimitList() {
		logger.info("GtnServiceImpl -> getMtdLocalTaxLimitList");
		List<MtdLocalTaxLimitData> mtdLocalTaxList = gtnCalculationDao.getMtdLocalTaxLimitList();;
		
		Map<String, MtdLocalTaxLimitData> mtdLocalTaxLimitMap = new HashMap<String, MtdLocalTaxLimitData>();
		
		for (MtdLocalTaxLimitData mtdLocalTaxLimitData : mtdLocalTaxList) {
			mtdLocalTaxLimitMap.put(mtdLocalTaxLimitData.getOptTaxType(), mtdLocalTaxLimitData);
		}
		
		return mtdLocalTaxLimitMap;
	}

	
	@Override
	public void createNegativesForAdjustments(Long invoiceGroupId, Integer updateUser) throws Exception {
		logger.info("GtnServiceImpl -> createNegativesForAdjustments");
		String message = gtnCalculationDao.createNegativesForAdjustments(invoiceGroupId, updateUser);
		if(message != null && !message.trim().isEmpty()) {
			throw new Exception("Negative Adjustment Error: " + message);
		}
	}

	@Override
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public void processInvoiceGroupAdjustments(Long invoiceGroupId) throws Exception {
		logger.info("GtnServiceImpl -> processInvoiceGroupAdjustments");
		List<AdjustmentDto> adjustments;
		try {
			adjustments = gtnCalculationDao.getAdjustmentList(invoiceGroupId);
			if (adjustments != null && adjustments.size() > 0) {
				int previousEorEmployeeId = adjustments.get(0).getEorEmployeeId();
				boolean eorTaxesYtdLoaded = false;
				boolean billingTaxesYtdLoaded = false;
				GtnGrossData eorTaxes = new GtnGrossData();
				GtnGrossData billingTaxes = new GtnGrossData();
				
				eorTaxes.setInvoiceGroupId(invoiceGroupId);
				eorTaxes.setPayDate(DateUtil.getCurrentDate());
				billingTaxes.setInvoiceGroupId(invoiceGroupId);
				billingTaxes.setPayDate(DateUtil.getCurrentDate());
				
				for (AdjustmentDto adjustment : adjustments) {
					if (previousEorEmployeeId != adjustment.getEorEmployeeId()) {
						previousEorEmployeeId = adjustment.getEorEmployeeId();
						eorTaxesYtdLoaded = false;
						billingTaxesYtdLoaded = false;
					}
					loadYtd(adjustment, eorTaxes, billingTaxes, eorTaxesYtdLoaded, billingTaxesYtdLoaded);
					BigDecimal diff = BigDecimal.ZERO;
					if (adjustment.getRowType().equals("EORTAX")) {
						diff = getDiff(eorTaxes, adjustment.getRowTableType(), adjustment.getYtdLimit());
						updateAdjustmentTaxes(eorTaxes, invoiceGroupId, adjustment, diff);
					} else if (adjustment.getRowType().equals("BILLTAX")) {
						diff = getDiff(billingTaxes, adjustment.getRowTableType(), adjustment.getYtdLimit());
						updateAdjustmentTaxes(billingTaxes, invoiceGroupId, adjustment, diff);
					}
				}
			}
		} catch (Exception e) {
			logger.error(e.getLocalizedMessage());
			e.printStackTrace();
			throw e;
		}
	}


	private void updateAdjustmentTaxes(GtnGrossData taxes, Long invoiceGroupId, AdjustmentDto adjustment, BigDecimal diff) {
		AdjustmentDto adjustmentTax = new AdjustmentDto();
		try {
			adjustmentTax.setRowId(adjustment.getRowId());
			//sqlRow.setUpdate_count(input.getUpdateCount());									 
			adjustmentTax.setTaxable(adjustment.getTaxable());
			adjustmentTax.setCalculatedOn(adjustment.getCalculatedOn());
			adjustmentTax.setAmount(adjustment.getAmount());
			BigDecimal rate = BigDecimal.ZERO;

			if (adjustment.getTaxRate().compareTo(BigDecimal.ZERO) != 0) {
				
				rate = adjustment.getTaxRate().abs().divide(new BigDecimal("100.00"),  6, RoundingMode.HALF_UP);
				
			}
			else {
				
				if ((adjustment.getAmount().compareTo(BigDecimal.ZERO) != 0) 
				  && (adjustment.getCalculatedOn().compareTo(BigDecimal.ZERO) != 0)) {
					
					rate = adjustment.getAmount().abs().divide(adjustment.getCalculatedOn().abs(),  6, RoundingMode.HALF_UP);
				
				}
				
			}

			if (diff.compareTo(BigDecimal.ZERO) == 0) {
				
				if (adjustment.getTaxable().compareTo(adjustment.getCalculatedOn()) == 0) {

		        	//Nothing to do
					
				}
				else {
					
					//Should only happen when Adjustments have been processed "out of order"
					adjustmentTax.setCalculatedOn(adjustment.getTaxable());
					adjustmentTax.setAmount((adjustment.getTaxable().multiply(rate)).setScale(2, RoundingMode.HALF_UP));
					
				}

			}
			else {

				//if (diff.compareTo(input.getBDCalculatedOn().abs()) >= 0) {
				if (diff.compareTo(adjustment.getTaxable().abs()) >= 0) {

					if (taxes.getOverWageBase().compareTo(BigDecimal.ZERO) > 0) {
						
						if (adjustment.getTaxable().abs().compareTo(taxes.getOverWageBase()) < 0) {
							
							adjustmentTax.setCalculatedOn(adjustment.getTaxable());
							
						}
						else {
							
							adjustmentTax.setCalculatedOn(taxes.getOverWageBase().negate());
							
						}

						adjustmentTax.setAmount((((adjustmentTax.getCalculatedOn()).abs().multiply(rate).setScale(2, RoundingMode.HALF_UP)).negate()));

					}
					else {
						
						adjustmentTax.setCalculatedOn(BigDecimal.ZERO);
						adjustmentTax.setAmount(BigDecimal.ZERO);
						
					}
					
				}
				else {
					
			        if (diff.compareTo(adjustment.getTaxable().abs().subtract(adjustment.getCalculatedOn().abs())) == 0) {
			        	
			        	//Nothing to do
			        	//return rc;
			        	
			        }
			        else {

						if (diff.compareTo(adjustment.getCalculatedOn().abs()) <= 0) {

							adjustmentTax.setCalculatedOn(((adjustment.getCalculatedOn().abs().subtract(diff)).negate()));

						}
						else {

							adjustmentTax.setCalculatedOn(((adjustment.getTaxable().abs().subtract(diff)).negate()));

						}
						
						if (adjustmentTax.getCalculatedOn().abs().compareTo(adjustmentTax.getTaxable().abs()) > 0) {
							
							adjustmentTax.setCalculatedOn(adjustmentTax.getTaxable());
							
						}
						
						adjustmentTax.setAmount((((adjustmentTax.getCalculatedOn().abs().multiply(rate)).setScale(2, RoundingMode.HALF_UP)).negate()));
			        	
			        }
					
				}
				
			}
			
			GtnYtdTaxGrossDto adjustedYtdTaxes = new GtnYtdTaxGrossDto();
			adjustedYtdTaxes.setTaxType(adjustment.getRowTableType());
			adjustedYtdTaxes.setIsSupplemental(adjustment.getIsSupplementalPay());
			if (adjustment.getRowTableType().substring(0, 2).equals(STR_ZERO)) {
				// FED TAX
				if (TAX_CODE_FIT.equals(adjustment.getRowTableType())) {
					adjustedYtdTaxes.setAmount(taxes.getYtdFitTaxes().add(adjustmentTax.getAmount()));
					adjustedYtdTaxes.setTaxable(taxes.getYtdFitWages().add(adjustmentTax.getTaxable()));
					adjustedYtdTaxes.setCalculatedOn(taxes.getYtdFitCalculatedOn().add(adjustmentTax.getCalculatedOn()));
				} else if (TAX_CODE_FUTA.equals(adjustment.getRowTableType())) {
					
					adjustedYtdTaxes.setAmount(taxes.getYtdErFutaTaxes().add(adjustmentTax.getAmount()));
					adjustedYtdTaxes.setTaxable(taxes.getYtdErFutaWages().add(adjustmentTax.getTaxable()));
					adjustedYtdTaxes.setCalculatedOn(taxes.getYtdErFutaCalculatedOn().add(adjustmentTax.getCalculatedOn()));
					
				} else if (TAX_CODE_FUTA_SUPP.equals(adjustment.getRowTableType())) {
					
					adjustedYtdTaxes.setAmount(taxes.getYtdErFutaSupTaxes().add(adjustmentTax.getAmount()));
					adjustedYtdTaxes.setTaxable(taxes.getYtdErFutaSupWages().add(adjustmentTax.getTaxable()));
					adjustedYtdTaxes.setCalculatedOn(taxes.getYtdErFutaSupCalculatedOn().add(adjustmentTax.getCalculatedOn()));
					
				} else if (adjustment.getRowTableType().contains(STR_FICA)) {
					
					if (TAX_CODE_FICA.equals(adjustment.getRowTableType())) {
						adjustedYtdTaxes.setAmount(taxes.getYtdFicaTaxes().add(adjustmentTax.getAmount()));
						adjustedYtdTaxes.setTaxable(taxes.getYtdFicaWages().add(adjustmentTax.getTaxable()));
						adjustedYtdTaxes.setCalculatedOn(taxes.getYtdFicaCalculatedOn().add(adjustmentTax.getCalculatedOn()));
					} else {
						adjustedYtdTaxes.setAmount(taxes.getYtdErFicaTaxes().add(adjustmentTax.getAmount()));
						adjustedYtdTaxes.setTaxable(taxes.getYtdErFicaWages().add(adjustmentTax.getTaxable()));
						adjustedYtdTaxes.setCalculatedOn(taxes.getYtdErFicaCalculatedOn().add(adjustmentTax.getCalculatedOn()));
					}
					
				} else if (adjustment.getRowTableType().contains(STR_MEDI)) {
					
					if (TAX_CODE_MEDICARE.equals(adjustment.getRowTableType())) {
						adjustedYtdTaxes.setAmount(taxes.getYtdMediTaxes().add(adjustmentTax.getAmount()));
						adjustedYtdTaxes.setTaxable(taxes.getYtdMediWages().add(adjustmentTax.getTaxable()));
						adjustedYtdTaxes.setCalculatedOn(taxes.getYtdMediCalculatedOn().add(adjustmentTax.getCalculatedOn()));
					} else if (TAX_CODE_MEDICARE2.equals(adjustment.getRowTableType())) {
						adjustedYtdTaxes.setAmount(taxes.getYtdMedi2Taxes().add(adjustmentTax.getAmount()));
						adjustedYtdTaxes.setTaxable(taxes.getYtdMedi2Wages().add(adjustmentTax.getTaxable()));
						adjustedYtdTaxes.setCalculatedOn(taxes.getYtdMedi2CalculatedOn().add(adjustmentTax.getCalculatedOn()));
					} else {
						adjustedYtdTaxes.setAmount(taxes.getYtdErMediTaxes().add(adjustmentTax.getAmount()));
						adjustedYtdTaxes.setTaxable(taxes.getYtdErMediWages().add(adjustmentTax.getTaxable()));
						adjustedYtdTaxes.setCalculatedOn(taxes.getYtdErMediCalculatedOn().add(adjustmentTax.getCalculatedOn()));
					}
				} 
			} else {
				// STATE TAx
				GtnGrossYtdData currentYtdTaxes = taxes.getYtdStateTaxGross().get(adjustment.getRowTableType());
				adjustedYtdTaxes.setAmount(currentYtdTaxes.getTaxes().add(adjustmentTax.getAmount()));
				adjustedYtdTaxes.setTaxable(currentYtdTaxes.getTaxable().add(adjustmentTax.getTaxable()));
				adjustedYtdTaxes.setCalculatedOn(currentYtdTaxes.getCalculatedOn().add(adjustmentTax.getCalculatedOn()));
			}
				
			
			
			
			//Adjust YTD - Ticket #2723
			gtnCalculationService.addYtdGrossForEmployee(taxes, adjustedYtdTaxes);
			
			if (((diff.compareTo(BigDecimal.ZERO) == 0) 
			  && (adjustment.getTaxable().compareTo(adjustment.getCalculatedOn()) == 0) 
			  && (adjustment.getCalculatedOn().compareTo(adjustmentTax.getCalculatedOn()) == 0)) 
	        || (diff.compareTo(adjustment.getTaxable().abs().subtract(adjustment.getCalculatedOn().abs())) == 0)) {
	        	
	        	//Nothing to do
	        	return ;
	        	
	        }

			if (adjustment.getRowType().equals("EORTAX")) {
				
				//Update Negative Adjustment row with modified amounts
				gtnCalculationDao.updateEorTax(adjustmentTax);
				
			}
			else {
				
				//Update Negative Adjustment row with modified amounts
				gtnCalculationDao.updateBillingTax(adjustmentTax);
			}
			
		
		} catch (Exception e) {
			logger.error(e.getMessage());
			e.printStackTrace();
		}
	}


	private BigDecimal getDiff(GtnGrossData taxes, String taxType, BigDecimal ytdLimit) {
		BigDecimal overWageBase = BigDecimal.ZERO;
		
		if (taxType.substring(0, 2).equals("00")) {
			
			//Federal Taxes
			if (taxType.equals("00-000-0000-FIT-000")) {

				//No Cut-Off
				taxes.setOverWageBase(overWageBase);
				return BigDecimal.ZERO;

			}
			else {
				
				if (taxType.equals("00-000-0000-ER_FUTA-000")) {

					//if (pcd.getYtdERFUTACalculatedOn().abs().compareTo(ytdLimit) <= 0) {
					if (taxes.getYtdErFutaCalculatedOn().abs().compareTo(ytdLimit) < 0) {
						taxes.setOverWageBase(overWageBase);
						return taxes.getYtdErFutaWages().abs().subtract(taxes.getYtdErFutaCalculatedOn().abs());
						
					}
					else {
						
						overWageBase = taxes.getYtdErFutaCalculatedOn().abs().subtract(ytdLimit);
						taxes.setOverWageBase(overWageBase);
						return taxes.getYtdErFutaWages().abs().subtract(ytdLimit);
						
					}

				}
				else {
					
					if (taxType.equals("00-000-0000-ER_FUTA-SUP")) {

						//if (pcd.getYtdERFUTASupCalculatedOn().abs().compareTo(ytdLimit) <= 0) {
						if (taxes.getYtdErFutaSupCalculatedOn().abs().compareTo(ytdLimit) < 0) {
							taxes.setOverWageBase(overWageBase);
							return taxes.getYtdErFutaSupWages().abs().subtract(taxes.getYtdErFutaSupCalculatedOn().abs());
							
						}
						else {
							
							overWageBase = taxes.getYtdErFutaSupCalculatedOn().abs().subtract(ytdLimit);
							taxes.setOverWageBase(overWageBase);
							return taxes.getYtdErFutaSupWages().abs().subtract(ytdLimit);
							
						}

					}
					else {
						
						if (taxType.contains("FICA-")) {
							
							if (taxType.equals("00-000-0000-FICA-000")) {

								//if (pcd.getYtdFICACalculatedOn().abs().compareTo(ytdLimit) <= 0) {
								if (taxes.getYtdFicaCalculatedOn().abs().compareTo(ytdLimit) < 0) {
									taxes.setOverWageBase(overWageBase);
									return taxes.getYtdFicaWages().abs().subtract(taxes.getYtdFicaCalculatedOn().abs());
									
								}
								else {
									
									overWageBase = taxes.getYtdFicaCalculatedOn().abs().subtract(ytdLimit);
									taxes.setOverWageBase(overWageBase);
									return taxes.getYtdFicaWages().abs().subtract(ytdLimit);
									
								}
								
							}
							else {

								//if (pcd.getYtdERFICACalculatedOn().abs().compareTo(ytdLimit) <= 0) {
								if (taxes.getYtdErFicaCalculatedOn().abs().compareTo(ytdLimit) < 0) {
									taxes.setOverWageBase(overWageBase);
									return taxes.getYtdErFicaWages().abs().subtract(taxes.getYtdErFicaCalculatedOn().abs());
									
								}
								else {
									
									overWageBase = taxes.getYtdErFicaCalculatedOn().abs().subtract(ytdLimit);
									taxes.setOverWageBase(overWageBase);
									return taxes.getYtdErFicaWages().abs().subtract(ytdLimit);
									
								}
								
							}

						}
						else {
							
							if (taxType.contains("MEDI-")) {

								//No Cut-Off
								taxes.setOverWageBase(overWageBase);
								return BigDecimal.ZERO;

							}
							else {
								
								//Unknown Federal Tax!
								
							}
							
						}
						
					}
					
				}
				
			}
			
		}
		else {
					GtnGrossYtdData stateTax = taxes.getYtdStateTaxGross().get(taxType);
					//Tax found
					//if (ytdCalculatedOn[j].abs().compareTo(ytdLimit) <= 0) {
					if (stateTax.getCalculatedOn().abs().compareTo(ytdLimit) < 0) {
						taxes.setOverWageBase(overWageBase);
						return stateTax.getTaxable().abs().subtract(stateTax.getCalculatedOn().abs());
						
					}
					else {
						
						overWageBase = stateTax.getCalculatedOn().abs().subtract(ytdLimit);
						taxes.setOverWageBase(overWageBase);
						return stateTax.getTaxable().abs().subtract(ytdLimit);
						
					}
			}
			
		taxes.setOverWageBase(overWageBase);
		return BigDecimal.ZERO;
	}


	private void loadYtd(AdjustmentDto adjustment, GtnGrossData eorTaxes, GtnGrossData billingTaxes, boolean eorTaxesYtdLoaded, boolean billingTaxesYtdLoaded) {
		logger.info("GtnServiceImpl -> loadYtd");
		if (adjustment.getRowType().equals("EORTAX")) {
			
			if (!eorTaxesYtdLoaded) {

				eorTaxes.setEorId(adjustment.getEorId());
				eorTaxes.setEorEmployeeId(adjustment.getEorEmployeeId());
				gtnCalculationService.loadEorEmployeeYtdGross(eorTaxes, true);							
				eorTaxesYtdLoaded = true;
				
			}
			
		}
		else {

			if (adjustment.getRowType().equals("BILLTAX")) {
				
				if (!billingTaxesYtdLoaded) {
					
					billingTaxes.setEorId(adjustment.getEorId());
					billingTaxes.setEorEmployeeId(adjustment.getEorEmployeeId());

					gtnCalculationService.loadEorEmployeeBillingYtdGross(billingTaxes, true);						
					billingTaxesYtdLoaded = true;
					
				}
				
			}
			
		}
	}
}
