package com.capspay.dao.gtn;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

import com.capspay.dto.eor.EorEmployeePermanentAddressDto;
import com.capspay.dto.gtn.AdjustmentDto;
import com.capspay.dto.gtn.CompableGrossDto;
import com.capspay.dto.gtn.GtnAddressDto;
import com.capspay.dto.gtn.GtnBatchInfoDto;
import com.capspay.dto.gtn.GtnEmployeePaymentDto;
import com.capspay.dto.gtn.GtnFcrData;
import com.capspay.dto.gtn.GtnFederalWhCertificateDto;
import com.capspay.dto.gtn.GtnFlatTaxDto;
import com.capspay.dto.gtn.GtnGarnishmentCreditDto;
import com.capspay.dto.gtn.GtnGarnishmentDto;
import com.capspay.dto.gtn.GtnGarnishmentRecoupDto;
import com.capspay.dto.gtn.GtnGarnishmentWorkPeriod;
import com.capspay.dto.gtn.GtnNonSymmetryTaxDataDto;
import com.capspay.dto.gtn.GtnOhioJeddDto;
import com.capspay.dto.gtn.GtnPaymentDto;
import com.capspay.dto.gtn.GtnPaymentTaxDto;
import com.capspay.dto.gtn.GtnPsDeductionDto;
import com.capspay.dto.gtn.GtnPsPaymentDto;
import com.capspay.dto.gtn.GtnReissuePaymentDto;
import com.capspay.dto.gtn.GtnStateW4Dto;
import com.capspay.dto.gtn.GtnSutaRateDto;
import com.capspay.dto.gtn.GtnTaxTypeDto;
import com.capspay.dto.gtn.GtnYtdTaxGrossDto;
import com.capspay.dto.gtn.MtdLocalTaxLimitData;
import com.capspay.dto.gtn.TaxOverrideAmountDto;
import com.capspay.dto.gtn.TaxableGrossDto;
import com.capspay.dto.projects.ReportGroupAutomationDetailDto;
import com.capspay.dto.timecard.DeductionDto;
import com.capspay.model.eor.BillingTax;
import com.capspay.model.eor.EorTax;
import com.capspay.model.gtn.GarnishmentCredit;
import com.capspay.model.gtn.GtnInvoiceLog;
import com.capspay.model.gtn.Payment;
import com.capspay.model.gtn.PsDeduction;
import com.capspay.model.reports.ReportAudit;
import com.capspay.model.reports.SubmitReportAudit;

public interface GtnCalculationDao {

	GtnBatchInfoDto getBatchInfo(Long batchId);

	List<TaxableGrossDto> getTaxableGrossList(Long invoiceGroupId, String type);

	List<GtnAddressDto> getEmployeeAddress(Integer eorEmployeeId, String effectiveDate);

	List<GtnYtdTaxGrossDto> getEorEmployeeMtdList(Integer eorId, Long invoiceGroupId, Integer eorEmployeeId, String payDate);

	List<GtnYtdTaxGrossDto> getEorEmployeeYtdList(Integer eorId, Long invoiceGroupId, Integer eorEmployeeId, String payDate);

	List<GtnYtdTaxGrossDto> getEorEmployeeQtdList(Integer eorId, Long invoiceGroupId, Integer eorEmployeeId, String payDate);
	
	List<GtnFcrData> getEorFcrList(String payDate);
	
	String getOriginalPayDate(Long invoiceGroupId);

	List<GtnYtdTaxGrossDto> getEorEmployeeCurrentPeriodList(Integer eorId, Long invoiceGroupId, Integer eorEmployeeId, String payDate, String payFrequency, Integer payPeriod);

	List<GtnStateW4Dto> getStateW4Info(Long invoiceGropId, String stateCode, String payDate);
	
	void updateEorEmployeePermanentAddress(EorEmployeePermanentAddressDto employeePermanentAddressDto);
	
	void saveOrUpdateEorTaxes(EorTax eorTax);
	
	List<GtnFederalWhCertificateDto> getFedW4Info(Long invoiceGrpId, String effectiveDate, String effectiveAddressDate);
	
	Integer getInvoicesInInvoiceGroup(Long invoiceGroupId);
	
	List<GtnYtdTaxGrossDto> getEorEmployeeBillingYtdList(Integer eorId, Long invoiceGroupId, Integer eorEmployeeId, String payDate);
	
