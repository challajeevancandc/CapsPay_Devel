package com.capspay.service.gtn.impl;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.PreInvoiceAuditDao;
import com.capspay.dto.gtn.GtnBatchInfoDto;
import com.capspay.dto.gtn.PostGtnDto;
import com.capspay.model.gtn.InvoiceGroup;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.gtn.GtnBillingService;
import com.capspay.service.gtn.GtnBillingTaxService;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.service.gtn.GtnDeductionService;
import com.capspay.service.gtn.GtnEorTaxService;
import com.capspay.service.gtn.GtnService;
import com.capspay.service.gtn.WorkersCompensationBillingService;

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
	WorkersCompensationBillingService workersCompensationBillingService;
	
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
	public void calculateGtnDeductions(final Long invoiceGroupId, final Integer updateUser, String payDate) throws Exception {
		logger.info("GtnServiceImpl -> calculateGtnDeductions");
		deductionService.calculateGtnDeductions(invoiceGroupId, payDate);
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW) 
	public void calculatedEorTaxes(final Integer eorId, final Long invoiceGroupId, final String payDate, final Integer updateUser) throws Exception {
		logger.info("GtnServiceImpl -> calculatedEorTaxes");
		eorTaxService.processEmployees(eorId, invoiceGroupId, payDate, updateUser);
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW) 
	public void calculatedBillingTaxes(final Integer eorId, final Long invoiceGroupId, final String payDate, final Integer updateUser) throws Exception {
		logger.info("GtnServiceImpl -> calculatedBillingTaxes");
		billingTaxService.processEmployees(eorId, invoiceGroupId, payDate, updateUser);
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW) 
	public void calculatedWorkersComp(final Integer eorId, final Long invoiceGroupId, final String payDate, final Integer updateUser) throws Exception {
		logger.info("GtnServiceImpl -> calculatedWorkersComp");
		workersCompensationBillingService.processEmployees(invoiceGroupId, payDate, eorId, updateUser);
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
	public void deleteInvoiceMessage(Long invoiceGroupId) throws Exception {
		preInvoiceAuditDao.deleteInvoiceMessage(invoiceGroupId);
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW) 
	public GtnBatchInfoDto getBatchInfo(final Long batchId) throws Exception {
		logger.info("GtnCalculationServiceImpl -> getBatchInfo");
		return gtnCalculationService.getBatchInfo(batchId);
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void createPaySheetsByInvoiceGroup(final Long invoiceGroupId, final Integer updateUser, final String payDate) throws Exception {
		logger.info("GtnCalculationServiceImpl -> createPaySheetsByInvoiceGroup");
		preInvoiceAuditDao.createPaySheetsByInvoiceGroup(invoiceGroupId, updateUser, payDate);
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void updateInvoiceGroupStatus(final Long invoiceGroupId, final Integer updateUser, final String payDate, final String status, int isFinalized) throws Exception {
		logger.info("GtnCalculationServiceImpl -> updateInvoiceGroupStatus");
		InvoiceGroup ig = getEntityById(InvoiceGroup.class, invoiceGroupId);
		ig.setUpdateCount(ig.getUpdateCount() + 1);
		ig.setUpdatedBy(updateUser);
		ig.setStatus(status);
		ig.setPayDate(payDate);
		ig.setIsFinalized(isFinalized);
		preInvoiceAuditDao.saveOrUpdateInvoiceGroup(ig);
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void processFeeOnTaxes(final Long invoiceGroupId, final Integer clientId, final Integer eorId, final String payDate, final Integer updateUser) throws Exception {
		logger.info("GtnCalculationServiceImpl -> processFeeOnTaxes");
		gtnBillingService.processFeeOnTaxes(invoiceGroupId, clientId, eorId, payDate, updateUser);
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void processFeesOnWComp(final Long invoiceGroupId, final Integer clientId, final Integer eorId, final String payDate, final Integer updateUser) throws Exception {
		logger.info("GtnCalculationServiceImpl -> processFeesOnWComp");
		gtnBillingService.processFeesOnWComp(invoiceGroupId, clientId, eorId, payDate, updateUser);
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void processFeeOnGross(final Long invoiceGroupId, final Integer clientId, final Integer eorId, final String payDate, final Integer updateUser) throws Exception {
		logger.info("GtnCalculationServiceImpl -> processFeeOnGross");
		gtnBillingService.processFeeOnGross(invoiceGroupId, clientId, eorId, payDate, updateUser);
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void processFeeOnFringes(final Long invoiceGroupId, final Integer clientId, final Integer eorId, final String payDate, final Integer updateUser) throws Exception {
		logger.info("GtnCalculationServiceImpl -> processFeeOnFringes");
		gtnBillingService.processFeeOnFringes(invoiceGroupId, clientId, eorId, payDate, updateUser);
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void processBatchLevelFee(final Long invoiceGroupId, final Integer clientId, final Integer eorId, final String payDate, final Integer updateUser) throws Exception {
		logger.info("GtnCalculationServiceImpl -> processBatchLevelFee");
		gtnBillingService.processBatchLevelFee(invoiceGroupId, clientId, eorId, payDate, updateUser);
		
	}
}
