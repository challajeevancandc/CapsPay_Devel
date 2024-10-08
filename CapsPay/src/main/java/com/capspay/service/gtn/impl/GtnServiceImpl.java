package com.capspay.service.gtn.impl;

import static com.capspay.utils.GtnConstants.PENSION_BATCH;

import java.math.BigDecimal;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

import org.apache.commons.beanutils.BeanUtils;
import org.apache.commons.lang3.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.PreInvoiceAuditDao;
import com.capspay.dao.gtn.CheckPrintDao;
import com.capspay.dao.gtn.GtnCalculationDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.gtn.AdjustmentDto;
import com.capspay.dto.gtn.BankCheckNumberDto;
import com.capspay.dto.gtn.GtnBatchInfoDto;
import com.capspay.dto.gtn.GtnDeductionDto;
import com.capspay.dto.gtn.GtnEmployeePaymentDto;
import com.capspay.dto.gtn.GtnGarnishmentCreditDto;
import com.capspay.dto.gtn.GtnGarnishmentRecoupDto;
import com.capspay.dto.gtn.GtnGrossData;
import com.capspay.dto.gtn.GtnInvoiceGroupTotalsDto;
import com.capspay.dto.gtn.GtnPaymentTaxDto;
import com.capspay.dto.gtn.GtnPsDeductionDto;
import com.capspay.dto.gtn.GtnPsPaymentDto;
import com.capspay.dto.gtn.GtnYtdTaxGrossDto;
import com.capspay.dto.gtn.MtdLocalTaxLimitData;
import com.capspay.dto.gtn.PostGtnDto;
import com.capspay.dto.gtn.PrintJobDto;
import com.capspay.model.gtn.BankCheckNumberAudit;
import com.capspay.model.gtn.GarnishmentCredit;
import com.capspay.model.gtn.GtnInvoiceLog;
import com.capspay.model.gtn.Invoice;
import com.capspay.model.gtn.InvoiceGroup;
import com.capspay.model.gtn.InvoiceGroupTotals;
import com.capspay.model.gtn.Payment;
import com.capspay.model.gtn.PsDeduction;
import com.capspay.model.projects.Batch;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.gtn.GtnBillingService;
import com.capspay.service.gtn.GtnBillingTaxService;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.service.gtn.GtnDeductionService;
import com.capspay.service.gtn.GtnEorTaxService;
import com.capspay.service.gtn.GtnService;
import com.capspay.service.gtn.WorkersCompensationBillingService;
import com.capspay.utils.ApplicationConstants;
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
	
	@Autowired
	CheckPrintDao checkPrintDao;
	
	
	@Autowired
	CommonDao commonDao;
	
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
			if(batchInfo.getBatchType().equalsIgnoreCase(PENSION_BATCH)) {
				invoiceGroup.setStatus("Processed");
			}else {
				invoiceGroup.setStatus("Running");
			}
			invoiceGroup.setFinalizedDate(null);
			invoiceGroup.setBankId(null);
			invoiceGroup.setBankDdId(null);
			invoiceGroup.setIsOnHold(1);
			invoiceGroup.setCreatedOn(DateUtil.getFullDate());
			invoiceGroup.setUpdatedOn(DateUtil.getFullDate());
			invoiceGroup.setUpdatedBy(updateUser);
			invoiceGroup.setIsAchDebit(0);
			invoiceGroup.setIsInvoiceLockedForACHDebit(0);
			if (invoiceGroup.getBankDdId() == null || invoiceGroup.getBankDdId() == 0) {
				invoiceGroup.setBankDdId(null);
			}
			if (invoiceGroup.getBankId() == null || invoiceGroup.getBankId() == 0) {
				invoiceGroup.setBankId(null);
			}
			if (invoiceGroup.getClientId()== null || invoiceGroup.getClientId() == 0) {
				invoiceGroup.setClientId(null);
			}
			if (invoiceGroup.getInvoiceOfficeId() == null || invoiceGroup.getInvoiceOfficeId() == 0) {
				invoiceGroup.setInvoiceOfficeId(null);
			}
			if (invoiceGroup.getOfficeId() == null || invoiceGroup.getOfficeId() == 0) {
				invoiceGroup.setOfficeId(null);
			}
			if (invoiceGroup.getProjectId() == null || invoiceGroup.getProjectId() == 0) {
				invoiceGroup.setProjectId(null);
			}
			if (invoiceGroup.getWcGroupId() == null || invoiceGroup.getWcGroupId() == 0) {
				invoiceGroup.setWcGroupId(null);
			}
			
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
			if(batchInfo.getBatchType().equalsIgnoreCase(PENSION_BATCH)) {
				invoiceGroup.setStatus("Processed");
			}else {
				invoiceGroup.setStatus("Running");
			}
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
			
			Invoice inv = createInvoice(batchInfo.getEorId(), invoiceGroup.getInvoiceGroupId(), updateUser, false);
			batchInfo.setInvoiceId(inv.getInvoiceId());
			
		}
		
		// Reload batch and update batch information
		Batch pb = getEntityById(Batch.class, batchId);
		
		
		pb.setInvoiceId(batchInfo.getInvoiceId());
		pb.setUpdateCount(pb.getUpdateCount() + 1);
		pb.setUpdateUser(updateUser);
		pb.setUpdateDatetime(DateUtil.getFullDate());
		pb.setUpdateCount(pb.getUpdateCount() + 1);
		pb.setBatchStatus("Invoiced");
		
		if (pb.getClientProductionJobNumberId() == null || pb.getClientProductionJobNumberId() == 0) {
			pb.setClientProductionJobNumberId(null);
		}
		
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
				batchInfo = getBatchInfoByBatchIds(batchIdList);	
				GtnBatchInfoDto tempBatchInfo = createInvoiceGroup(batchId, updateUser, invoiceDate);
				invoiceGroupId = tempBatchInfo.getInvoiceGroupId();
				batchInfo.setInvoiceGroupId(invoiceGroupId);
				batchInfo.setInvoiceId(tempBatchInfo.getInvoiceId());
			} else {
				// Reload batch and update batch information
				Batch pb = getEntityById(Batch.class, batchId);

				if (isOneInvoicePerBatch == 1) {
					// Create Invoice for each batch
					Invoice inv = createInvoice(batchInfo.getEorId(), invoiceGroupId, updateUser, true);
					pb.setInvoiceId(inv.getInvoiceId());
				} else {
					pb.setInvoiceId(batchInfo.getInvoiceId());
				}
				pb.setBatchStatus("Invoiced");
				pb.setUpdateCount(pb.getUpdateCount() + 1);
				pb.setUpdateUser(updateUser);
				pb.setUpdateDatetime(DateUtil.getFullDate());
				
				if (pb.getClientProductionJobNumberId() == null || pb.getClientProductionJobNumberId() == 0) {
					pb.setClientProductionJobNumberId(null);
				}
				
				batchDao.saveOrUpdateBatch(pb);
			}
		}
		logger.info("createInvoiceGroupForConsolidatedBatches - Completed");
		return batchInfo;
	}
	
	public Invoice createInvoice(Integer eorId, Long invoiceGroupId, Integer updateUser, boolean isConsolidate) {
		logger.info("createInvoice - Started");
		Invoice inv = new Invoice();
		
		// Create Invoice
		String invoiceNumber = null;
		
		if (isConsolidate) {
			invoiceNumber = gtnCalculationService.getConsolidatedInvoiceNumber(eorId);
		} else {
			if (eorId == 1) {
				invoiceNumber = preInvoiceAuditDao.getCapsInvoiceSequenceNumber();
			} else {
				invoiceNumber = preInvoiceAuditDao.getPaiInvoiceSequenceNumber();
			}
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
	public PreInvoiceAuditDto getInvoiceGroupDetails(Long invoiceGroupId) {
		return preInvoiceAuditDao.getInvoiceGroupDetails(invoiceGroupId);
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public int runPreGtnByInvoiceGroupId(final Long invoiceGroupId, final Integer updateUser, int isFinalized, PreInvoiceAuditDto invGrpDetails) {
		logger.info("GtnServiceImpl -> runPreGtnByInvoiceGroupId");
		saveInvoiceLog(invoiceGroupId, updateUser, "PreGtn", invGrpDetails);
		return preInvoiceAuditDao.runPreGtnByInvoiceGroupId(invoiceGroupId, updateUser, isFinalized);
	}
	
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	@Override
	public void updateTimecardsWithPaySheetId(final Long invoiceGroupId, final Integer updateUser, PreInvoiceAuditDto invGrpDetails) throws Exception {
		// logger.info("GtnServiceImpl -> updateTimecardsWithPaySheetId");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			commonDao.saveAPILog(methodName, "GTN", "updateTimecardsWithPaySheetId", updateUser.toString());
			// Update PayCards By InvoiceGroupId
			saveInvoiceLog(invoiceGroupId, updateUser, "Tch_Update", invGrpDetails);
			preInvoiceAuditDao.updateTimecardsWithPaySheetByInvoiceGroup(invoiceGroupId, updateUser);
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage(), updateUser.toString());
			throw e;
		}
	}
	
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	@Override
	public void deleteFeesTaxesByInvg(final Long invoiceGroupId, final Integer updateUser, PreInvoiceAuditDto invGrpDetails) throws Exception {
		// logger.info("GtnServiceImpl -> deleteFeesTaxesByInvg");

		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			commonDao.saveAPILog(methodName, "GTN", "deleteFeesTaxesByInvg", updateUser.toString());
			saveInvoiceLog(invoiceGroupId, updateUser, "DeleteTaxes", invGrpDetails);
			gtnBillingService.deleteFeesTaxesByInvg(invoiceGroupId, updateUser);
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage(), updateUser.toString());
			throw e;
		}

	}
	
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	@Override
	public Map<Integer, List<GtnDeductionDto>>  calculateGtnDeductions(final Long invoiceGroupId, final Integer updateUser, String payDate, PreInvoiceAuditDto invGrpDetails) throws Exception {
		// logger.info("GtnServiceImpl -> calculateGtnDeductions");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			commonDao.saveAPILog(methodName, "GTN", "calculateGtnDeductions", updateUser.toString());
			saveInvoiceLog(invoiceGroupId, updateUser, "CalcDeductions", invGrpDetails);
			return deductionService.calculateGtnDeductions(invoiceGroupId, payDate, updateUser);
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage(), updateUser.toString());
			throw e;
		}
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW) 
	public boolean calculatedEorTaxes(final Integer eorId, final Long invoiceGroupId, final String payDate, 
			Map<Integer, List<GtnDeductionDto>> deductionList, Map<String, MtdLocalTaxLimitData> mtdLocalTaxLimitData, final Integer updateUser, PreInvoiceAuditDto invGrpDetails) throws Exception {
		// logger.info("GtnServiceImpl -> calculatedEorTaxes");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			commonDao.saveAPILog(methodName, "GTN", "calculatedEorTaxes", updateUser.toString());
			saveInvoiceLog(invoiceGroupId, updateUser, "CalcEorTaxes", invGrpDetails);
			return eorTaxService.processEmployees(eorId, invoiceGroupId, payDate, deductionList, mtdLocalTaxLimitData, updateUser);
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage(), updateUser.toString());
			throw e;
		}
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW) 
	public boolean calculatedBillingTaxes(final Integer eorId, final Long invoiceGroupId, final String payDate, 
			Map<Integer, List<GtnDeductionDto>> deductionList, Map<String, MtdLocalTaxLimitData> mtdLocalTaxLimitData, final Integer updateUser, PreInvoiceAuditDto invGrpDetails) throws Exception {
		// logger.info("GtnServiceImpl -> calculatedBillingTaxes");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			commonDao.saveAPILog(methodName, "GTN", "calculatedBillingTaxes", updateUser.toString());
			saveInvoiceLog(invoiceGroupId, updateUser, "CalcBillingTaxes", invGrpDetails);
			return billingTaxService.processEmployees(eorId, invoiceGroupId, payDate, deductionList, mtdLocalTaxLimitData, updateUser);
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage(), updateUser.toString());
			throw e;
		}
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW) 
	public boolean calculatedWorkersComp(final Integer eorId, final Long invoiceGroupId, final String payDate, final Integer updateUser, PreInvoiceAuditDto invGrpDetails) throws Exception {
		// logger.info("GtnServiceImpl -> calculatedWorkersComp");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			commonDao.saveAPILog(methodName, "GTN", "calculatedWorkersComp", updateUser.toString());
			saveInvoiceLog(invoiceGroupId, updateUser, "CalcWorkersComp", invGrpDetails);
			return workersCompensationBillingService.processEmployees(invoiceGroupId, payDate, eorId, updateUser);
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage(), updateUser.toString());
			throw e;
		}
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void updateTaxIdsByInvoiceGroup(final Long invoiceGroupId, final Integer updateUser, PreInvoiceAuditDto invGrpDetails) throws Exception {
		// logger.info("GtnServiceImpl -> updateTaxIdsByInvoiceGroup");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			commonDao.saveAPILog(methodName, "GTN", "updateTaxIdsByInvoiceGroup", updateUser.toString());
			saveInvoiceLog(invoiceGroupId, updateUser, "UpdateTaxIds", invGrpDetails);
			preInvoiceAuditDao.updateTaxIdsByInvoiceGroup(invoiceGroupId, updateUser);
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage(), updateUser.toString());
			throw e;
		}
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public PostGtnDto runPostGtnByInvoiceGroupId(PostGtnDto postGtnDto, PreInvoiceAuditDto invGrpDetails) throws Exception {
		logger.info("GtnServiceImpl -> runPostGtnByInvoiceGroupId");
		saveInvoiceLog(postGtnDto.getInvoiceGroupId(), (int)postGtnDto.getUpdateUser(), "PostGtn", invGrpDetails);
		return preInvoiceAuditDao.runPostGtnByInvoiceGroupId(postGtnDto);
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public PostGtnDto runProrateBillingProcess(PostGtnDto postGtnDto, PreInvoiceAuditDto invGrpDetails) throws Exception {
		logger.info("GtnServiceImpl -> runProrateBillingProcess");
		saveInvoiceLog(postGtnDto.getInvoiceGroupId(), (int)postGtnDto.getUpdateUser(), "CalcProration", invGrpDetails);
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
	public GtnBatchInfoDto getBatchInfoByBatchIds(final List<Long> batchIds) throws Exception {
		logger.info("GtnServiceImpl -> getBatchInfoByBatchIds");
		return gtnCalculationService.getBatchInfoByBatchIds(batchIds);
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void createPaySheetsByInvoiceGroup(final Long invoiceGroupId, final Integer updateUser, final String payDate) throws Exception {
		//logger.info("GtnServiceImpl -> createPaySheetsByInvoiceGroup");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			commonDao.saveAPILog(methodName, "GTN", "createPaySheetsByInvoiceGroup", null);
			preInvoiceAuditDao.createPaySheetsByInvoiceGroup(invoiceGroupId, updateUser, payDate);
		}catch(Exception e){
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage(), null);
			throw e;
			
		}
		
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void createPaySheetsW4StateByInvoiceGroup(final Long invoiceGroupId, final Integer updateUser, final String payDate) throws Exception {
		//logger.info("GtnServiceImpl -> createPaySheetsW4StateByInvoiceGroup");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			commonDao.saveAPILog(methodName, "GTN", "createPaySheetsW4StateByInvoiceGroup", updateUser.toString());
			preInvoiceAuditDao.createPaySheetsW4StateByInvoiceGroup(invoiceGroupId, updateUser, payDate);
		}catch(Exception e){
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage(), null);
			
		}
		
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void updateInvoiceGroupStatus(final Long invoiceGroupId, final Integer updateUser, final String payDate, final String status, int isFinalized) throws Exception {
		//logger.info("GtnServiceImpl -> updateInvoiceGroupStatus");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "GTN", "updateInvoiceGroupStatus",  updateUser.toString());
		try {
		InvoiceGroup ig = getEntityById(InvoiceGroup.class, invoiceGroupId);
		ig.setUpdateCount(ig.getUpdateCount() + 1);
		ig.setUpdatedBy(updateUser);
		ig.setStatus(status);
		
		if (ig.getIsAdjustedPreCloseW2() == null ||  ig.getIsAdjustedPreCloseW2() == 0 || StringUtils.isBlank(ig.getPayDate())) {
			ig.setPayDate(payDate);
		} 
		ig.setIsFinalized(isFinalized);
		
		if (isFinalized == 1) {
			ig.setFinalizedDate(DateUtil.getFullDate());
		} else {
			ig.setFinalizedDate(null);
		}
		if (ig.getBankDdId() == null || ig.getBankDdId() == 0) {
			ig.setBankDdId(null);
		}
		if (ig.getBankId() == null || ig.getBankId() == 0) {
			ig.setBankId(null);
		}
		if (ig.getClientId()== null || ig.getClientId() == 0) {
			ig.setClientId(null);
		}
		if (ig.getInvoiceOfficeId() == null || ig.getInvoiceOfficeId() == 0) {
			ig.setInvoiceOfficeId(null);
		}
		if (ig.getOfficeId() == null || ig.getOfficeId() == 0) {
			ig.setOfficeId(null);
		}
		if (ig.getProjectId() == null || ig.getProjectId() == 0) {
			ig.setProjectId(null);
		}
		if (ig.getWcGroupId() == null || ig.getWcGroupId() == 0) {
			ig.setWcGroupId(null);
		}
		preInvoiceAuditDao.saveOrUpdateInvoiceGroup(ig);
	}catch(Exception e){
		commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage(), updateUser.toString());
		throw e;
	}
		
}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public boolean processFeeOnTaxes(final Long invoiceGroupId, final Integer clientId, final Integer eorId, final String payDate, final Integer updateUser, PreInvoiceAuditDto invGrpDetails) throws Exception {
		// logger.info("GtnServiceImpl -> processFeeOnTaxes");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "GTN", "processFeeOnTaxes",  updateUser.toString());
		try {
			saveInvoiceLog(invoiceGroupId, updateUser, "CalcFeeOnTaxes", invGrpDetails);
			return gtnBillingService.processFeeOnTaxes(invoiceGroupId, clientId, eorId, payDate, updateUser);
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage(), updateUser.toString());
			throw e;
		}
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public boolean processFeesOnWComp(final Long invoiceGroupId, final Integer clientId, final Integer eorId, final String payDate, final Integer updateUser, PreInvoiceAuditDto invGrpDetails) throws Exception {
		// logger.info("GtnServiceImpl -> processFeesOnWComp");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "GTN", "processFeesOnWComp",  updateUser.toString());
		try {
			saveInvoiceLog(invoiceGroupId, updateUser, "CalcFeeOnWC", invGrpDetails);
			return gtnBillingService.processFeesOnWComp(invoiceGroupId, clientId, eorId, payDate, updateUser);
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage(), updateUser.toString());
			throw e;
		}
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public boolean processFeeOnGross(final Long invoiceGroupId, final Integer clientId, final Integer eorId, final String payDate, final Integer updateUser, PreInvoiceAuditDto invGrpDetails) throws Exception {
		// logger.info("GtnServiceImpl -> processFeeOnGross");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "GTN", "processFeeOnGross",  updateUser.toString());
		try {
			saveInvoiceLog(invoiceGroupId, updateUser, "CalcFeeOnGross", invGrpDetails);
			return gtnBillingService.processFeeOnGross(invoiceGroupId, clientId, eorId, payDate, updateUser);
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage(), updateUser.toString());
			throw e;
		}
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public boolean processFeeOnFringes(final Long invoiceGroupId, final Integer clientId, final Integer eorId, final String payDate, final Integer updateUser, PreInvoiceAuditDto invGrpDetails) throws Exception {
		// logger.info("GtnServiceImpl -> processFeeOnFringes");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "GTN", "processFeeOnFringes",  updateUser.toString());
		try {
			saveInvoiceLog(invoiceGroupId, updateUser, "CalcFeeOnFringes", invGrpDetails);
			return gtnBillingService.processFeeOnFringes(invoiceGroupId, clientId, eorId, payDate, updateUser);
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage(), updateUser.toString());
			throw e;
		}
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public boolean processBatchLevelFee(final Long invoiceGroupId, final Integer clientId, final Integer eorId, final String payDate, final Integer updateUser) throws Exception {
		// logger.info("GtnServiceImpl -> processBatchLevelFee");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "GTN", "processBatchLevelFee",  updateUser.toString());
		try {
			return gtnBillingService.processBatchLevelFee(invoiceGroupId, clientId, eorId, payDate, updateUser);
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage(), updateUser.toString());
			throw e;
		}
		
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void deleteTimecardDeductionsByInvoiceGroup(Long invoiceGroupId, Integer updateUser) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			commonDao.saveAPILog(methodName, "GTN", "deleteTimecardDeductionsByInvoiceGroup", updateUser.toString());
			deductionService.deleteTimecardDeductionsByInvoiceGroup(invoiceGroupId, updateUser);
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage(), updateUser.toString());
			throw e;
		}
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
			/*
			if (gtnEmployeePaymentDto.getIsFinalize() == 1 && payment.getAmount() != null && payment.getAmount().compareTo(BigDecimal.ZERO) == 0) {
				payment.setPaymentStatus("C");
				payment.setClearedDateTime(new Date());
			}
			*/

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
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void deleteEmployeeCheckPayments(final Long invoiceGroupId) throws Exception {
		// logger.info("GtnServiceImpl -> deleteEmployeeCheck");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			commonDao.saveAPILog(methodName, "GTN", "deleteEmployeeCheckPayments", null);
			gtnCalculationDao.deleteEmployeeCheckPayments(invoiceGroupId);
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage(), null);
			throw e;
		}
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void deletePsPaymentsByPaySheetId(final Long paySheetId) throws Exception {
		logger.info("GtnServiceImpl -> deletePsPaymentsByPaySheetId");
		gtnCalculationDao.deletePsPaymentsByPaySheetId(paySheetId);
	}
	
	
	@Override	
	public void updatePaySheetNet(final Long paySheetId, BigDecimal netAmount, int updateUser) throws Exception {
		logger.info("GtnServiceImpl -> updatePaySheetNet");
		gtnCalculationDao.updatePaySheet(paySheetId, netAmount, updateUser);
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void saveOrUpdateMinorTrustFunds(Long invoiceGroupId, String payDate, Integer updateUser, PreInvoiceAuditDto invGrpDetails) throws Exception {
		// logger.info("GtnServiceImpl -> saveOrUpdateMinorTrustFunds");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			commonDao.saveAPILog(methodName, "GTN", "saveOrUpdateMinorTrustFunds", updateUser.toString());
			saveInvoiceLog(invoiceGroupId, updateUser, "CalcMtf", invGrpDetails);
			gtnCalculationDao.saveOrUpdateMinorTrustFunds(invoiceGroupId, payDate, updateUser);
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage(), updateUser.toString());
			throw e;
		}
	}


	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public String reIssueChecks(Long invoiceGroupId, String payDate, Integer updateUser) {
		//logger.info("GtnServiceImpl -> reIssueChecks");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			commonDao.saveAPILog(methodName, "GTN", "reIssueChecks", updateUser.toString());
			return gtnCalculationDao.reIssueChecks(invoiceGroupId, payDate, updateUser);
		}catch(Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace(), updateUser.toString());
			throw e;
		}
		
	}	
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void updateFirstPreInvoicedDateByInvoiceGroupId(Long invoiceGroupId) throws Exception {
		//logger.info("GtnServiceImpl -> updateFirstPreInvoicedDateByInvoiceGroupId");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "GTN", "updateFirstPreInvoicedDateByInvoiceGroupId",  null);
		try {
			gtnCalculationDao.updateFirstPreInvoicedDateByInvoiceGroupId(invoiceGroupId);
		}catch(Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace(), null);
			throw e;
		}
		
	}	
	@Override
	public Map<String, MtdLocalTaxLimitData> getMtdLocalTaxLimitList() {
		// logger.info("GtnServiceImpl -> getMtdLocalTaxLimitList");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "GTN", "getMtdLocalTaxLimitList",  null);
		try {
			List<MtdLocalTaxLimitData> mtdLocalTaxList = gtnCalculationDao.getMtdLocalTaxLimitList();

			Map<String, MtdLocalTaxLimitData> mtdLocalTaxLimitMap = new HashMap<String, MtdLocalTaxLimitData>();

			for (MtdLocalTaxLimitData mtdLocalTaxLimitData : mtdLocalTaxList) {
				mtdLocalTaxLimitMap.put(mtdLocalTaxLimitData.getOptTaxType(), mtdLocalTaxLimitData);
			}

			return mtdLocalTaxLimitMap;
		}catch(Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace(), null);
			throw e;
		}
	}

	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void createNegativesForAdjustments(Long invoiceGroupId, Integer updateUser) throws Exception {
		//logger.info("GtnServiceImpl -> createNegativesForAdjustments");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "GTN", "createNegativesForAdjustments",  updateUser.toString());
		try {
			String message = gtnCalculationDao.createNegativesForAdjustments(invoiceGroupId, updateUser);
			if(message != null && !message.trim().isEmpty()) {
			throw new Exception("Negative Adjustment Error: " + message);
		}
		}catch(Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace(), updateUser.toString());
			throw e;
		}
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void createPositivesForCustomCreditDebitAdjustments(Long invoiceGroupId, Integer updateUser) throws Exception {
		// logger.info("GtnServiceImpl -> createPositivesForCustomCreditDebitAdjustments");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
		commonDao.saveAPILog(methodName, "GTN", "createPositivesForCustomCreditDebitAdjustments",  updateUser.toString());
		gtnCalculationDao.createPositivesForCustomCreditDebitAdjustments(invoiceGroupId, updateUser);
		}catch(Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace(), updateUser.toString());
			throw e;
		}
	}

	@Override
	public void processInvoiceGroupAdjustments(Long invoiceGroupId, Integer updateUser) throws Exception {
		logger.info("GtnServiceImpl -> processInvoiceGroupAdjustments");
		List<AdjustmentDto> adjustments;
		Map<Integer, List<AdjustmentDto>> eorTaxes = new HashMap<Integer, List<AdjustmentDto>>();
		Map<Integer, List<AdjustmentDto>> billingTaxes = new HashMap<Integer, List<AdjustmentDto>>();
		
		
		//gtnEorTaxData.setInvoiceGroupId(invoiceGroupId);
		
		
		//List<GtnYtdTaxGrossDto> EmployeesYtdGross = gtnCalculationService.loadEmployeesYtdGross(gtnEorTaxData, false);gt
		
		List<GtnYtdTaxGrossDto> employeeYtdGross = null;
		List<GtnYtdTaxGrossDto> employeeBillingYtdGross = null;
		
		boolean isModifiedBillingTax = false;
		boolean isModifiedErTax = false;
		try {
			adjustments = gtnCalculationDao.getAdjustmentList(invoiceGroupId);
			if (adjustments != null && adjustments.size() > 0) {
				AdjustmentDto firstRecord = adjustments.get(0);
				int previousEorEmployeeId = firstRecord.getEorEmployeeId();
				
				GtnGrossData gtnEorTaxData = new GtnGrossData();
				GtnGrossData gtnBillingTaxData = new GtnGrossData();
				
				gtnEorTaxData.setEorId(firstRecord.getEorId());
				gtnEorTaxData.setEorEmployeeId(firstRecord.getEorEmployeeId());
				gtnEorTaxData.setInvoiceGroupId(invoiceGroupId);
				gtnEorTaxData.setPayDate(DateUtil.getCurrentDate());
				
				gtnBillingTaxData.setEorId(firstRecord.getEorId());
				gtnBillingTaxData.setEorEmployeeId(firstRecord.getEorEmployeeId());
				gtnBillingTaxData.setInvoiceGroupId(invoiceGroupId);
				gtnBillingTaxData.setPayDate(DateUtil.getCurrentDate());
				
				int empId = gtnEorTaxData.getEorEmployeeId();
				//gtnCalculationService.loadEorEmployeeYtdGross(gtnEorTaxData, true);
				List<GtnYtdTaxGrossDto> AdjustmentEmployeesYtdGross = gtnCalculationService.loadEmployeesYtdGross(gtnEorTaxData, true);	
				List<GtnYtdTaxGrossDto> AdjustmentEmployeesBillingYtdGross = gtnCalculationService.loadEmployeesBillingYtdGross(gtnBillingTaxData, true); 
				gtnCalculationService.loadEorEmployeeYtdGross(gtnEorTaxData, employeeYtdGross);
				gtnCalculationService.loadEorEmployeeBillingYtdGross(gtnBillingTaxData, AdjustmentEmployeesYtdGross);	
				
				eorTaxes.put(firstRecord.getEorEmployeeId(), new ArrayList<AdjustmentDto>());
				billingTaxes.put(firstRecord.getEorEmployeeId(), new ArrayList<AdjustmentDto>());
				
				for (AdjustmentDto adjustment : adjustments) {
					// Load YTD for each employee
					if (previousEorEmployeeId != adjustment.getEorEmployeeId()) {
						previousEorEmployeeId = adjustment.getEorEmployeeId();
						
						gtnEorTaxData = new GtnGrossData();
						gtnBillingTaxData = new GtnGrossData();
						
						gtnEorTaxData.setEorId(adjustment.getEorId());
						gtnEorTaxData.setEorEmployeeId(adjustment.getEorEmployeeId());
						gtnEorTaxData.setInvoiceGroupId(invoiceGroupId);
						gtnEorTaxData.setPayDate(DateUtil.getCurrentDate());
						
						gtnBillingTaxData.setEorId(adjustment.getEorId());
						gtnBillingTaxData.setEorEmployeeId(adjustment.getEorEmployeeId());
						gtnBillingTaxData.setInvoiceGroupId(invoiceGroupId);
						gtnBillingTaxData.setPayDate(DateUtil.getCurrentDate());
						
						int employeeId = adjustment.getEorEmployeeId();
						//gtnCalculationService.loadEorEmployeeYtdGross(gtnEorTaxData, true);
						employeeYtdGross = AdjustmentEmployeesYtdGross.stream().filter(emp -> emp.getEorEmployeeId()==employeeId)
																	.collect(Collectors.toList());
						gtnCalculationService.loadEorEmployeeYtdGross(gtnEorTaxData, employeeYtdGross);
						
						//gtnCalculationService.loadEorEmployeeBillingYtdGross(gtnBillingTaxData, true);
						employeeBillingYtdGross = AdjustmentEmployeesBillingYtdGross.stream().filter(e -> e.getEorEmployeeId()==employeeId)
																					.collect(Collectors.toList());
						gtnCalculationService.loadEorEmployeeBillingYtdGross(gtnBillingTaxData, employeeBillingYtdGross);
						
						eorTaxes.put(adjustment.getEorEmployeeId(), new ArrayList<AdjustmentDto>());
						billingTaxes.put(adjustment.getEorEmployeeId(), new ArrayList<AdjustmentDto>());
					}
					
					BigDecimal diff = BigDecimal.ZERO;
					
					// Check limit for each tax 
					if (adjustment.getRowType().equals("EORTAX")) {
						diff = GtnServiceHelper.getDiff(gtnEorTaxData, adjustment.getRowTableType(), adjustment.getYtdLimit());
						AdjustmentDto eorTax = GtnServiceHelper.updateAdjustmentTaxes(gtnEorTaxData, invoiceGroupId, adjustment, diff);
						
						if (eorTax != null) {
							isModifiedErTax = true;
							eorTaxes.get(adjustment.getEorEmployeeId()).add(eorTax);
						}
					} else if (adjustment.getRowType().equals("BILLTAX")) {
						diff = GtnServiceHelper.getDiff(gtnBillingTaxData, adjustment.getRowTableType(), adjustment.getYtdLimit());
						AdjustmentDto billingTax = GtnServiceHelper.updateAdjustmentTaxes(gtnBillingTaxData, invoiceGroupId, adjustment, diff);
						
						if (billingTax != null) {
							isModifiedBillingTax = true;
							billingTaxes.get(adjustment.getEorEmployeeId()).add(billingTax);
						}
					}
				}
				
				if (isModifiedErTax) {
					// Save PS_EOR_TAX
					Iterator<Integer> employees = eorTaxes.keySet().iterator();
					while (employees.hasNext()) {
						List<AdjustmentDto> adjustedTaxes = eorTaxes.get(employees.next());
						
						if (adjustedTaxes != null && !adjustedTaxes.isEmpty()) {
							gtnCalculationService.updateAdjustedErTaxes(adjustedTaxes);
						}
					}
					
				}
				
				if (isModifiedBillingTax) {
					// Save TC_TIMECARD_BILLING_TAX
					Iterator<Integer> employees = billingTaxes.keySet().iterator();
					while (employees.hasNext()) {
						List<AdjustmentDto> adjustedTaxes = billingTaxes.get(employees.next());
						if (adjustedTaxes != null && !adjustedTaxes.isEmpty()) {
							gtnCalculationService.updateAdjustedBillingTaxes(adjustedTaxes);
						}
					}
				}
			}
		} catch (Exception e) {
			logger.error(e.getLocalizedMessage());
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			gtnCalculationService.saveInvoiceMessage(invoiceGroupId, "GTN-TAX", ApplicationConstants.ERROR,  null, "Error while processing adjustment. Please unconslidate and redo adjustment.");
			throw e;
		}
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void processVoidAdjustments(final Long invoiceGroupId, final Integer updateUser, String voidType, int isNetReturned) {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
		//logger.info("GtnServiceImpl -> processVoidAdjustments");
			commonDao.saveAPILog(methodName, "GTN", "processVoidAdjustments",  updateUser.toString());
		gtnCalculationDao.processVoidAdjustments(invoiceGroupId, updateUser, voidType, isNetReturned);
		} catch(Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace(), updateUser.toString());
			throw e;
		}
	}
	
	@Override
	public String getAdjustmentType(final Long invoiceGroupId) {
		// logger.info("GtnServiceImpl -> getAdjustmentType");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			return gtnCalculationDao.getAdjustmentType(invoiceGroupId);
		} catch(Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace(), null);
			throw e;
		}
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void updatePaySheetZeroNetDeduction(final Long paySheetId, BigDecimal amount) throws Exception {
		logger.info("GtnServiceImpl -> updatePaySheetZeroNetDeduction");
		gtnCalculationDao.updatePaySheetZeroNetDeduction(paySheetId, amount);
	}

	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void updatePsEorTaxes(List<GtnPaymentTaxDto> modifiedTaxes) {
		logger.info("GtnServiceImpl -> updatePsEorTaxes");
		gtnCalculationDao.updatePsEorTaxes(modifiedTaxes);
	}

	
	@Override
	public void processGarnishments(final Long invoiceGroupId, List<GtnPsDeductionDto> employeeGarnishments) throws Exception {
		logger.info("GtnServiceImpl -> processGarnishments");
		List<GtnPsPaymentDto> savedPsPayments = new ArrayList<GtnPsPaymentDto>();
		
		Iterator<GtnPsDeductionDto> employeeGarnishmentIterator = employeeGarnishments.iterator();
		
		GtnPsDeductionDto employeeGarnishment = employeeGarnishmentIterator.next();
		
		Long prePaySheetId = -1L; 
		while (employeeGarnishment != null) {
			
			prePaySheetId = employeeGarnishment.getPaySheetId();
			// Load ps_payment tables
			List<GtnPsPaymentDto> psPaymentDtoList = gtnCalculationDao.getGtnPaymentList(employeeGarnishment.getPaySheetId());
			
			while (employeeGarnishment != null && employeeGarnishment.getPaySheetId().equals(prePaySheetId)) {
				// INSERT PS DEDUCTIONS
				PsDeduction garnishmentDeduction = new PsDeduction();
				BeanUtils.copyProperties(garnishmentDeduction, employeeGarnishment);
				garnishmentDeduction.setPsDeductionId(null);
				garnishmentDeduction.setEorEmployeeMtfId(null);
				gtnCalculationDao.savePsDeduction(garnishmentDeduction);
				
				BigDecimal garnishmentAmount = employeeGarnishment.getDeductionAmount();
				for (GtnPsPaymentDto gtnPsPaymentDto : psPaymentDtoList) {
					savedPsPayments.add(gtnPsPaymentDto);
					if (gtnPsPaymentDto.getAmount().compareTo(garnishmentAmount) >= 0) {
						// Reduce full amount
						gtnPsPaymentDto.setAmount(gtnPsPaymentDto.getAmount().subtract(garnishmentAmount));
						garnishmentAmount = BigDecimal.ZERO;
						break;
					} else {
						// reduce partial amount
						garnishmentAmount = garnishmentAmount.subtract(gtnPsPaymentDto.getAmount());
						gtnPsPaymentDto.setAmount(BigDecimal.ZERO);
					}
				}
				
				if (employeeGarnishmentIterator.hasNext()) {
					employeeGarnishment = employeeGarnishmentIterator.next();
				} else {
					employeeGarnishment = null;
				}
			}
		}
		
		// Update PS PAYSHEET
		gtnCalculationDao.updatePsPaySheetForGarnishment(employeeGarnishments);
		
		// UPDATE PS PAYMENT
		gtnCalculationDao.updatePsPaymentForGarnishment(savedPsPayments);
	}


	@Override
	public void processGarnishmentCredits(Long invoiceGroupId, List<GtnGarnishmentCreditDto> employeeGarnishmentCredits)
			throws Exception {

		logger.info("GtnServiceImpl -> processGarnishmentCredits");
		List<GtnPsPaymentDto> savedPsPayments = new ArrayList<GtnPsPaymentDto>();
		
		Iterator<GtnGarnishmentCreditDto> employeeGarnishmentIterator = employeeGarnishmentCredits.iterator();
		
		GtnGarnishmentCreditDto employeeGarnishmentCreditDto = employeeGarnishmentIterator.next();
		
		Long prePaySheetId = -1L; 
		while (employeeGarnishmentCreditDto != null) {
			
			prePaySheetId = employeeGarnishmentCreditDto.getPaySheetId();
			// Load ps_payment tables
			List<GtnPsPaymentDto> psPaymentDtoList = gtnCalculationDao.getGtnPaymentList(employeeGarnishmentCreditDto.getPaySheetId());
			
			while (employeeGarnishmentCreditDto != null && employeeGarnishmentCreditDto.getPaySheetId().equals(prePaySheetId)) {
				// INSERT Garnishment credit
				GarnishmentCredit garnishmentCredit = new GarnishmentCredit();
				BeanUtils.copyProperties(garnishmentCredit, employeeGarnishmentCreditDto);
				garnishmentCredit.setEorEmployeeGarnishmentCreditId(null);
				garnishmentCredit.setTimecardDeductionId(null);
				gtnCalculationDao.saveGarnishmentCredit(garnishmentCredit);
				
				BigDecimal garnishmentCreditAmount = employeeGarnishmentCreditDto.getAmount().negate();
				for (GtnPsPaymentDto gtnPsPaymentDto : psPaymentDtoList) {
					savedPsPayments.add(gtnPsPaymentDto);
					if (gtnPsPaymentDto.getAmount().compareTo(garnishmentCreditAmount) >= 0) {
						// Reduce full amount
						gtnPsPaymentDto.setAmount(gtnPsPaymentDto.getAmount().subtract(garnishmentCreditAmount));
						garnishmentCreditAmount = BigDecimal.ZERO;
						break;
					} else {
						// reduce partial amount
						garnishmentCreditAmount = garnishmentCreditAmount.subtract(gtnPsPaymentDto.getAmount());
						gtnPsPaymentDto.setAmount(BigDecimal.ZERO);
					}
				}
				
				if (employeeGarnishmentIterator.hasNext()) {
					employeeGarnishmentCreditDto = employeeGarnishmentIterator.next();
				} else {
					employeeGarnishmentCreditDto = null;
				}
			}
		}

		// Update PS PAYSHEET
		gtnCalculationDao.updatePsPaySheetForGarnishmentCredits(employeeGarnishmentCredits);
		
		// UPDATE PS PAYMENT
		gtnCalculationDao.updatePsPaymentForGarnishment(savedPsPayments);
	
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void updateOffsettingDeductions(List<GtnGarnishmentRecoupDto> deductions) {
		logger.info("GtnServiceImpl -> updateOffsettingDeductions");
		gtnCalculationDao.updateOffsettingDeductions(deductions);
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public BankCheckNumberDto lockBankCheckNumber(PrintJobDto printJob) {
		logger.info("lockBankCheckNumber - Started");
		
		// Get the check number sequence for the invoice group
		
		long lockNumber = new Date().getTime();
		BankCheckNumberDto checkNumber = new BankCheckNumberDto();
		checkNumber.setLockNumber(lockNumber);
		checkNumber.setLockUser((int) printJob.getUserId());
		checkNumber.setBankId(printJob.getBankId());
		int updatedRows = 0;
		
		// keep check untill we get the sequnce.
		for (int i = 0; i < 30 && updatedRows < 1; i++) {
			updatedRows = checkPrintDao.lockCheckNumberForBank(checkNumber);
			try {
				Thread.sleep(500);
			} catch (InterruptedException e) {
				Thread.currentThread().interrupt();
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			}
		}
		if (updatedRows == 1) {
			checkNumber.setOk(true);
		} else {
			checkNumber.setErrorMessage("Cannot lock the Bank Check number");
		}
		logger.info("lockBankCheckNumber - Completed");
		return checkNumber;
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public int unLockBankCheckNumber(BankCheckNumberDto checkNumberDto) throws Exception {
		logger.info("unLockBankCheckNumber - Started");
		return checkPrintDao.unLockBankCheckNumber(checkNumberDto);
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public int updateBankNextCheckNumber(BankCheckNumberDto checkNumberDto) {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "update the Next Check number for the Bank", "Started", null);
		//logger.info("updateBankNextCheckNumber - Started");
		try {
			return checkPrintDao.updateBankNextCheckNumber(checkNumberDto);
		}catch(Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage(), null);
			throw e;
		}
	}
	
	public String getPreviousInvoicePayDate(Long batchId) throws Exception {
		//logger.info("getPreviousInvoicePayDate - Started");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			commonDao.saveAPILog(methodName, "GTN", "Started", null);
			return gtnCalculationDao.getPreviousInvoicePayDate(batchId);
		}catch(Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace(), null);
			throw e;
		}
		
	}
	@Override
	public void saveInvoiceLog(Long invoiceGroupId, Integer updateUser, String processType, PreInvoiceAuditDto preInvoiceAuditDto) {
		logger.info("GtnCalculationServiceImpl -> saveInvoiceLog");
		int approvalStatus = preInvoiceAuditDto.getApprovalStatus()==null ? 0 : Integer.parseInt(preInvoiceAuditDto.getApprovalStatus());
		GtnInvoiceLog invoiceLog = new GtnInvoiceLog();
		invoiceLog.setInvoiceGroupId(invoiceGroupId);
		invoiceLog.setInvoiceLogId(null);
		invoiceLog.setProcessStartTime(DateUtil.getFullDate());
		invoiceLog.setProcessType(processType);
		invoiceLog.setUpdateUser(updateUser);
		invoiceLog.setApprovalStatus(approvalStatus);
		invoiceLog.setCheckPrintDate(preInvoiceAuditDto.getCheckPrintDate());
		gtnCalculationDao.saveInvoiceLog(invoiceLog);
	}
	
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	@Override
	public BankCheckNumberDto assignCheckNumbers(BankCheckNumberDto checkNumberDto) throws Exception{
		logger.info("assignCheckNumbers - Started");
		PostGtnDto postGtnDto = new PostGtnDto();
		postGtnDto.setInvoiceGroupId(checkNumberDto.getInvoiceGroupId());
		postGtnDto.setIsFinalized(1);
		postGtnDto.setUpdateUser(checkNumberDto.getLockUser());
		postGtnDto.setProcedureReturnCode(0);
		postGtnDto.setErrorMessage("");
		postGtnDto.setIsCheckPrinting(1);
		
		// check for validations - one more time
		postGtnDto = preInvoiceAuditDao.runPostGtnByInvoiceGroupId(postGtnDto);

		if (postGtnDto.getProcedureReturnCode() < 0) {
			checkNumberDto.setErrorMessage("Post-GTN error : " + postGtnDto.getErrorMessage());
			return checkNumberDto;
		}

		// check whether check number is already assigneed
		int checkNumbersAssigned = checkPrintDao.testCheckNumbersAssigned(checkNumberDto);
		
		if (checkNumbersAssigned > 0) {
			return checkNumberDto;
		}
		
		// if no check count - mainly for fee only batches
		if (checkNumberDto.getChecksCount() > 0) {
			// update check number to PS_PAY_SHEET
			int updated = checkPrintDao.applyCheckNumbersToPaySheet(checkNumberDto);
			
			if (updated < 1) {
				checkNumberDto.setErrorMessage("Cannot apply check numbers to the Invoice Group Pay-Sheets");
				return checkNumberDto;
			}
			// check is there any employee has missing check numbers
			String message = checkPrintDao.checkMissingPaySheetCheckNumbers(checkNumberDto);
			if (StringUtils.isNotBlank(message)) {
				checkNumberDto.setErrorMessage(message);
				return checkNumberDto;
			}
			
			// check is there any employee has missing amount
			message = checkPrintDao.checkMissingPayments(checkNumberDto);
			if (StringUtils.isNotBlank(message)) {
				checkNumberDto.setErrorMessage(message);
				return checkNumberDto;
			}
			
			// update check numbers to PS_PAYMENT
			updated = checkPrintDao.applyCheckNumbersToPayments(checkNumberDto);
			if (updated <= 0) {
				checkNumberDto.setErrorMessage("Cannot apply check numbers to the Invoice Group Checks");
				return checkNumberDto;
			}
			
			// Apply check memo if any
			checkPrintDao.applyMemoLinesToChecks(checkNumberDto);
			updated = checkPrintDao.updateInvoiceGroupBank(checkNumberDto);
			
			if (updated < 1) {
				checkNumberDto.setErrorMessage("Cannot update Bank Account in the Invoice Group");
				return checkNumberDto;
			}
			
			BankCheckNumberAudit checkNumberAudit = new BankCheckNumberAudit();
			
			checkNumberAudit.setBankCheckNumberAuditId(null);
			checkNumberAudit.setBankId(checkNumberDto.getBankId());
			checkNumberAudit.setIsDleted(0);
			checkNumberAudit.setInvoiceGroupId(checkNumberDto.getInvoiceGroupId());
			checkNumberAudit.setFromCheckNumber(checkNumberDto.getFirstCheckNumber());
			checkNumberAudit.setToCheckNumber(checkNumberDto.getLastCheckNumber());
			checkNumberAudit.setCreatedOn(DateUtil.getFullDate());
			checkNumberAudit.setUpdateUser(checkNumberDto.getLockUser());
			
			// create print audit
			checkPrintDao.createCheckNumberAudit(checkNumberAudit);
			
		} else {
			checkNumberDto.setFirstCheckNumber(0);
			checkNumberDto.setLastCheckNumber(0);
			checkNumberDto.setChecksCount(0);
			checkNumberDto.setNoNewChecksInBatch(true);
			return checkNumberDto;
		}
		logger.info("assignCheckNumbers - Completed");
		return checkNumberDto;
	}


	@Override
	public String processPensionAdjustments(Long invoiceGroupId, String payDate, Integer updateUser) {
		//logger.info("GtnServiceImpl -> processPensionAdjustments");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "GTN", "processPensionAdjustments",  updateUser.toString());
	try {
		return gtnCalculationDao.processPensionAdjustments(invoiceGroupId, payDate, updateUser);
		} catch(Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message"+e.getStackTrace(),  updateUser.toString());
			throw e;
		}
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public int updateInvoiceGroupPayDate(final Long invoiceGroupId, final String payDate, Integer updateUser) throws Exception {
		logger.info("GtnCalculationServiceImpl -> updateInvoiceGroupPayDate");
		return gtnCalculationDao.updateInvoiceGroupPayDate(invoiceGroupId, payDate, updateUser);
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void taxReliefInsert(final Long invoiceGroupId, Integer updateUser) throws Exception {
		// logger.info("GtnServiceImpl -> taxReliefInsert");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "GTN", "taxReliefInsert",  updateUser.toString());
		try {
			gtnCalculationDao.taxReliefInsert(invoiceGroupId, updateUser);
		} catch(Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message"+e.getStackTrace(),  updateUser.toString());
			throw e;
		}
	}


	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW) 
	public boolean calculatedEorNonSymmetryTaxes(Integer eorId, Long invoiceGroupId, String payDate,
			Map<Integer, List<GtnDeductionDto>> deductionList, Map<String, MtdLocalTaxLimitData> mtdLocalTaxLimitData,
			Integer updateUser, PreInvoiceAuditDto invGrpDetails) throws Exception {
		logger.info("GtnServiceImpl -> calculatedEorNonSymmetryTaxes");
		String message="";
		saveInvoiceLog(invoiceGroupId, updateUser, "calculatedEorNonSymmetryTaxes", invGrpDetails);
		return eorTaxService.processEmployees(eorId, invoiceGroupId, payDate, deductionList, mtdLocalTaxLimitData, updateUser);
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW) 
	public Integer updateInvoiceTotalByInvoiceGroup(Long invoiceGroupId, Integer updateUser,PreInvoiceAuditDto invGrpDetails) throws Exception {
		try {
			this.saveInvoiceLog(invoiceGroupId, updateUser, "Start Updating Invoice Total", invGrpDetails);
			int res = preInvoiceAuditDao.updateInvoiceTotalByInvoiceGroup(invoiceGroupId);
			return res;
		}catch(Exception e) {
			throw new Exception("Error occured while updating Invoice total in GTN service" + e.getClass()+e.getMessage());
		}
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void calculateHandlingFeeByTimecard(Long invoiceGroupId) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "GTN", "taxReliefInsert",  null);
		try {
			gtnCalculationDao.calculateHandlingFeeByTimecard(invoiceGroupId);
		} catch(Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message"+e.getStackTrace(),  null);
			throw e;
		}
	}
	
	@Override
	public List<GtnInvoiceGroupTotalsDto> getInvoiceGroupTotalsByReport(Long invoiceGroupId, Integer updateUser) throws Exception{
		List<GtnInvoiceGroupTotalsDto> invoiceGroupTotals = new ArrayList<GtnInvoiceGroupTotalsDto>();
		
		invoiceGroupTotals = preInvoiceAuditDao.getInvoiceGroupTotalsByReport(invoiceGroupId,updateUser);
		
		return invoiceGroupTotals;
		
	}
	
	@Override
	public List<InvoiceGroupTotals> saveInvoiceGroupTotalsService(List<GtnInvoiceGroupTotalsDto> invoiceGroupTotalsList)throws Exception{
		
		List<InvoiceGroupTotals> results = new ArrayList<InvoiceGroupTotals>();
		for(GtnInvoiceGroupTotalsDto gtnInvoiceGroupTotalsDto :invoiceGroupTotalsList) {
			InvoiceGroupTotals invoiceGroupTotals = new InvoiceGroupTotals();
			invoiceGroupTotals.setSpName(gtnInvoiceGroupTotalsDto.getSpName());
			invoiceGroupTotals.setInvoiceTotal(gtnInvoiceGroupTotalsDto.getInvoiceTotal());
			invoiceGroupTotals.setIsDeleted(gtnInvoiceGroupTotalsDto.getIsDeleted());
			invoiceGroupTotals.setReportId(gtnInvoiceGroupTotalsDto.getReportId());
			invoiceGroupTotals.setSubReportId(gtnInvoiceGroupTotalsDto.getSubReportId());
			invoiceGroupTotals.setInvoiceGroupId(gtnInvoiceGroupTotalsDto.getInvoiceGroupId());
			invoiceGroupTotals.setCreatedBy(gtnInvoiceGroupTotalsDto.getCreatedBy());		
			SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss.SSS");
			Date createdDate = dateFormat.parse(gtnInvoiceGroupTotalsDto.getCreatedOn());
			invoiceGroupTotals.setCreatedOn(createdDate);		
			results.add(invoiceGroupTotals);
		}
		results = preInvoiceAuditDao.saveInvoiceGroupTotals(results);
		
		return results;
	}

	@Override
	public void getCheckPrintDateForAdjustmentNetZeroBatches(long invoiceGroupId) throws ParseException {
		 checkPrintDao.getCheckPrintDate(invoiceGroupId);
	}

	public BigDecimal getInvoiceTotalForNonSymmetry(Long invoiceGroupId){
		logger.info("GtnServiceImpl -> getInvoiceTotalForNonSymmetry invoiceGroupId : "+invoiceGroupId);
		return gtnCalculationDao.getInvoiceTotalForNonSymmetry(invoiceGroupId);
	}

	public Integer updateInvoiceTotalForNonSymmetry(Long invoiceGroupId, Integer updateUser,BigDecimal invoiceTotal){
		logger.info("GtnServiceImpl -> updateInvoiceTotalForNonSymmetry invoiceGroupId : "+invoiceGroupId + " updateUser : "+updateUser + " invoiceTotal : "+invoiceTotal);
		return gtnCalculationDao.updateInvoiceTotalForNonSymmetry(invoiceGroupId, updateUser, invoiceTotal);
	}

}
