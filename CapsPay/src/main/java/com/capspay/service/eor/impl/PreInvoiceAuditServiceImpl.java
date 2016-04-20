package com.capspay.service.eor.impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.PreInvoiceAuditDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dto.common.NoteDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.dto.gtn.GtnBatchInfoDto;
import com.capspay.dto.gtn.PostGtnDto;
import com.capspay.model.gtn.Invoice;
import com.capspay.model.gtn.InvoiceGroup;
import com.capspay.model.projects.Batch;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.eor.PreInvoiceAuditService;
import com.capspay.service.gtn.GtnBillingService;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.service.gtn.GtnDeductionService;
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
	GtnDeductionService gtnDeductionService;
	
	@Autowired
	GtnBillingService gtnBillingService;
	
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
	public void createInvoiceGroup(Long batchId, Integer updatedUser) throws Exception {
		
		GtnBatchInfoDto batchInfo = gtnCalculationService.getBatchInfo(batchId);
		Long invoiceGroupId;
		String payDate = null;
		
		
		// Read batch information 
		
		if (batchInfo.getInvoiceGroupId() != null && batchInfo.getInvoiceGroupId() > 0) {
			// Old batch has already invoice Id and invoice group associated.
			// Reuse them
			invoiceGroupId = batchInfo.getInvoiceGroupId();
			//payDate = batchInfo.getPayDate();
			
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
			
			
			
			invoiceGroup.setPayDate(new Date());
			invoiceGroup.setStatus("Running");
			invoiceGroup.setFinalizedDate(null);
			invoiceGroup.setBankId(null);
			invoiceGroup.setBankDdId(null);
			invoiceGroup.setIsOnHold(1);
			invoiceGroup.setCreatedOn(DateUtil.getFullDate());
			invoiceGroup.setUpdatedOn(DateUtil.getFullDate());
			invoiceGroup.setUpdatedBy(updatedUser);
			invoiceGroup = preInvoiceAuditDao.saveOrUpdateInvoiceGroup(invoiceGroup);
			
			invoiceGroupId = invoiceGroup.getInvoiceGroupId();
			//payDate = invoiceGroup.getPayDate();
			// Create Invoice
			String invoiceNumber = null;
			if (batchInfo.getEorId() == 1) {
				invoiceNumber = preInvoiceAuditDao.getCapsInvoiceSequenceNumber();
			} else {
				invoiceNumber = preInvoiceAuditDao.getPaiInvoiceSequenceNumber();
			}
			
			Invoice inv = new Invoice();
			
			inv.setInvoiceGroupId(invoiceGroup.getInvoiceGroupId());
			inv.setInvoiceNumber(invoiceNumber);
			inv.setCreatedOn(DateUtil.getFullDate());
			inv.setUpdatedOn(DateUtil.getFullDate());
			inv.setUpdatedBy(updatedUser);
			
			inv = preInvoiceAuditDao.saveOrUpdateInvoice(inv);
			
			// Reload batch and update batch information
			Batch pb = getEntityById(Batch.class, batchId);
			
			pb.setInvoiceId(inv.getInvoiceId());
			pb.setUpdateCount(pb.getUpdateCount() + 1);
			pb.setUpdateUser(updatedUser);
			pb.setUpdateDatetime(DateUtil.getFullDate());
			
			batchDao.saveOrUpdateBatch(pb);
		}
		
		// Run  Pre GTN validation
		PostGtnDto postGtnDto = new PostGtnDto(); 
		postGtnDto.setInvoiceGroupId(invoiceGroupId);
		postGtnDto.setUpdateUser(updatedUser);
		postGtnDto.setFinalized(false);
		postGtnDto.setProcedureReturnCode(0);
		postGtnDto = preInvoiceAuditDao.runPreGtnByInvoiceGroupId(postGtnDto); // Empty SP
		
		// Delete existing Deductions and Calculate new
		this.gtnDeductionService.calculateGtnDeductions(invoiceGroupId, payDate);
		// Delete Fees
		
		// Add Conditions - isRecalcBilling/billingOK/
		
		this.gtnBillingService.deleteBillingfee(invoiceGroupId);
		this.gtnBillingService.deleteBillingFeesForFringes(invoiceGroupId);
//		this.gtnBillingService.deleteBatchLevelfee(invoiceGroupId);
		this.gtnBillingService.deleteBillingFeesForTaxes(invoiceGroupId);
		this.gtnBillingService.deleteBillingFeesForWcomp(invoiceGroupId);
		
		// Calculate Fees // Add Conditions - isRecalcBilling/billingOK/
		
		this.workersCompensationBillingService.processEmployees(invoiceGroupId, payDate, batchInfo.getEorId(), updatedUser);
		this.gtnBillingService.processFeeOnTaxes(invoiceGroupId, batchInfo.getClientId(), batchInfo.getEorId(), payDate, updatedUser);
		this.gtnBillingService.processFeesOnWComp(invoiceGroupId, batchInfo.getClientId(), batchInfo.getEorId(), payDate, updatedUser);
		this.gtnBillingService.processFeeOnGross(invoiceGroupId, batchInfo.getClientId(), batchInfo.getEorId(), payDate, updatedUser);
		this.gtnBillingService.processFeeOnFringes(invoiceGroupId, batchInfo.getClientId(), batchInfo.getEorId(), payDate, updatedUser);
		this.gtnBillingService.processBatchLevelFee(invoiceGroupId, batchInfo.getClientId(), batchInfo.getEorId(), payDate, updatedUser);
		
	}
	
	@Override
	public void updateTimecardGrossDefaults(Long batchId) {
		logger.info("PreInvoiceAuditServiceImpl -> updateTimecardGrossDefaults");
		this.preInvoiceAuditDao.updateTimecardGrossDefaults(batchId);
		
	}
	
	public void setPreInvoiceAuditDao(PreInvoiceAuditDao preInvoiceAuditDao) {
		this.preInvoiceAuditDao = preInvoiceAuditDao;
	}

	public void setBatchDao(BatchDao batchDao) {
		this.batchDao = batchDao;
	}
	
}
