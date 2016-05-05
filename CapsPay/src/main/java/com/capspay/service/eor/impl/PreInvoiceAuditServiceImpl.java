package com.capspay.service.eor.impl;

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
import com.capspay.dao.projects.BatchDao;
import com.capspay.dto.common.NoteDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.dto.gtn.GtnBatchInfoDto;
import com.capspay.dto.gtn.GtnDeductionDto;
import com.capspay.dto.gtn.PostGtnDto;
import com.capspay.model.gtn.Invoice;
import com.capspay.model.gtn.InvoiceGroup;
import com.capspay.model.projects.Batch;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.eor.PreInvoiceAuditService;
import com.capspay.service.gtn.GtnBillingService;
import com.capspay.service.gtn.GtnBillingTaxService;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.service.gtn.GtnDeductionService;
import com.capspay.service.gtn.GtnEorTaxService;
import com.capspay.service.gtn.WorkersCompensationBillingService;
import com.capspay.utils.DateUtil;

@Transactional
@Service(value = "preInvoiceAuditService")
public class PreInvoiceAuditServiceImpl extends ConcurrencyControllServiceUtility implements PreInvoiceAuditService {

	private static final Logger logger = LoggerFactory.getLogger(PreInvoiceAuditServiceImpl.class);

	@Autowired
	PreInvoiceAuditDao preInvoiceAuditDao;
	
