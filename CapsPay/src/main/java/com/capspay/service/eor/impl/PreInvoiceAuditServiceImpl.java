package com.capspay.service.eor.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static com.capspay.utils.GtnConstants.ERRORED;
import static com.capspay.utils.GtnConstants.PROCESSED;
import static com.capspay.utils.GtnConstants.RUNNING;

import java.util.ArrayList;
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
import com.capspay.dto.common.NoteDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.dto.gtn.GtnBatchInfoDto;
import com.capspay.dto.gtn.GtnDeductionDto;
import com.capspay.dto.gtn.MtdLocalTaxLimitData;
import com.capspay.dto.gtn.PostGtnDto;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.eor.PreInvoiceAuditService;
import com.capspay.service.gtn.GtnGarnishmentService;
import com.capspay.service.gtn.GtnPaymentService;
import com.capspay.service.gtn.GtnService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.utils.DateUtil;


@Transactional (propagation = Propagation.REQUIRED, timeout = 2400)
@Service(value = "preInvoiceAuditService")
public class PreInvoiceAuditServiceImpl extends ConcurrencyControllServiceUtility implements PreInvoiceAuditService {

	private static final Logger logger = LoggerFactory.getLogger(PreInvoiceAuditServiceImpl.class);

	@Autowired
	PreInvoiceAuditDao preInvoiceAuditDao;

	@Autowired
	GtnService gtnService;
	
	@Autowired
	GtnPaymentService paymentService;
	
	@Autowired
	SubmitReportService submitReportService;
	
	@Autowired
	GtnGarnishmentService garnishmentService;

