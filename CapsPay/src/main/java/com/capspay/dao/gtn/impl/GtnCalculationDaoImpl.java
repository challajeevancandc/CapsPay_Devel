package com.capspay.dao.gtn.impl;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import com.capspay.dto.eor.BatchCoverSheetDto;
import com.capspay.dto.gtn.*;
import com.capspay.model.gtn.*;
import com.capspay.model.timecard.TimecardHeader;
import com.capspay.utils.DateUtil;
import org.apache.commons.lang3.StringUtils;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.gtn.GtnCalculationDao;
import com.capspay.dto.eor.EorEmployeePermanentAddressDto;
import com.capspay.dto.projects.ReportGroupAutomationDetailDto;
import com.capspay.dto.timecard.DeductionDto;
import com.capspay.model.eor.BillingTax;
import com.capspay.model.eor.EorTax;
import com.capspay.model.reports.ReportAudit;
import com.capspay.model.reports.SubmitReportAudit;
import com.capspay.utils.GtnConstants;

import static java.lang.Long.parseLong;

@Repository
public class GtnCalculationDaoImpl implements GtnCalculationDao {
	
	private static final Logger logger = LoggerFactory.getLogger(GtnCalculationDaoImpl.class);

	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@PersistenceContext
    private EntityManager entityManager;
	
	
	@Autowired
	CommonDao commonDao;
	
	@Override
	public GtnBatchInfoDto getBatchInfo(final Long batchId) {
		logger.info("GtnCalculationDaoImpl -> getBatchInfo");
		return sessionTemplate.selectOne("gtnCalculationSqlMap.getBatchInfo", batchId);
	}
	
	@Override
	public GtnBatchInfoDto getBatchInfoByBatchIds(final List<Long> batchIds) {
		logger.info("GtnCalculationDaoImpl -> getBatchInfo");
		return sessionTemplate.selectOne("gtnCalculationSqlMap.getBatchInfoByBatchIds", batchIds);
	}
	