	@Autowired
	BatchDao batchDao;
	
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
	WorkersCompensationBillingService workersCompensationBillingService;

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
	public PreInvoiceAuditDto updateInvoiceGroup(Long invoiceGroupId, Integer updateUser,Integer procedureReturnCode, String process) throws Exception {
		logger.info("PreInvoiceAuditServiceImpl -> updateInvoiceGroup");
		PreInvoiceAuditDto preInvoiceAuditDto = new PreInvoiceAuditDto();
		Integer returnCode = 0;
		try {
			if (process.equals("finalize")) {
				returnCode =  this.preInvoiceAuditDao.finalizeInvoiceGroup(invoiceGroupId, updateUser, procedureReturnCode);
				if (returnCode == 1) {
				} 
			} else if (process.equals("unConsolidate")){
				returnCode = this.preInvoiceAuditDao.unconsolidateInvoiceGroup(invoiceGroupId, updateUser, procedureReturnCode);
				if (returnCode == 1) {
				} 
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
	public PreInvoiceAuditDto performGtnProcess(Long batchId, Integer updateUser) throws Exception {
		// Check whether invoice group is already assigned. If not create invoice group, invoice #, invoice
		GtnBatchInfoDto batchInfo = gtnCalculationService.getBatchInfo(batchId);
		
		batchInfo = createInvoiceGroup(batchId, updateUser, DateUtil.getCurrentDate());
		Long invoiceGroupId = batchInfo.getInvoiceGroupId();
		
		final String payDate = DateUtil.getCurrentDate();
		createPaySheetsByInvoiceGroup(invoiceGroupId, updateUser, payDate);
		
		PreInvoiceAuditDto result = new PreInvoiceAuditDto();
		result.setInvoiceGroupId(invoiceGroupId);
		result.setClientId(batchInfo.getClientId());
		result.setEorId(batchInfo.getEorId());
		result.setPayDate(payDate);
		
		result.setStatus(runGtn(batchInfo.getClientId(), invoiceGroupId, batchInfo.getEorId(), updateUser, payDate, 0));
		
		updateInvoiceGroupStatus(batchInfo.getInvoiceGroupId(), updateUser, payDate, result.getStatus(), 0);
		
		return result;
	}
	
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	void updateTimecardsWithPaySheetId(Long invoiceGroupId, Integer updateUser) {
		// Update PayCards By InvoiceGroupId
		preInvoiceAuditDao.updateTimecardsWithPaySheetByInvoiceGroup(invoiceGroupId, updateUser);
	}
	
	@Override
	public PreInvoiceAuditDto performConsolidateGtnProcess(String batchIds, String invoiceDate, Integer isOneInvoicePerBatch, Integer updateUser) throws Exception {
		List<Long> batchIdList = new ArrayList<Long>();
		
		if (StringUtils.isBlank(invoiceDate)) {
			invoiceDate = DateUtil.getCurrentDate();
		}
		
		String[] batchArray = batchIds.split(",");
		for (String strBatchId : batchArray) {
			batchIdList.add(Long.parseLong(strBatchId));
		}
		// Check whether invoice group is already assigned. If not create invoice group, invoice #, invoice
		GtnBatchInfoDto batchInfo = createInvoiceGroupForConsolidatedBatches(batchIdList, invoiceDate, isOneInvoicePerBatch, updateUser);
		
		createPaySheetsByInvoiceGroup(batchInfo.getInvoiceGroupId(), updateUser, invoiceDate);
				
		PreInvoiceAuditDto result = new PreInvoiceAuditDto();
		result.setInvoiceGroupId(batchInfo.getInvoiceGroupId());
		result.setClientId(batchInfo.getClientId());
		result.setEorId(batchInfo.getEorId());
		result.setPayDate(invoiceDate);
		
		result.setStatus(runGtn(batchInfo.getClientId(), batchInfo.getInvoiceGroupId(), batchInfo.getEorId(), updateUser, invoiceDate, 0));
		
		updateInvoiceGroupStatus(batchInfo.getInvoiceGroupId(), updateUser, invoiceDate, result.getStatus(), 0);
		
		return result;
	}
	
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public GtnBatchInfoDto createInvoiceGroupForConsolidatedBatches(List<Long> batchIdList, String invoiceDate, Integer isOneInvoicePerBatch, Integer updateUser) throws Exception {
		Long invoiceGroupId = null;
		GtnBatchInfoDto batchInfo = null;
		for (Long batchId : batchIdList) {
			if (invoiceGroupId == null || invoiceGroupId == 0) {
				batchInfo = gtnCalculationService.getBatchInfo(batchId);	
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
				
				pb.setUpdateCount(pb.getUpdateCount() + 1);
				pb.setUpdateUser(updateUser);
				pb.setUpdateDatetime(DateUtil.getFullDate());
				
				batchDao.saveOrUpdateBatch(pb);
			}
		}
		return batchInfo;
	}
	
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void createPaySheetsByInvoiceGroup(Long invoiceGroupId, Integer updateUser, String payDate) {
		preInvoiceAuditDao.createPaySheetsByInvoiceGroup(invoiceGroupId, updateUser, payDate);
	}
	
	
	@Override
	public PreInvoiceAuditDto performRerunGtnProcess(Integer clientId, Long invoiceGroupId, Integer eorId, Integer updateUser, String payDate) throws Exception {
		if (StringUtils.isBlank(payDate)) {
			payDate = DateUtil.getCurrentDate();
		}
		
		PreInvoiceAuditDto result = new PreInvoiceAuditDto();
		
		result.setInvoiceGroupId(invoiceGroupId);
		result.setClientId(clientId);
		result.setEorId(eorId);
		result.setPayDate(payDate);
		updateInvoiceGroupStatus(invoiceGroupId, updateUser, payDate, "Running", 0);
		result.setStatus(runGtn(clientId, invoiceGroupId, eorId, updateUser, payDate, 0));
		updateInvoiceGroupStatus(invoiceGroupId, updateUser, payDate, result.getStatus(), 0);
		return result;
	}
	
	@Override
	public PreInvoiceAuditDto finalizeInvoiceGroup(Integer clientId, Long invoiceGroupId, Integer eorId, Integer updateUser, String payDate) throws Exception {
		if (StringUtils.isBlank(payDate)) {
			payDate = DateUtil.getCurrentDate();
		}
		
		PreInvoiceAuditDto result = new PreInvoiceAuditDto();
		
		result.setInvoiceGroupId(invoiceGroupId);
		result.setClientId(clientId);
		result.setEorId(eorId);
		result.setPayDate(payDate);
		updateInvoiceGroupStatus(invoiceGroupId, updateUser, payDate, "Running", 1);
		result.setStatus(runGtn(clientId, invoiceGroupId, eorId, updateUser, payDate, 1));
		updateInvoiceGroupStatus(invoiceGroupId, updateUser, payDate, result.getStatus(), 1);
		return result;
	}
	
	private String runGtn(Integer clientId, Long invoiceGroupId, Integer eorId, Integer updateUser, String payDate, int isFinalized) throws Exception  {
		try {
			
			// Delete old invoice messages
			deleteInvoiceMessage(invoiceGroupId);
			
			// Update timecards By InvoiceGroupId
			updateTimecardsWithPaySheetId(invoiceGroupId, updateUser);
			
			logger.info("Starting GTN process for invoice group " + invoiceGroupId);
			// Run  Pre GTN validation
			logger.info("pre-gtn stored procedure is started for invoice group " + invoiceGroupId);
			int returnCode = preInvoiceAuditDao.runPreGtnByInvoiceGroupId(invoiceGroupId, updateUser, isFinalized);
			
			if (returnCode < 0 ) {
				throw new Exception("PRE GTN Error");
			}
			logger.info("pre-gtn stored procedure is completed for invoice group " + invoiceGroupId);
			
			
			// Delete existing Deductions
			deductionService.deleteTimecardDeductionsByInvoiceGroup(invoiceGroupId, updateUser);
			
			// Calculate new deductions
			deductionService.calculateGtnDeductions(invoiceGroupId, payDate);  // returns Map<Integer, List<GtnDeductionDto>>
			
			// Delete Fees, EOR/Billing Taxes, Workers Comp 
			gtnBillingService.deleteFeesTaxesByInvg(invoiceGroupId, updateUser);
			
			// Process GTN service
			
			eorTaxService.processEmployees(eorId, invoiceGroupId, payDate, updateUser); 
			
			billingTaxService.processEmployees(eorId, invoiceGroupId, payDate, updateUser);
			
			
			// Calculate Fees // Add Conditions - isRecalcBilling/billingOK/
			
			workersCompensationBillingService.processEmployees(invoiceGroupId, payDate, eorId, updateUser); 
			gtnBillingService.processFeeOnTaxes(invoiceGroupId, clientId, eorId, payDate, updateUser);
			gtnBillingService.processFeesOnWComp(invoiceGroupId, clientId, eorId, payDate, updateUser);
			gtnBillingService.processFeeOnGross(invoiceGroupId, clientId, eorId, payDate, updateUser);
			gtnBillingService.processFeeOnFringes(invoiceGroupId, clientId, eorId, payDate, updateUser);
			gtnBillingService.processBatchLevelFee(invoiceGroupId, clientId, eorId, payDate, updateUser);
			
			
			// Update Tax Id for PS_EOR_TAX AND TC_TIMECARD_BILLING_TAX
			updateTaxIdsByInvoiceGroup(invoiceGroupId, updateUser);
			
			PostGtnDto postGtnDto = new PostGtnDto();
			/*postGtnDto.setInvoiceGroupId(invoiceGroupId);
			postGtnDto.setUpdateUser(updateUser);
			postGtnDto.setProcedureReturnCode(0);
			postGtnDto.setErrorMessage("");
			
			// RUN PRORATION BILLING / SPLIT GTN BILLING
			postGtnDto = preInvoiceAuditDao.runSplitBillingByInvGroup(postGtnDto);
			
			if (postGtnDto.getProcedureReturnCode() < 0 ) {
				throw new Exception("Proration billing Error: " + postGtnDto.getErrorMessage());
			}*/
			
			// Run  POST GTN validation
			postGtnDto = new PostGtnDto();
			postGtnDto.setInvoiceGroupId(invoiceGroupId);
			postGtnDto.setIsFinalized(isFinalized);
			postGtnDto.setUpdateUser(updateUser);
			postGtnDto.setProcedureReturnCode(0);
			postGtnDto.setErrorMessage("");
			postGtnDto = preInvoiceAuditDao.runPostGtnByInvoiceGroupId(postGtnDto);
			
			if (postGtnDto.getProcedureReturnCode() < 0 ) {
				throw new Exception("POST GTN Error: " + postGtnDto.getErrorMessage());
			}
			
			logger.info("-------------------------------------------------------");
			logger.info("Completed GTN process for invoice group " + invoiceGroupId);
			logger.info("-------------------------------------------------------");
			
			/*// Update timecards By InvoiceGroupId
			updateTimecardsWithPaySheetId(invoiceGroupId, updateUser);*/
						
			// TODO: Generate reports
			
			return "Processed";
		} catch (Exception e) {
			e.printStackTrace();
			
		}
		return "Errored";
	}
	
	@Transactional (propagation = Propagation.REQUIRES_NEW) 
	public void deleteInvoiceMessage(Long invoiceGroupId) {
		preInvoiceAuditDao.deleteInvoiceMessage(invoiceGroupId);
	}
	
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void updateInvoiceGroupStatus(Long invoiceGroupId, Integer updateUser, String payDate, String status, int isFinalized) throws Exception {
		InvoiceGroup ig = getEntityById(InvoiceGroup.class, invoiceGroupId);
		ig.setUpdateCount(ig.getUpdateCount() + 1);
		ig.setUpdatedBy(updateUser);
		ig.setStatus(status);
		ig.setPayDate(payDate);
		ig.setIsFinalized(isFinalized);
		preInvoiceAuditDao.saveOrUpdateInvoiceGroup(ig);
	}
	
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void updateTaxIdsByInvoiceGroup(Long invoiceGroupId, Integer updateUser) {
		preInvoiceAuditDao.updateTaxIdsByInvoiceGroup(invoiceGroupId, updateUser);
	}
	
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public GtnBatchInfoDto createInvoiceGroup(Long batchId, Integer updateUser, String payDate) throws Exception {
		
		// Read batch information 
		GtnBatchInfoDto batchInfo = gtnCalculationService.getBatchInfo(batchId);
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
		return batchInfo;
	}
	
	@Override
	public void updateTimecardGrossDefaults(Long batchId) {
		logger.info("PreInvoiceAuditServiceImpl -> updateTimecardGrossDefaults");
		this.preInvoiceAuditDao.updateTimecardGrossDefaults(batchId);
		
	}
	
	private Invoice createInvoice(Integer eorId, Long invoiceGroupId, Integer updateUser) {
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
		
		return inv;
	}
	
	public void setPreInvoiceAuditDao(PreInvoiceAuditDao preInvoiceAuditDao) {
		this.preInvoiceAuditDao = preInvoiceAuditDao;
	}

	public void setBatchDao(BatchDao batchDao) {
		this.batchDao = batchDao;
	}
	
}