	@Override
	public List<PreInvoiceAuditDto> getPreInvoiceAuditList(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit, String batchType, String status) throws Exception {
		logger.info("PreInvoiceAuditServiceImpl -> getPreInvoiceAuditList");
		try {
			List<PreInvoiceAuditDto> preInvoiceList = preInvoiceAuditDao.getPreInvoiceAuditList(eorId, invoiceGroupId, invoiceNumber, batchId, officeId, clientId, projectId, loginUserId, searchStartDate, searchEndDate, pageOffset, pageLimit, batchType, status);
			return preInvoiceList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public Integer updateDueDateOfInvoiceGroup(String payDate, Integer updateUser, Long invoiceGroupId) throws Exception {
		logger.info("PreInvoiceAuditServiceImpl -> getPreInvoiceAuditList");
		try {
			return this.preInvoiceAuditDao.updateDueDateOfInvoiceGroup(payDate, updateUser, invoiceGroupId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public PreInvoiceAuditDto unconsolidateInvoiceGroup(Long invoiceGroupId, Integer updateUser,Integer procedureReturnCode, String process) throws Exception {
		logger.info("PreInvoiceAuditServiceImpl -> unconsolidateInvoiceGroup");
		PreInvoiceAuditDto preInvoiceAuditDto = new PreInvoiceAuditDto();
		Integer returnCode = 0;
		try {
			if (process.equals("finalize")) {
				returnCode =  this.preInvoiceAuditDao.finalizeInvoiceGroup(invoiceGroupId, updateUser, procedureReturnCode);
				if (returnCode == 1) {
				} 
			} else if (process.equals("unConsolidate")){
				returnCode = this.preInvoiceAuditDao.unConsolidateInvoiceGroup(invoiceGroupId, updateUser, procedureReturnCode);
			}
			return preInvoiceAuditDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public List<TimeCardMessageDto> getMessagesOrWarnings(Long invoiceGroupId) throws Exception {
		logger.info("PreInvoiceAuditServiceImpl -> getMessagesOrWarnings");
		try {
			return this.preInvoiceAuditDao.getMessagesOrWarnings(invoiceGroupId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public List<NoteDto> getInvoiceNotes(Long invoiceGroupId) throws Exception {
		logger.info("PreInvoiceAuditServiceImpl -> getInvoiceNotes");
		try {
			return this.preInvoiceAuditDao.getInvoiceNotes(invoiceGroupId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public Integer getPreInvoiceAuditListCount(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit, String batchType, String status) {
		logger.info("PreInvoiceAuditServiceImpl -> getPreInvoiceAuditListCount");
		return this.preInvoiceAuditDao.getPreInvoiceAuditListCount(eorId, invoiceGroupId, invoiceNumber, batchId, officeId, clientId, projectId, loginUserId, searchStartDate, searchEndDate, pageOffset, pageLimit, batchType, status);
	}
	
	
	
	@Override
	@Transactional (propagation = Propagation.REQUIRED, timeout = 2400)
	public PreInvoiceAuditDto performGtnProcess(Long batchId, Integer updateUser) throws Exception {
		int isFinalized = 0;
		// Check whether invoice group is already assigned. If not create invoice group, invoice #, invoice
		GtnBatchInfoDto batchInfo = gtnService.getBatchInfo(batchId);
		
		batchInfo = gtnService.createInvoiceGroup(batchId, updateUser, DateUtil.getCurrentDate());
		Long invoiceGroupId = batchInfo.getInvoiceGroupId();
		
		final String payDate = DateUtil.getCurrentDate();
		
		
		PreInvoiceAuditDto result = new PreInvoiceAuditDto();
		result.setInvoiceGroupId(invoiceGroupId);
		result.setClientId(batchInfo.getClientId());
		result.setEorId(batchInfo.getEorId());
		result.setPayDate(payDate);
		
		if ("Reissue-Checks".equalsIgnoreCase(batchInfo.getBatchType())) {
			result.setStatus(gtnService.reIssueChecks(invoiceGroupId, payDate, updateUser));
			isFinalized = 1;
		} else {
			gtnService.createPaySheetsByInvoiceGroup(invoiceGroupId, updateUser, payDate);
			if ("Adjustment".equalsIgnoreCase(batchInfo.getBatchType())) {
				try {
					gtnService.createNegativesForAdjustments(invoiceGroupId, updateUser);
					
					if (!batchInfo.getAdjustmentType().equalsIgnoreCase("CUSTOMER_VOID")) {
						gtnService.processInvoiceGroupAdjustments(invoiceGroupId, updateUser);
					}
				} catch (Exception e) {
					e.printStackTrace();
					result.setStatus(ERRORED);
					gtnService.updateInvoiceGroupStatus(batchInfo.getInvoiceGroupId(), updateUser, payDate, result.getStatus(), isFinalized);
					return result;
				}
			}
			
			if (StringUtils.isBlank(batchInfo.getAdjustmentType()) || !batchInfo.getAdjustmentType().equalsIgnoreCase("CUSTOMER_VOID")) {
				result.setStatus(runGtn(batchInfo.getClientId(), invoiceGroupId, batchInfo.getEorId(), updateUser, payDate, 0));
			} else {
				if (batchInfo.getAdjustmentType().equalsIgnoreCase("CUSTOMER_VOID")) {
					// Create offsetting deduction and recoup
					gtnService.processVoidAdjustments(invoiceGroupId, updateUser, batchInfo.getVoidType(), batchInfo.getIsNetReturned());
				}
				result.setStatus(PROCESSED);
			}
		}
		
		if (StringUtils.isBlank(result.getStatus()) || !result.getStatus().equalsIgnoreCase(ERRORED)) {
			runReports(batchInfo.getClientId(), batchInfo.getInvoiceGroupId(), batchInfo.getEorId(), updateUser, payDate, isFinalized);
		}
		
		gtnService.updateInvoiceGroupStatus(batchInfo.getInvoiceGroupId(), updateUser, payDate, result.getStatus(), isFinalized);
		
		return result;
	}
	
	
	@Override
	@Transactional (propagation = Propagation.REQUIRED, timeout = 2400)
	public PreInvoiceAuditDto performConsolidateGtnProcess(String batchIds, String invoiceDate, Integer isOneInvoicePerBatch, Integer updateUser) throws Exception {
		List<Long> batchIdList = new ArrayList<Long>();
		
		if (StringUtils.isBlank(invoiceDate)) {
			invoiceDate = DateUtil.getCurrentDate();
		}
		
		if (DateUtil.parseDate(invoiceDate).before(DateUtil.getFullDate())) {
			invoiceDate = DateUtil.getCurrentDate();
		}
		String[] batchArray = batchIds.split(",");
		for (String strBatchId : batchArray) {
			batchIdList.add(Long.parseLong(strBatchId));
		}
		// Check whether invoice group is already assigned. If not create invoice group, invoice #, invoice
		GtnBatchInfoDto batchInfo = gtnService.createInvoiceGroupForConsolidatedBatches(batchIdList, invoiceDate, isOneInvoicePerBatch, updateUser);
		
		gtnService.createPaySheetsByInvoiceGroup(batchInfo.getInvoiceGroupId(), updateUser, invoiceDate);
				
		
		
		PreInvoiceAuditDto result = new PreInvoiceAuditDto();
		result.setInvoiceGroupId(batchInfo.getInvoiceGroupId());
		result.setClientId(batchInfo.getClientId());
		result.setEorId(batchInfo.getEorId());
		result.setPayDate(invoiceDate);
		
		if ("Adjustment".equalsIgnoreCase(batchInfo.getBatchType())) {
			try {
				gtnService.createNegativesForAdjustments(batchInfo.getInvoiceGroupId(), updateUser);
				
				if (!batchInfo.getAdjustmentType().equalsIgnoreCase("CUSTOMER_VOID")) {
					gtnService.processInvoiceGroupAdjustments(batchInfo.getInvoiceGroupId(), updateUser);
				}
			} catch (Exception e) {
				e.printStackTrace();
				result.setStatus(ERRORED);
				gtnService.updateInvoiceGroupStatus(batchInfo.getInvoiceGroupId(), updateUser, invoiceDate, result.getStatus(), 0);
				return result;
			}
		}
		
		result.setStatus(runGtn(batchInfo.getClientId(), batchInfo.getInvoiceGroupId(), batchInfo.getEorId(), updateUser, invoiceDate, 0));
		
		if (StringUtils.isBlank(result.getStatus()) || !result.getStatus().equalsIgnoreCase(ERRORED)) {
			runReports(batchInfo.getClientId(), batchInfo.getInvoiceGroupId(), batchInfo.getEorId(), updateUser, invoiceDate, 0);
		}
		
		gtnService.updateInvoiceGroupStatus(batchInfo.getInvoiceGroupId(), updateUser, invoiceDate, result.getStatus(), 0);
		
		return result;
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRED, timeout = 2400)
	public PreInvoiceAuditDto performRerunGtnProcess(Integer clientId, Long invoiceGroupId, Integer eorId, Integer updateUser, String payDate) throws Exception {
		if (StringUtils.isBlank(payDate)) {
			payDate = DateUtil.getCurrentDate();
		}
		
		if (DateUtil.parseDate(payDate).before(DateUtil.getFullDate())) {
			payDate = DateUtil.getCurrentDate();
		}
		
		String adjustmentType = gtnService.getAdjustmentType(invoiceGroupId);
		
		PreInvoiceAuditDto result = new PreInvoiceAuditDto();
		
		result.setInvoiceGroupId(invoiceGroupId);
		result.setClientId(clientId);
		result.setEorId(eorId);
		result.setPayDate(payDate);
		gtnService.updateInvoiceGroupStatus(invoiceGroupId, updateUser, payDate, RUNNING, 0);
		
		if (StringUtils.isBlank(adjustmentType) || !adjustmentType.equalsIgnoreCase("CUSTOMER_VOID")) {
			result.setStatus(runGtn(clientId, invoiceGroupId, eorId, updateUser, payDate, 0));
		} else {
			result.setStatus(PROCESSED);
		}
		
		if (StringUtils.isBlank(result.getStatus()) || !result.getStatus().equalsIgnoreCase(ERRORED)) {
			runReports(clientId, invoiceGroupId, eorId, updateUser, payDate, 0);
		}
		
		gtnService.updateInvoiceGroupStatus(invoiceGroupId, updateUser, payDate, result.getStatus(), 0);
		return result;
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRED, timeout = 2400)
	public PreInvoiceAuditDto finalizeInvoiceGroup(Integer clientId, Long invoiceGroupId, Integer eorId, Integer updateUser, String payDate) throws Exception {
		if (StringUtils.isBlank(payDate)) {
			payDate = DateUtil.getCurrentDate();
		}
		
		if (DateUtil.parseDate(payDate).before(DateUtil.getFullDate())) {
			payDate = DateUtil.getCurrentDate();
		}
		
		String adjustmentType = gtnService.getAdjustmentType(invoiceGroupId);
		
		PreInvoiceAuditDto result = new PreInvoiceAuditDto();
		
		result.setInvoiceGroupId(invoiceGroupId);
		result.setClientId(clientId);
		result.setEorId(eorId);
		result.setPayDate(payDate);
		gtnService.updateInvoiceGroupStatus(invoiceGroupId, updateUser, payDate, RUNNING, 1);
		
		if (StringUtils.isBlank(adjustmentType) || !adjustmentType.equalsIgnoreCase("CUSTOMER_VOID")) {
			result.setStatus(runGtn(clientId, invoiceGroupId, eorId, updateUser, payDate, 1));
		} else {
			result.setStatus(PROCESSED);
		}
		
		if (StringUtils.isBlank(result.getStatus()) || !result.getStatus().equalsIgnoreCase(ERRORED)) {
			runReports(clientId, invoiceGroupId, eorId, updateUser, payDate, 1);
		}
		
		gtnService.updateInvoiceGroupStatus(invoiceGroupId, updateUser, payDate, result.getStatus(), PROCESSED.equalsIgnoreCase(result.getStatus()) ? 1 : 0);
		return result;
	}
	
	public void runReports(Integer clientId, Long invoiceGroupId, Integer eorId, Integer updateUser, String payDate, int isFinalized) throws Exception {
		// Customer void 
		PreInvoiceAuditDto preInvoiceAudit = new PreInvoiceAuditDto();
		preInvoiceAudit.setInvoiceGroupId(invoiceGroupId);
		preInvoiceAudit.setClientId(clientId);
		preInvoiceAudit.setUserId(updateUser.toString());
		preInvoiceAudit.setEorId(eorId);
		preInvoiceAudit.setInvoiceGroupStatus(PROCESSED);
		preInvoiceAudit.setStatus(PROCESSED);
		
		gtnService.saveInvoiceLog(invoiceGroupId, updateUser, "StartInvoiceReports");
		
		submitReportService.generateReports(preInvoiceAudit, true);		
		gtnService.saveInvoiceLog(invoiceGroupId, updateUser, "EndInvoiceReports");
	}
	
	private String runGtn(Integer clientId, Long invoiceGroupId, Integer eorId, Integer updateUser, String payDate, int isFinalized) throws Exception  {
		try {
			
			// Delete old invoice messages
			gtnService.deleteInvoiceMessage(invoiceGroupId);
			
			gtnService.saveInvoiceLog(invoiceGroupId, updateUser, "Tch_Update");
			// Update timecards By InvoiceGroupId
			gtnService.updateTimecardsWithPaySheetId(invoiceGroupId, updateUser);
			
			logger.info("Starting GTN process for invoice group " + invoiceGroupId);
			// Run  Pre-GTN validation
			gtnService.saveInvoiceLog(invoiceGroupId, updateUser, "PreGtn");
			logger.info("pre-gtn stored procedure is started for invoice group " + invoiceGroupId);
			int returnCode = gtnService.runPreGtnByInvoiceGroupId(invoiceGroupId, updateUser, isFinalized);
			
			if (returnCode < 0 ) {
				throw new Exception("PRE GTN Error");
			}
			logger.info("pre-gtn stored procedure is completed for invoice group " + invoiceGroupId);
			
			gtnService.saveInvoiceLog(invoiceGroupId, updateUser, "DeleteTaxes");
			// Delete Fees, EOR/Billing Taxes, Workers Comp, Billable Deductions
			gtnService.deleteFeesTaxesByInvg(invoiceGroupId, updateUser);
			
			// delete GTN deductions
			gtnService.deleteTimecardDeductionsByInvoiceGroup(invoiceGroupId, updateUser);
			
			
			// Calculate new deductions
			gtnService.saveInvoiceLog(invoiceGroupId, updateUser, "CalcDeductions");
			Map<Integer, List<GtnDeductionDto>> deductionList = gtnService.calculateGtnDeductions(invoiceGroupId, updateUser, payDate);  

			Map<String, MtdLocalTaxLimitData> mtdLocalTaxLimitData = gtnService.getMtdLocalTaxLimitList();
			// Calculate EOR Taxes
			gtnService.saveInvoiceLog(invoiceGroupId, updateUser, "CalcEorTaxes");
			if (!gtnService.calculatedEorTaxes(eorId, invoiceGroupId, payDate, deductionList, mtdLocalTaxLimitData, updateUser)) { // only preTax deductions
				return ERRORED;
			}
			
			// Calculate Billing Taxes
			gtnService.saveInvoiceLog(invoiceGroupId, updateUser, "CalcBillingTaxes");
			if (!gtnService.calculatedBillingTaxes(eorId, invoiceGroupId, payDate, deductionList, mtdLocalTaxLimitData, updateUser)) {
				return ERRORED;
			}
			
			// Calculate Workers comp
			gtnService.saveInvoiceLog(invoiceGroupId, updateUser, "CalcWorkersComp");
			if (!gtnService.calculatedWorkersComp(eorId, invoiceGroupId, payDate, updateUser)) {
				return ERRORED;
			}
			
			// Calculate Fees // Add Conditions - isRecalcBilling/billingOK/
			gtnService.saveInvoiceLog(invoiceGroupId, updateUser, "CalcFees");
			if (!gtnService.processFeeOnTaxes(invoiceGroupId, clientId, eorId, payDate, updateUser)) {
				return ERRORED;	
			}

			// Calculate workers comp
			if (!gtnService.processFeesOnWComp(invoiceGroupId, clientId, eorId, payDate, updateUser)) {
				return ERRORED;	
			}

			// Calculate fees on gross amount
			if (!gtnService.processFeeOnGross(invoiceGroupId, clientId, eorId, payDate, updateUser)) {
				return ERRORED;	
			}

			// Calculate fees on fringe amount
			if (!gtnService.processFeeOnFringes(invoiceGroupId, clientId, eorId, payDate, updateUser)) {
				return ERRORED;
			}
			
			// Calculate batch level fees
			if (!gtnService.processBatchLevelFee(invoiceGroupId, clientId, eorId, payDate, updateUser)) {
				return ERRORED;
			}
			
			
			// Update Tax Id for PS_EOR_TAX AND TC_TIMECARD_BILLING_TAX
			gtnService.saveInvoiceLog(invoiceGroupId, updateUser, "UpdateTaxIds");
			gtnService.updateTaxIdsByInvoiceGroup(invoiceGroupId, updateUser);
			
			// Delete old employee payments if any
			gtnService.deleteEmployeeCheckPayments(invoiceGroupId);
			
			// process employee payment
			gtnService.saveInvoiceLog(invoiceGroupId, updateUser, "ProcessPayment");
			if (!paymentService.processEmployeePayments(invoiceGroupId, updateUser)) {
				return ERRORED;
			}
			
			PostGtnDto postGtnDto = new PostGtnDto();
			postGtnDto.setInvoiceGroupId(invoiceGroupId);
			postGtnDto.setUpdateUser(updateUser);
			postGtnDto.setProcedureReturnCode(0);
			postGtnDto.setErrorMessage(EMPTY_STRING);
			
			// Process Minor Trust Funds
			gtnService.saveInvoiceLog(invoiceGroupId, updateUser, "CalcMtf");
			gtnService.saveOrUpdateMinorTrustFunds(invoiceGroupId, payDate, updateUser);
			
			// Process Garnishment 
			gtnService.saveInvoiceLog(invoiceGroupId, updateUser, "CalcGarnishment");
			if (!garnishmentService.processEmployeeGarnishments(invoiceGroupId, payDate, updateUser)) {
				return ERRORED;
			}
			
			
			// RUN PRORATION BILLING / SPLIT GTN BILLING
			gtnService.saveInvoiceLog(invoiceGroupId, updateUser, "CalcProration");
			postGtnDto = gtnService.runProrateBillingProcess(postGtnDto);
			
			if (postGtnDto.getProcedureReturnCode() < 0 ) {
				throw new Exception("Proration billing Error: " + postGtnDto.getErrorMessage());
			}
			
			// Run  POST GTN validation
			postGtnDto = new PostGtnDto();
			postGtnDto.setInvoiceGroupId(invoiceGroupId);
			postGtnDto.setIsFinalized(isFinalized);
			postGtnDto.setUpdateUser(updateUser);
			postGtnDto.setProcedureReturnCode(0);
			postGtnDto.setErrorMessage(EMPTY_STRING);
			gtnService.saveInvoiceLog(invoiceGroupId, updateUser, "PostGtn");
			postGtnDto = gtnService.runPostGtnByInvoiceGroupId(postGtnDto);
			
			if (postGtnDto.getProcedureReturnCode() < 0 ) {
				throw new Exception("POST GTN Error: " + postGtnDto.getErrorMessage());
			}
			
			logger.info("-------------------------------------------------------");
			logger.info("Completed GTN process for invoice group " + invoiceGroupId);
			logger.info("-------------------------------------------------------");

			
			return PROCESSED;
		} catch (Exception e) {
			e.printStackTrace();
			
		}
		return ERRORED;
	}
	
	
	@Override
	public void updateTimecardGrossDefaults(Long batchId) {
		logger.info("PreInvoiceAuditServiceImpl -> updateTimecardGrossDefaults");
		this.preInvoiceAuditDao.updateTimecardGrossDefaults(batchId);
		
	}
	
	public void setPreInvoiceAuditDao(PreInvoiceAuditDao preInvoiceAuditDao) {
		this.preInvoiceAuditDao = preInvoiceAuditDao;
	}
}