	List<GtnYtdTaxGrossDto> getEorEmployeeBillingQtdList(Integer eorId, Long invoiceGroupId, Integer eorEmployeeId, String payDate);
	
	List<GtnYtdTaxGrossDto> getEorEmployeeBillingMtdList(Integer eorId, Long invoiceGroupId, Integer eorEmployeeId, String payDate);
	
	List<GtnYtdTaxGrossDto> getBillingEmployeeCurrentPeriodList(Integer eorId, Long invoiceGroupId, Integer eorEmployeeId, String payDate, String payFrequency, Integer payPeriod);
	
	List<GtnSutaRateDto> getBillingStateUnemploymentList(Integer eorId, Integer clientId, Long invoiceGroupId, String effectiveDate);
	
	List<GtnSutaRateDto> getEorStateUnemploymentList(Integer eorId, Long invoiceGroupId, String effectiveDate);
	
	void saveOrUpdateBillingTaxes(BillingTax billingTax);

	List<GtnFcrData> getBillingFcrList(Long invoiceGroupId, String payDate);
	
	List<GtnOhioJeddDto> getJeddInfo();

	List<GtnTaxTypeDto> getBillingTaxList();

	List<GtnTaxTypeDto> getEorTaxList();

	List<GtnNonSymmetryTaxDataDto> getEorNonSymmetryTaxList(Long invoiceGroupId, String payDate);

	List<GtnNonSymmetryTaxDataDto> getBillingNonSymmetryTaxList(Long invoiceGroupId, String payDate);

	List<CompableGrossDto> getCompableGrossList(Long invoiceGroupId);

	List<GtnEmployeePaymentDto> getEorEmployeePaymentList(Long invoiceGroupId, Integer eorEmployeeId);

	List<GtnPaymentDto> getPaymentList(Long invoiceGroupId);

	void savePayment(Payment payment);

	void updatePaySheet(Long paySheetId, BigDecimal netAmount, int updateUser);
	
	void deleteEmployeeCheckPayments(Long invoiceGroupId);
	
	void saveOrUpdateMinorTrustFunds(Long invoiceGroupId, String payDate, Integer updateUser);

	List<ReportGroupAutomationDetailDto> getReportGroupAutomationDetailList(Integer projectId, Integer reportGroupId);

	List<String> fetchCpjnRowsForInvoiceGroup(Long invoiceGroupId);

	ReportGroupAutomationDetailDto getAutomatedReportByName(String automatedReportName);

	ReportAudit insertReportAuditRow(ReportAudit auditRow);

	Integer getAuditRowIdByName(String fileName, String fileExt);

	void updateInvoiceGroupStatus(Long invoiceGroupId, String status);

	String reIssueChecks(Long invoiceGroupId, String payDate, Integer updateUser);

	List<MtdLocalTaxLimitData> getMtdLocalTaxLimitList();

	String createNegativesForAdjustments(Long invoiceGroupId, Integer updateUser);
	
	void createPositivesForCustomCreditDebitAdjustments(Long invoiceGroupId, Integer updateUser);

	List<AdjustmentDto> getAdjustmentList(Long invoiceGroupId);

	List<GtnYtdTaxGrossDto> getEorEmployeeYtdForAdjustmentList(int eorId, Long invoiceGroupId, Integer eorEmployeeId, String payDate);

	List<GtnYtdTaxGrossDto> getEorEmployeeBillingYtdForAdjustmentList(int eorId, Long invoiceGroupId, Integer eorEmployeeId, String payDate);

	void updateAdjustedEorTaxes(List<AdjustmentDto> adjustmentTaxes);

	void updateAdjustedBillingTaxes(List<AdjustmentDto> adjustmentTaxes);

	String getAdjustmentType(Long invoiceGroupId);

	void updatePaySheetZeroNetDeduction(Long paySheetId, BigDecimal amount);

	void updatePsEorTaxes(List<GtnPaymentTaxDto> psEorTaxes);

	List<GtnGarnishmentDto> getGarnishmentList(Long invoiceGroupId, String payDate);

	List<GtnPsPaymentDto> getGtnPaymentList(Long paySheetId);

	void savePsDeduction(PsDeduction psDeduction);

	void updatePsPaySheetForGarnishment(List<GtnPsDeductionDto> employeeGarnishments);