	@Override
	public List<TaxableGrossDto> getTaxableGrossList(final Long invoiceGroupId, final String type) {
		logger.info("GtnCalculationDaoImpl -> getTaxableGrossList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("type", type);
		return sessionTemplate.selectList("gtnCalculationSqlMap.getTaxableGrossList", params);
	}
	
	@Override
	public List<GtnAddressDto> getEmployeeAddress(final Integer eorEmployeeId, final String effectiveDate) {
		logger.info("GtnCalculationDaoImpl -> getEmployeeAddress");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("effectiveDate", effectiveDate);
		params.put("eorEmployeeId", eorEmployeeId);
		return sessionTemplate.selectList("gtnCalculationSqlMap.getEmployeeAddress", params);
	}
	
	@Override
	public List<GtnYtdTaxGrossDto> getEorEmployeeYtdList(final Integer eorId, final Long invoiceGroupId, final Integer eorEmployeeId, final String payDate) {
		logger.info("GtnCalculationDaoImpl -> getEorEmployeeYtdList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("payDate", payDate);
		params.put("eorEmployeeId", null);
		return sessionTemplate.selectList("gtnCalculationSqlMap.getEorEmployeeYtdList", params);
	}
	
	@Override
	public List<GtnYtdTaxGrossDto> getEorEmployeeYtdForAdjustmentList(int eorId, Long invoiceGroupId, Integer eorEmployeeId, String payDate) {
		logger.info("GtnCalculationDaoImpl -> getEorEmployeeYtdForAdjustmentList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("payDate", payDate);
		//params.put("eorEmployeeId", null);
		return sessionTemplate.selectList("gtnCalculationSqlMap.getEorEmployeeYtdForAdjustmentList", params);
	}
	
	@Override
	public List<GtnYtdTaxGrossDto> getEorEmployeeMtdList(final Integer eorId, final Long invoiceGroupId, final Integer eorEmployeeId, final String payDate) {
		logger.info("GtnCalculationDaoImpl -> getEorEmployeeMtdList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		//params.put("eorEmployeeId", eorEmployeeId);
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("payDate", payDate);
		return sessionTemplate.selectList("gtnCalculationSqlMap.getEorEmployeeMtdList", params);
	}
	
	@Override
	public List<GtnYtdTaxGrossDto> getEorEmployeeQtdList(final Integer eorId, final Long invoiceGroupId, final Integer eorEmployeeId, final String payDate) {
		logger.info("GtnCalculationDaoImpl -> getEorEmployeeQtdList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("payDate", payDate);
		return sessionTemplate.selectList("gtnCalculationSqlMap.getEorEmployeeQtdList", params);
	}
	
	@Override
	public List<GtnFcrData> getEorFcrList(String payDate) {
		logger.info("GtnCalculationDaoImpl -> getEorFcrList");
		return sessionTemplate.selectList("gtnCalculationSqlMap.getEorFcrList", payDate);
	}
	
	@Override
	public List<GtnNonSymmetryTaxDataDto> getEorNonSymmetryTaxList(Long invoiceGroupId, String payDate) {
		logger.info("GtnCalculationDaoImpl -> getEorNonSymmetryTaxList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("payDate", payDate);
		
		return sessionTemplate.selectList("gtnCalculationSqlMap.getEorNonSymmetryTaxList", params);
	}
	
	@Override
	public List<GtnNonSymmetryTaxDataDto> getBillingNonSymmetryTaxList(Long invoiceGroupId, String payDate) {
		logger.info("GtnCalculationDaoImpl -> getBillingNonSymmetryTaxList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("payDate", payDate);
		
		return sessionTemplate.selectList("gtnCalculationSqlMap.getNonSymmetryBillingTaxList", params);
	}
	
	@Override
	public String getOriginalPayDate(Long invoiceGroupId) {
		logger.info("GtnCalculationDaoImpl -> getOriginalPayDate");
		return sessionTemplate.selectOne("gtnCalculationSqlMap.getOriginalPayDate", invoiceGroupId);
	}
	
	@Override
	public List<GtnYtdTaxGrossDto> getEorEmployeeCurrentPeriodList(final Integer eorId, final Long invoiceGroupId, final Integer eorEmployeeId, final String payDate, String payFrequency, Integer payPeriod) {
		logger.info("GtnCalculationDaoImpl -> getEorEmployeeCurrentPeriodList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("payDate", payDate);
		params.put("payFrequency", payFrequency);
		params.put("payPeriod", payPeriod);
		
		return sessionTemplate.selectList("gtnCalculationSqlMap.getEorEmployeeCurrentPeriodList", params);
	}
	
	@Override
	public List<GtnStateW4Dto> getStateW4Info(final Long invoiceGroupId, String stateCode, final String payDate) {
		logger.info("GtnCalculationDaoImpl -> getStateW4Info");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("payDate", payDate);
		if(stateCode.equals("")) {
			params.put("stateCode", null);
		}else {
			params.put("stateCode", stateCode);
		}
		
		return sessionTemplate.selectList("gtnCalculationSqlMap.getStateW4Info", params);
	}
	
	@Override
	public List<GtnFederalWhCertificateDto> getFedW4Info(final Long invoiceGroupId, final String effectiveDate, final String effectiveAddressDate) {
		logger.info("GtnCalculationDaoImpl -> getFedW4Info");
		Map<String, Object> params = new HashMap<String, Object>();
		//params.put("eorEmployeeId", eorEmployeeId);
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("effectiveDate", effectiveDate);
		params.put("effectiveAddressDate", effectiveAddressDate);
		return sessionTemplate.selectList("gtnCalculationSqlMap.getFedW4Info", params);
	}

	
	@Override
	public void updateEorEmployeePermanentAddress(EorEmployeePermanentAddressDto employeePermanentAddressDto) {
		logger.info("GtnCalculationDaoImpl -> updateEorEmployeePermanentAddress");
		sessionTemplate.update("gtnCalculationSqlMap.updateEorEmployeePermanentAddress", employeePermanentAddressDto);
	}
	
	@Override
	public void saveOrUpdateEorTaxes(EorTax eorTax) {
		//logger.info("GtnCalculationDaoImpl -> saveOrUpdateEorTaxes");
		entityManager.persist(eorTax);
		entityManager.flush();
	}

	@Override
	public Integer getInvoicesInInvoiceGroup(Long invoiceGroupId) {
		logger.info("GtnCalculationDaoImpl -> getInvoicesInInvoiceGroup");
		return sessionTemplate.selectOne("gtnCalculationSqlMap.getInvoicesInInvoiceGroup", invoiceGroupId);
	}
	
	@Override
	public List<GtnYtdTaxGrossDto> getEorEmployeeBillingYtdList(Integer eorId, Long invoiceGroupId, Integer eorEmployeeId, String payDate) {
		logger.info("GtnCalculationDaoImpl -> getEorEmployeeBillingYtdList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		//params.put("eorEmployeeId", eorEmployeeId);
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("payDate", payDate);
		return sessionTemplate.selectList("gtnCalculationSqlMap.getEorEmployeeBillingYtdList", params);
	}
	
	@Override
	public List<GtnYtdTaxGrossDto> getEorEmployeeBillingYtdForAdjustmentList(int eorId, Long invoiceGroupId, Integer eorEmployeeId, String payDate) {
		logger.info("GtnCalculationDaoImpl -> getEorEmployeeBillingYtdForAdjustmentList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		//params.put("eorEmployeeId", eorEmployeeId);
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("payDate", payDate);
		return sessionTemplate.selectList("gtnCalculationSqlMap.getEorEmployeeBillingYtdForAdjustmentList", params);
	}
	
	@Override
	public List<GtnYtdTaxGrossDto> getEorEmployeeBillingQtdList(Integer eorId, Long invoiceGroupId, Integer eorEmployeeId, String payDate) {
		logger.info("GtnCalculationDaoImpl -> getEorEmployeeBillingQtdList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		//params.put("eorEmployeeId", eorEmployeeId);
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("payDate", payDate);
		return sessionTemplate.selectList("gtnCalculationSqlMap.getEorEmployeeBillingQtdList", params);
	}

	@Override
	public List<GtnYtdTaxGrossDto> getEorEmployeeBillingMtdList(Integer eorId, Long invoiceGroupId, Integer eorEmployeeId, String payDate) {
		logger.info("GtnCalculationDaoImpl -> getEorEmployeeBillingMtdList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		//params.put("eorEmployeeId", null);
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("payDate", payDate);
		return sessionTemplate.selectList("gtnCalculationSqlMap.getEorEmployeeBillingMtdList", params);
	}
	
	@Override
	public List<GtnYtdTaxGrossDto> getBillingEmployeeCurrentPeriodList(Integer eorId, Long invoiceGroupId, Integer eorEmployeeId, String payDate, String payFrequency, Integer payPeriod) {
		logger.info("GtnCalculationDaoImpl -> getBillingEmployeeCurrentPeriodList");
		
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("payDate", payDate);
		params.put("payFrequency", payFrequency);
		params.put("payPeriod", payPeriod);
		return sessionTemplate.selectList("gtnCalculationSqlMap.getBillingEmployeeCurrentPeriodList", params);
	}

	@Override
	public List<GtnSutaRateDto> getBillingStateUnemploymentList(Integer eorId, Integer clientId, Long invoiceGroupId, String effectiveDate) {
		logger.info("GtnCalculationDaoImpl -> getBillingStateUnemploymentList");
		
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("clientId", clientId);
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("effectiveDate", effectiveDate);
		return sessionTemplate.selectList("gtnCalculationSqlMap.getBillingStateUnemploymentList", params);
	}

	@Override
	public List<GtnSutaRateDto> getEorStateUnemploymentList(Integer eorId, Long invoiceGroupId, String effectiveDate) {
		logger.info("GtnCalculationDaoImpl -> getEorStateUnemploymentList");
		
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("effectiveDate", effectiveDate);
		return sessionTemplate.selectList("gtnCalculationSqlMap.getEorStateUnemploymentList", params);
	}
	
	@Override
	public void saveOrUpdateBillingTaxes(BillingTax billingTax) {
		//logger.info("GtnCalculationDaoImpl -> saveOrUpdateBillingTaxes");
		entityManager.persist(billingTax);
		entityManager.flush();
	}
	
	@Override
	public List<GtnFcrData> getBillingFcrList(Long invoiceGroupId, String payDate) {
		logger.info("GtnCalculationDaoImpl -> getBillingFcrList");
		
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("payDate", payDate);
		return sessionTemplate.selectList("gtnCalculationSqlMap.getBillingFcrList", params);
	}
	
	@Override
	public List<GtnOhioJeddDto> getJeddInfo() {
		logger.info("GtnCalculationDaoImpl -> getJeddInfo");
		return sessionTemplate.selectList("gtnCalculationSqlMap.getJeddInfo");
	}
	
	@Override
	public List<GtnTaxTypeDto> getBillingTaxList() {
		logger.info("GtnCalculationDaoImpl -> getBillingTaxList");
		return sessionTemplate.selectList("gtnCalculationSqlMap.getBillingTaxList");
	}
	
	@Override
	public List<GtnTaxTypeDto> getEorTaxList() {
		logger.info("GtnCalculationDaoImpl -> getEorTaxList");
		return sessionTemplate.selectList("gtnCalculationSqlMap.getEorTaxList");
	}
	
	@Override
	public List<CompableGrossDto> getCompableGrossList(Long invoiceGroupId) {
		logger.info("WorkersCompensationBillingDaoImpl -> getCompableGrossList");
		List<CompableGrossDto> compableGrossList = new ArrayList<CompableGrossDto>();
		compableGrossList = sessionTemplate.selectList("wcMappingSqlMap.getCompableGrossList", invoiceGroupId);
		return compableGrossList;
	}
	
	@Override
	public List<GtnEmployeePaymentDto> getEorEmployeePaymentList(final Long invoiceGroupId, final Integer eorEmployeeId) {
		logger.info("GtnCalculationDaoImpl -> getEorEmployeePaymentList");
		return sessionTemplate.selectList("gtnCalculationSqlMap.getEorEmployeePaymentList", eorEmployeeId);
	}
	
	
	@Override
	public List<GtnReissuePaymentDto> getReissueEmployeeDetails(final Long invoiceGroupId) {
		//logger.info("GtnCalculationDaoImpl -> getReissueEmployeeDetails");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			commonDao.saveAPILog(methodName, "GTN", "getReissueEmployeeDetails", null);
			return sessionTemplate.selectList("gtnCalculationSqlMap.getReissueEmployeeDetails", invoiceGroupId);
		}catch(Exception e){
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace(), null);
			throw e;
		}
		
}
	
	@Override
	public List<GtnPaymentDto> getPaymentList(final Long invoiceGroupId) {
		logger.info("GtnCalculationDaoImpl -> getPaymentList");
		return sessionTemplate.selectList("gtnCalculationSqlMap.getPaymentList", invoiceGroupId);
	}
	
	@Override
	public void savePayment(Payment payment) {
		logger.info("GtnCalculationDaoImpl -> savePayment");
		entityManager.persist(payment);
		entityManager.flush();
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void updatePaySheet(final Long paySheetId, BigDecimal netAmount, int updateUser) {
		logger.info("GtnCalculationDaoImpl -> getEorStateUnemploymentList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("paySheetId", paySheetId);
		params.put("netAmount", netAmount);
		params.put("updateUser", updateUser);
		sessionTemplate.update("gtnCalculationSqlMap.updatePaySheet", params);
	}
	
	@Override
	public void deleteEmployeeCheckPayments(Long invoiceGroupId) {
		sessionTemplate.update("gtnCalculationSqlMap.deleteEmployeeCheckPayments", invoiceGroupId);
	}
	
	
	@Override
	public void deletePsPaymentsByPaySheetId(Long paySheetId) {
		sessionTemplate.update("gtnCalculationSqlMap.deletePsPaymentsByPaySheetId", paySheetId);
	}
	
	@Override
	public void saveOrUpdateMinorTrustFunds(Long invoiceGroupId, String payDate, Integer updateUser) {
		logger.info("GtnCalculationDaoImpl -> saveOrUpdateMinorTrustFunds");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("payDate", payDate);
		params.put("updateUser", updateUser);
		sessionTemplate.update("gtnCalculationSqlMap.saveOrUpdateMinorTrustFunds", params);
		
	}
	
	@Override
	public List<ReportGroupAutomationDetailDto> getReportGroupAutomationDetailList(Integer projectId, Integer reportGroupId) {
		logger.info("GtnCalculationDaoImpl -> getReportGroupAutomationDetailList" + " Project Id " + projectId + " Report Group Id " + reportGroupId);
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectId", projectId);
		params.put("reportGroupId", reportGroupId);
		return sessionTemplate.selectList("gtnCalculationSqlMap.getReportGroupAutomationDetailList", params);
	}
	
	@Override
	public List<String> fetchCpjnRowsForInvoiceGroup(final Long invoiceGroupId) {
		logger.info("GtnCalculationDaoImpl -> fetchCPJNRowsForInvoiceGroup" + " Invoice Group Id " + invoiceGroupId);
		return sessionTemplate.selectList("gtnCalculationSqlMap.fetchCpjnRowsForInvoiceGroup", invoiceGroupId);
	}
	
	@Override
	public ReportGroupAutomationDetailDto getAutomatedReportByName(final String automatedReportName) {
		return sessionTemplate.selectOne("reportSqlMap.getReportGroupAutomationDetailByName", automatedReportName);
	}
	
	@Override
	public Integer getAuditRowIdByName(final String fileName, final String fileExt) {
		logger.info("GtnCalculationDaoImpl -> getAuditRowIdByName");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("fileExt", fileExt);
		params.put("fileName", fileName);
		return sessionTemplate.selectOne("reportAuditSqlMap.getAuditRowIdByName", params);
	}

	@Override
	public ReportAudit insertReportAuditRow(ReportAudit auditRow) {
		auditRow = entityManager.merge(auditRow);
		entityManager.flush();
		return auditRow;
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void updateInvoiceGroupStatus(final Long invoiceGroupId, final String status) {
		//logger.info("GtnCalculationDaoImpl -> updateInvoiceGroupStatus" + " Invoice Group Id " + invoiceGroupId + " Status " + status);
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "Invoice Group Id "+ invoiceGroupId, "Status"+status,null);
		InvoiceGroup invoiceGroup = commonDao.getEntityById(InvoiceGroup.class, invoiceGroupId);
		invoiceGroup.setStatus(status);
		invoiceGroup.setUpdatedOn(DateUtil.getFullDate());
		invoiceGroup.setInvoiceGroupId(invoiceGroupId);
		try {
			invoiceGroup= entityManager.merge(invoiceGroup);
		}catch(Exception e) {
			 commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage(), null);
			 throw e;
		}
	}
	
	@Override
	public int updateInvoiceGroupPayDate(final Long invoiceGroupId, final String payDate, Integer updateUser) {
		logger.info("GtnCalculationDaoImpl -> updateInvoiceGroupPayDate");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("payDate", payDate);
		params.put("updateUser", updateUser);
		return sessionTemplate.update("gtnCalculationSqlMap.updateInvoiceGroupPayDate", params);
	}
	
	@Override
	public int setChecksPrinted(final Long invoiceGroupId) {
		//logger.info("GtnCalculationDaoImpl -> setChecksPrinted");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "CHECKPRINT", "setChecksPrinted", null);
		try {
			return sessionTemplate.update("gtnCalculationSqlMap.setChecksPrinted", invoiceGroupId);
		}catch(Exception e) {
			commonDao.saveAPILog(methodName, "CHECKPRINT", "Exception Message : "+e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage(), null);
			throw e;
		}
	}
	
	@Override
	public int setAutoChecksPrinted(final Long invoiceGroupId) {
		logger.info("GtnCalculationDaoImpl -> setAutoChecksPrinted");
		return sessionTemplate.update("gtnCalculationSqlMap.setAutoChecksPrinted", invoiceGroupId);
	}
	
	@Override
	public int updatetFlagsForSkipAutoChecksPrint(final Long invoiceGroupId) {
		logger.info("GtnCalculationDaoImpl -> updatetFlagsForSkipAutoChecksPrint");
		return sessionTemplate.update("gtnCalculationSqlMap.updatetFlagsForSkipAutoChecksPrint", invoiceGroupId);
	}
	
	@Override
	public String reIssueChecks(Long invoiceGroupId, String payDate, Integer updateUser) {
		//logger.info("GtnCalculationDaoImpl -> reIssueChecks");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "GTN", "reIssueChecks",updateUser.toString());
		Map<String, Object> params = new HashMap<String, Object>();
		String result = "";
		try {
			params.put("invoiceGroupId", invoiceGroupId);
			params.put("payDate", payDate);
			params.put("updateUser", updateUser);
			sessionTemplate.selectOne("gtnCalculationSqlMap.reIssueChecks", params);
			result = "Processed";
		} catch (Exception e) {
			result = "Errored";
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+result,updateUser.toString());
			throw e;
		}
		return result;
	}
	
	@Override
	public List<MtdLocalTaxLimitData> getMtdLocalTaxLimitList() {
		logger.info("GtnCalculationDaoImpl -> getMtdLocalTaxLimitList");
		return sessionTemplate.selectList("gtnCalculationSqlMap.getMtdLocalTaxLimitList");
	}
	
	@Override
	public String createNegativesForAdjustments(Long invoiceGroupId, Integer updateUser) {
		logger.info("GtnCalculationDaoImpl -> createNegativesForAdjustments");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "GTN", "createNegativesForAdjustments",  updateUser.toString());
		Map<String, Object> params = new HashMap<String, Object>();
		String result = "";
		try {
			params.put("invoiceGroupId", invoiceGroupId);
			params.put("updateUser", updateUser);
			params.put("message", null);
			sessionTemplate.selectOne("gtnCalculationSqlMap.createNegativesForAdjustments", params);
			result = params.get("message").toString();
		} catch (Exception e) {
			result = "Errored";
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+result, updateUser.toString());
			throw e;
		}
		return result;
	}
	
	@Override
	public void createPositivesForCustomCreditDebitAdjustments(Long invoiceGroupId, Integer updateUser) {
		logger.info("GtnCalculationDaoImpl -> createPositivesForCustomCreditDebitAdjustments");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("updateUser", updateUser);
		sessionTemplate.insert("gtnCalculationSqlMap.createPositivesForCustomCreditDebitAdjustments", params);
	}

	@Override
	public void updateAdjustedEorTaxes(List<AdjustmentDto> adjustmentTaxes) {
		logger.info("GtnCalculationDaoImpl -> updateEorTaxes");
		sessionTemplate.update("gtnCalculationSqlMap.updateAdjustedEorTaxes", adjustmentTaxes);
	}
	
	@Override
	public void updatePsEorTaxes(List<GtnPaymentTaxDto> psEorTaxes) {
		logger.info("GtnCalculationDaoImpl -> updatePsEorTaxAmounts");
		sessionTemplate.update("gtnCalculationSqlMap.updatePsEorTaxes", psEorTaxes);
	}
	
	

	@Override
	public void updateAdjustedBillingTaxes(List<AdjustmentDto> adjustmentTaxes) {
		logger.info("GtnCalculationDaoImpl -> updateBillingTax");
		sessionTemplate.update("gtnCalculationSqlMap.updateAdjustedBillingTaxes", adjustmentTaxes);
	}

	@Override
	public List<AdjustmentDto> getAdjustmentList(Long invoiceGroupId) {
		logger.info("GtnCalculationDaoImpl -> getAdjustmentList");
		return sessionTemplate.selectList("gtnCalculationSqlMap.getAdjustmentList", invoiceGroupId);
	}
	
	
	@Override
	public void updatePaySheetZeroNetDeduction(final Long paySheetId, BigDecimal amount) {
		logger.info("GtnCalculationDaoImpl -> updatePaySheetZeroNetDeduction");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("paySheetId", paySheetId);
		params.put("amount", amount);
		sessionTemplate.update("gtnCalculationSqlMap.updatePaySheetZeroNetDeduction", params);
	}
	
	@Override
	public String getAdjustmentType(Long invoiceGroupId) {
		logger.info("GtnCalculationDaoImpl -> getAdjustmentList");
		return sessionTemplate.selectOne("gtnCalculationSqlMap.getAdjustmentType", invoiceGroupId);
	}
	
	@Override
	public List<GtnGarnishmentDto> getGarnishmentList(final Long invoiceGroupId, final String payDate) {
		logger.info("GtnCalculationDaoImpl -> getGarnishmentList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("payDate", payDate);
		return sessionTemplate.selectList("gtnCalculationSqlMap.getGarnishmentList", params);
	}
	
	
	@Override
	public List<GtnPsPaymentDto> getGtnPaymentList(final Long paySheetId) {
		logger.info("GtnCalculationDaoImpl -> getGtnPaymentList");
		return sessionTemplate.selectList("gtnCalculationSqlMap.getGtnPaymentList", paySheetId);
	}
	
	@Override
	public void savePsDeduction(PsDeduction psDeduction) {
		logger.info("GtnCalculationDaoImpl -> savePsDeduction");
		entityManager.persist(psDeduction);
		entityManager.flush();
	}
	
	@Override
	public void updatePsPaySheetForGarnishment(List<GtnPsDeductionDto> employeeGarnishments) {
		logger.info("GtnCalculationDaoImpl -> updatePsPaySheetForGarnishment");
		sessionTemplate.update("gtnCalculationSqlMap.updatePsPaySheetForGarnishment", employeeGarnishments);
	}
	
	@Override
	public void updatePsPaySheetForGarnishmentCredits(List<GtnGarnishmentCreditDto> employeeGarnishments) {
		logger.info("GtnCalculationDaoImpl -> updatePsPaySheetForGarnishment");
		sessionTemplate.update("gtnCalculationSqlMap.updatePsPaySheetForGarnishmentCredits", employeeGarnishments);
	}
	
	@Override
	public void updatePsPaymentForGarnishment(List<GtnPsPaymentDto> savedPsPayments) {
		logger.info("GtnCalculationDaoImpl -> updatePsPaySheetForGarnishment");
		sessionTemplate.update("gtnCalculationSqlMap.updatePsPaymentForGarnishment", savedPsPayments);
	}
	
	@Override
	public List<GtnGarnishmentWorkPeriod> getGarnishmentWorkPeriodList(final Long invoiceGroupId, final Integer eorEmployeeId, final Integer eorEmployeeGarnishmentId) {
		logger.info("GtnCalculationDaoImpl -> getGarnishmentList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("eorEmployeeGarnishmentId", eorEmployeeGarnishmentId);
		return sessionTemplate.selectList("gtnCalculationSqlMap.getGarnishmentWorkPeriodList", params);
	}
	
	@Override
	public void processVoidAdjustments(final Long invoiceGroupId, final Integer updateUser, String voidType, int isNetReturned) {
		//logger.info("GtnCalculationDaoImpl -> updatePsPaySheetForGarnishment");
		Map<String, Object> params = new HashMap<String, Object>();
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "GTN", "updatePsPaySheetForGarnishment",  updateUser.toString());
		try {
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("updateUser", updateUser);
		params.put("isNetReturned", isNetReturned);
		params.put("voidType", voidType);
		sessionTemplate.update("gtnCalculationSqlMap.processVoidAdjustments", params);
		}catch(Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace(), updateUser.toString());
			throw e;
		}
	}
	@Override
	public SubmitReportAudit saveSubmitReportAuditRow(SubmitReportAudit auditRow) {
		auditRow = entityManager.merge(auditRow);
		entityManager.flush();
		return auditRow;
	}
	
	@Override
	public void saveGarnishmentCredit(GarnishmentCredit garnishmentCredit) {
		logger.info("GtnCalculationDaoImpl -> saveGarnishmentCredit");
		entityManager.persist(garnishmentCredit);
		entityManager.flush();
	}
	
	@Override
	public List<DeductionDto> getOffsettingDeductionsByPaySheetId(final Long paySheetId) {
		logger.info("GtnCalculationDaoImpl -> saveGarnishmentCredit");
		return sessionTemplate.selectList("gtnCalculationSqlMap.getOffsettingDeductionsByPaySheetId", paySheetId);
	}
	
	@Override
	public void updateFirstPreInvoicedDateByInvoiceGroupId(Long invoiceGroupId) {
		//logger.info("GtnCalculationDaoImpl -> updateFirstPreInvoicedDateByInvoiceGroupId");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			commonDao.saveAPILog(methodName, "GTN", "New Token Creation", null);
			sessionTemplate.selectList("gtnCalculationSqlMap.updateFirstPreInvoicedDateByInvoiceGroupId", invoiceGroupId);
		}catch(Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace(), null);
			throw e;
		}
		 
	}
	
	@Override
	public List<GtnGarnishmentRecoupDto> getGarnishmentPeriodRecoupAndNetAmountByPaySheetId(final Long paySheetId, Integer workPeriod) {
		logger.info("GtnCalculationDaoImpl -> getGarnishmentPeriodRecoupAndNetAmountByPaySheetId");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("paySheetId", paySheetId);
		params.put("workPeriod", workPeriod);
		return sessionTemplate.selectList("gtnCalculationSqlMap.getGarnishmentPeriodRecoupAndNetAmountByPaySheetId", params);
	}
	
	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	
	@Override
	public void updateOffsettingDeductions(List<GtnGarnishmentRecoupDto> deductions) {
		logger.info("GtnCalculationDaoImpl -> updateOffsettingDeductions");
		sessionTemplate.update("gtnCalculationSqlMap.updateOffsettingDeductions", deductions);
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void saveInvoiceLog(GtnInvoiceLog invoiceLog) {
		logger.info("GtnCalculationDaoImpl -> saveInvoiceLog" + " Invoice Log " + invoiceLog.getInvoiceGroupId());
		entityManager.persist(invoiceLog);
		entityManager.flush();
	}

	@Override
	public BigDecimal validTax(Long invoiceGroupIId,Long timecardHeaderId, Integer eorEmployeeId, Integer taxTypeId) {
		logger.info("GtnCalculationDaoImpl -> validTax");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupIId", invoiceGroupIId);
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("taxTypeId", taxTypeId);
		return  sessionTemplate.selectOne("gtnCalculationSqlMap.validTax", params);
	}
	@Override
	public 	int isOptOUtTax(Long timecardHeaderId, String taxType) {
		//logger.info("GtnCalculationDaoImpl -> isOptOUtTax");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("taxType", taxType);
		return sessionTemplate.selectOne("gtnCalculationSqlMap.optOutTax", params);
	}

	@Override
	public GtnFlatTaxDto getFlatTaxLimit(Long timecardHeaderId, Integer eorEmployeeId, Integer taxTypeId, String type) {
		logger.info("GtnCalculationDaoImpl -> getFlatTaxLimit");
		
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("taxTypeId", taxTypeId);
		
		if (type != null && type.equals(GtnConstants.EOR)) {
			params.put("isEor", 1);
		} else {
			params.put("isEor", 0);
		}
		
		return sessionTemplate.selectOne("gtnCalculationSqlMap.getFlatTaxLimit", params);
	}

	@Override
	public String processPensionAdjustments(Long invoiceGroupId, String payDate, Integer updateUser) {
		//logger.info("GtnCalculationDaoImpl -> processPensionAdjustments");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "GTN", "processPensionAdjustments",  updateUser.toString());
		Map<String, Object> params = new HashMap<String, Object>();
		String result = "";
		try {
			params.put("invoiceGroupId", invoiceGroupId);
			params.put("payDate", payDate);
			params.put("updateUser", updateUser);
			sessionTemplate.selectOne("gtnCalculationSqlMap.processPensionAdjustments", params);
			result = "Processed";
			commonDao.saveAPILog(methodName, "GTN", "Processed"+result,  updateUser.toString());
		} catch (Exception e) {
			//logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			 commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace(), null);
			throw e;
			/*result = "Errored";*/
		}
		return result;
	}
	
	@Override
	public List<GtnStateW4Dto> getCurrentFedW4Info(final Integer eorEmployeeId, final String payDate) {
		logger.info("GtnCalculationDaoImpl -> getStateW4Info");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("payDate", payDate);
		return sessionTemplate.selectList("gtnCalculationSqlMap.getCurrentFedW4Info", params);
	}
	
	public void updatePaySheetForFMS(Long paySheetId, String fileRefId) {
		logger.info("updatePaySheetForFMS");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("paySheetId", paySheetId);
		params.put("fileRefId", fileRefId);
		sessionTemplate.selectList("gtnCalculationSqlMap.updatePaySheetForFMS", params);
	}
	@Override
	public void updatePaySheetForFMSIsOverride(Long paySheetId) {
		logger.info("updatePaySheetForFMS");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("paySheetId", paySheetId);
		sessionTemplate.selectList("gtnCalculationSqlMap.updatePaySheetForFMSIsOverride", params);
	}

	public String getPreviousInvoicePayDate(Long batchId) {
		//logger.info("getPreviousInvoicePayDate");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			commonDao.saveAPILog(methodName, "GTN", "getPreviousInvoicePayDate",  null);
			String invoiceDate = sessionTemplate.selectOne("gtnCalculationSqlMap.getPreviousInvoicePayDate", batchId);
			return invoiceDate;
		}catch(Exception e) {
			commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace(),  null);
			throw e;
		}
		
		
	}
	
	@Override
	public int getTotalExemptFromStateW4(final Integer eorEmployeeId, final String stateCode, final String payDate) {
		logger.info("GtnCalculationDaoImpl -> getTotalExemptFromStateW4");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("payDate", payDate);
		params.put("stateCode", stateCode);
		return sessionTemplate.selectOne("gtnCalculationSqlMap.getTotalExemptFromStateW4", params);
	}
	
	@Override
	public void taxReliefInsert(Long invoiceGroupId, Integer updateUser) {
		logger.info("GtnCalculationDaoImpl -> taxReliefInsert");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("updateUser", updateUser);
		sessionTemplate.update("gtnCalculationSqlMap.taxReliefInsert", params);
	}

	@Override
	public BigDecimal getEorEmployeeCheckAmount(Long invoiceGroupId,Integer eorEmployeeId,Long paySheetId) {
		logger.info("GtnCalculationDaoImpl -> getEorEmployeeCheckAmount");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("paySheetId", paySheetId);
		return sessionTemplate.selectOne("gtnCalculationSqlMap.getEorEmployeeCheckAmount", params);
	}

	@Override
	public void updateEorEmployeeCheckAmount(Long invoiceGroupId, Integer eorEmployeeId, BigDecimal diffAmount) {
		logger.info("GtnCalculationDaoImpl -> updateEorEmployeeCheckAmount");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("diffAmount", diffAmount);
		sessionTemplate.update("gtnCalculationSqlMap.updateEorEmployeeCheckAmount", params);
		
	}
	
	@Override
	public void updateInvoiceProcesStatus(final Long invoiceGroupId,  int status) {
		//logger.info("GtnCalculationDaoImpl -> updateInvoiceProcesStatus" + " Invoice Group Id " + invoiceGroupId + " Status " + status);
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "Invoice Group Id"+invoiceGroupId, "Status"+status, null);
		try {
			Map<String, Object> params = new HashMap<String, Object>();
			params.put("invoiceGroupId", invoiceGroupId);
			params.put("status", status);
			sessionTemplate.update("gtnCalculationSqlMap.updateInvoiceProcesStatus", params);
		}catch(Exception e){
			commonDao.saveAPILog(methodName, "Exception Message "+e.getStackTrace(), "Status"+status, null);
			throw e;
			
		}
		
	}

	@Override
	public void updateInvoiceGroupStatus(List<Long> invoiceGroupIds) {		
		InvoiceGroup invoiceGroup = new InvoiceGroup();
		for(Long invoiceGroupId : invoiceGroupIds) {			
			invoiceGroup=commonDao.getEntityById(InvoiceGroup.class,invoiceGroupId);
		    invoiceGroup.setInvoiceGroupId(invoiceGroupId);
			invoiceGroup.setStatus("QUEUE");
			invoiceGroup.setUpdatedOn(DateUtil.getFullDate());
			invoiceGroup= entityManager.merge(invoiceGroup);			
		}		
	}
	
	@Override
	public List<Long> getInvoiceGroupIdsByProcessStatus(List<Long> invoiceGroupIds){
		logger.info("GtnCalculationDaoImpl -> getInvoiceGroupIdsByProcessStatus");
		String inParam=StringUtils.join(invoiceGroupIds, ',');
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupIds",inParam );
		return sessionTemplate.selectList("gtnCalculationSqlMap.getInvoiceGroupIdsByProcessStatus", params);
		
	}
	
	@Override
	public void getHandlingFeeByTimecard(Long invoiceGroupId) {
		sessionTemplate.selectOne("gtnCalculationSqlMap.getHandlingFeeByTimecard", invoiceGroupId);		
	}
	@Override
	@Transactional (propagation = Propagation.REQUIRED)
	public void getInvoiceTotalCompare(Long invoiceGroupId,Integer updateUser) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId",invoiceGroupId);
		params.put("updateUser",updateUser);
		sessionTemplate.selectOne("gtnCalculationSqlMap.getInvoiceTotalCompare", params);
	}
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void deleteInvoiceGroupDetails(Long invoiceGroupId,Integer updateUser) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId",invoiceGroupId);
		params.put("updateUser",updateUser);
		sessionTemplate.update("gtnCalculationSqlMap.deleteInvoiceGroupDetails", params);
	}
	@Override
	@Transactional (propagation = Propagation.REQUIRED)
	public Integer checkFinalizeStatus(Long invoiceGroupId) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId",invoiceGroupId);
		return sessionTemplate.selectOne("gtnCalculationSqlMap.checkFinalizeStatus", params);
		
	}
	
	@Override
	public int setIsReadyToPrint(Long invoiceGroupId, Integer bankId) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId",invoiceGroupId);
		params.put("bankId",bankId);
		return sessionTemplate.update("gtnCalculationSqlMap.setIsReadyToPrint", params);
	}
	