	void updatePsPaymentForGarnishment(List<GtnPsPaymentDto> savedPsPayments);

	SubmitReportAudit saveSubmitReportAuditRow(SubmitReportAudit auditRow);

	List<GtnGarnishmentWorkPeriod> getGarnishmentWorkPeriodList(Long invoiceGroupId, Integer eorEmployeeId, Integer eorEmployeeGarnishmentId);

	void processVoidAdjustments(Long invoiceGroupId, Integer updateUser, String voidType, int isNetReturned);

	void saveGarnishmentCredit(GarnishmentCredit garnishmentCredit);

	void updatePsPaySheetForGarnishmentCredits(List<GtnGarnishmentCreditDto> employeeGarnishments);

	List<DeductionDto> getOffsettingDeductionsByPaySheetId(Long paySheetId);

	void saveInvoiceLog(GtnInvoiceLog invoiceLog);

	int updateInvoiceGroupPayDate(Long invoiceGroupId, String payDate, Integer updateUser);

	int setChecksPrinted(Long invoiceGroupId);

	List<GtnGarnishmentRecoupDto> getGarnishmentPeriodRecoupAndNetAmountByPaySheetId(Long paySheetId,
			Integer workPeriod);

	void updateOffsettingDeductions(List<GtnGarnishmentRecoupDto> deductions);

	GtnBatchInfoDto getBatchInfoByBatchIds(List<Long> batchIds);

	List<GtnReissuePaymentDto> getReissueEmployeeDetails(Long invoiceGroupId);

	void deletePsPaymentsByPaySheetId(Long paySheetId);
	
	void updateFirstPreInvoicedDateByInvoiceGroupId(Long invoiceGroupId);
	
    BigDecimal validTax(Long invoiceGroupIId,Long timecardHeaderId, Integer eorEmployeeId, Integer taxTypeId);
    
	int isOptOUtTax(Long timecardHeaderId, String taxType);
	
	GtnFlatTaxDto getFlatTaxLimit(Long timecardHeaderId, Integer eorEmployeeId, Integer taxTypeId, String type);
	
	String processPensionAdjustments(Long invoiceGroupId, String payDate, Integer updateUser);

	String getPreviousInvoicePayDate(Long batchId);

	void updatePaySheetForFMS(Long paySheetId, String fileRefId);

	void updatePaySheetForFMSIsOverride(Long paySheetId);

	List<GtnStateW4Dto> getCurrentFedW4Info(Integer eorEmployeeId, String payDate);
	
	int getTotalExemptFromStateW4(Integer eorEmployeeId, String stateCode, String payDate);
	
	void taxReliefInsert(Long invoiceGroupId, Integer updateUser);

	BigDecimal getEorEmployeeCheckAmount(Long invoiceGroupId, Integer eorEmployeeId,Long paySheetId);

	void updateEorEmployeeCheckAmount(Long invoiceGroupId, Integer eorEmployeeId, BigDecimal diffAmount);

	void updateInvoiceProcesStatus(Long invoiceGroupId, int status);

	void updateInvoiceGroupStatus(List<Long> invoiceGroupIds);
	
	int setAutoChecksPrinted(final Long invoiceGroupId);

	int updatetFlagsForSkipAutoChecksPrint(Long invoiceGroupId);
	
	List<Long> getInvoiceGroupIdsByProcessStatus(List<Long> invoiceGroupIds);
	
	void calculateHandlingFeeByTimecard(Long invoiceGroupId);

	void getInvoiceTotalCompare(Long invoiceGroupId,Integer updateUser);
	
	void deleteInvoiceGroupDetails(Long invoiceGroupId, Integer updateUser);
	
	Integer checkFinalizeStatus(Long invoiceGroupId);

	int setIsReadyToPrint(Long invoiceGroupId, Integer bankId);
	
	List<TaxOverrideAmountDto> getTaxOverrideAmountList(Long invoiceGroupId);

    String getCheckPrintedDate(Long paySheetId);

    BigDecimal getInvoiceTotalForNonSymmetry(Long invoiceGroupId);

	Integer updateInvoiceTotalForNonSymmetry(Long invoiceGroupId, Integer updateUser, BigDecimal invoiceTotal);

	int setChecksPrintedDateAndPayDateForPensionOnlyBatch(Long invoiceGroupId);
}