	@Override
	public List<TaxOverrideAmountDto> getTaxOverrideAmountList(Long invoiceGroupId){
		return sessionTemplate.selectList("gtnCalculationSqlMap.getTaxOverrideAmountList", invoiceGroupId);
	}

	@Override
	public void calculateHandlingFeeByTimecard(Long invoiceGroupId) {
		sessionTemplate.selectOne("gtnCalculationSqlMap.calculateHandlingFeeByTimecard", invoiceGroupId);		
	}

	@Override
	public void saveHomePlanContractPaidEmployees(HomePlanContractPaidEmployees homePlanContractPaidEmployees) throws Exception {
		logger.info("GtnCalculationDaoImpl -> saveHomePlanContractPaidEmployees eor employee id "+homePlanContractPaidEmployees.getEorEmployeeId()+" union local id "+homePlanContractPaidEmployees.getUnionLocalId());
		entityManager.persist(homePlanContractPaidEmployees);
		entityManager.flush();
	}

	@Override
	public List<HomePlanContractPaidEmployeesDto> getHomePlanContractPaidEmployeesByInvoiceGroupId(String invoiceGroupIds) throws Exception {
		List<HomePlanContractPaidEmployeesDto> homePlanContractPaidEmployeesDto = new ArrayList<HomePlanContractPaidEmployeesDto>();
		homePlanContractPaidEmployeesDto = sessionTemplate.selectList("gtnCalculationSqlMap.getHomePlanContractPaidEmployeesByInvoiceGroupId", invoiceGroupIds);
		return homePlanContractPaidEmployeesDto;
	}

	@Override
	public boolean isCustomException(Long invoiceGroupId) throws Exception{
		logger.info("GtnCalculationDaoImpl -> isCustomException"+ invoiceGroupId);
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		int count = sessionTemplate.selectOne("gtnCalculationSqlMap.isCustomException", params);
		if(count > 0) {
			return true;
		}else {
			return false;
		}
	}

	@Override
	public List<GtnFcrBCRData> getBillingFcrBCRList(Long invoiceGroupId, String payDate) {
		logger.info("GtnCalculationDaoImpl -> getBillingFcrBCRList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("payDate", payDate);
		return sessionTemplate.selectList("gtnCalculationSqlMap.getBillingFcrBCRList", params);
	}

	@Override
	public BigDecimal getTotalGross(Long timecardHeaderId) {
		BigDecimal totalGross= BigDecimal.ZERO;
		totalGross = sessionTemplate.selectOne("gtnCalculationSqlMap.fetchTotalGross",timecardHeaderId);
		return totalGross;
	}

	@Override
	public void saveTimeCardGross(TimecardHeader tch){
		entityManager.merge(tch);
	}

    @Override
    public List<GtnNonSymmetryTaxWageDetailsDto> getNonSymmetryRemainingWageDetails (Integer eorEmployeeId) {
        List<GtnNonSymmetryTaxWageDetailsDto> getRemainingWageDetails = sessionTemplate.selectList("gtnCalculationSqlMap.getNonSymmetryRemainingWageDetails", eorEmployeeId);
        return getRemainingWageDetails;
    }
}