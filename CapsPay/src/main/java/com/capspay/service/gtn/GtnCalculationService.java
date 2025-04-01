package com.capspay.service.gtn;

import java.lang.reflect.InvocationTargetException;
import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

import com.capspay.dto.eor.InvoiceGroupDto;
import com.capspay.dto.gtn.*;
import com.capspay.dto.projects.ReportGroupAutomationDetailDto;
import com.capspay.dto.reports.ReportAuditDto;
import com.capspay.dto.reports.SubmitReportAuditDto;
import com.capspay.dto.setup.InvoiceDataVO;
import com.capspay.dto.timecard.DeductionDto;
import com.capspay.model.gtn.HomePlanContractPaidEmployees;

public interface GtnCalculationService {

	GtnBatchInfoDto getBatchInfo(Long batchId);

	void loadEmployeeAddress(GtnGrossData gtnData, Integer eorEmployeeId, String effectiveDate) throws Exception;

	List<TaxableGrossDto> getTaxableGrossList(Long invoiceGroupId, String type);

	void loadEorEmployeeYtdGross(GtnGrossData gtnData, List<GtnYtdTaxGrossDto> ytdGrossList);
	
	List<GtnYtdTaxGrossDto> loadEmployeesYtdGross(GtnGrossData gtnData, boolean isAdjustment);

	List<GtnYtdTaxGrossDto> loadEmployeesQtdGross(GtnGrossData gtnData); 
	
	void loadEorEmployeeQtdGross(GtnGrossData gtnData, List<GtnYtdTaxGrossDto> qtdGrossList);

	List<GtnYtdTaxGrossDto> loadEmployeesMtdGross(GtnGrossData gtnData);
	
	void loadEorEmployeeMtdGross(GtnGrossData gtnData, List<GtnYtdTaxGrossDto> ytdGrossList);

	void loadEorEmployeeCurrentPeriodList(GtnGrossData gtnData);

	boolean loadEmployeeInfo(GtnGrossData gtnData,List<GtnFederalWhCertificateDto> empcertificateList, boolean isBilling, List<GtnStateW4Dto> empStateW4List) throws Exception;

	void loadStateW4Info(GtnGrossData gtnData, String stateCode, String state, List<GtnStateW4Dto> empStateW4List) throws Exception;
	
	void loadEorEmployeeBillingYtdGross(GtnGrossData gtnData, List<GtnYtdTaxGrossDto> billingYtdGrossList);

	void loadEorEmployeeBillingQtdGross(GtnGrossData gtnData, List<GtnYtdTaxGrossDto> billingQtdGrossList);

	void loadEorEmployeeBillingMtdGross(GtnGrossData gtnData, List<GtnYtdTaxGrossDto> billingMtdGrossList);

	void loadBillingEmployeeCurrentPeriodList(GtnGrossData gtnData);
	
	Map<String, BigDecimal> getEorStateUnemploymentRates(Integer eorId, Long invoiceGroupId, String effectiveDate);
	
	Map<String, BigDecimal> getBillingStateUnemploymentRates(Integer eorId,Integer clientId, Long invoiceGroupId, String effectiveDate);

	Map<String, String> getBillingTaxes();

	Map<String, String> getEorTaxes();

	List<GtnNonSymmetryTaxDataDto> getNonSymmetryTaxList(Long invoiceGroupId, String payDate, String type);

	List<CompableGrossDto> getCompableGrossList(Long invoiceGroupId);

	void saveInvoiceMessage(Long invoiceGroupId, String messageType, String severity, Integer updateUser, String message);

	List<GtnFcrData> getEorFcrList(String payDate);

	List<GtnOhioJeddDto> getJeddInfo();

	List<GtnFcrData> getBillingFcrList(Long invoiceGroupId, String payDate);

	List<GtnEmployeePaymentDto> getEorEmployeePaymentList(Long invoiceGroupId, Integer eorEmployeeId);

	List<GtnPaymentDto> getPaymentList(Long invoiceGroupId);

	void saveEorTax(GtnGrossData gtnData);

	void saveBillingTax(GtnGrossData gtnData);

	InvoiceGroupDto getInvoiceGroupById(Long invoiceGroupId);

	List<Integer> getReportGroupByInvoiceGroupId(Long invoiceGroupId);

	List<ReportGroupAutomationDetailDto> getReportGroupAutomationDetailList(Integer projectId, Integer reportGroupId);

	List<String> fetchCpjnRowsForInvoiceGroup(Long invoiceGroupId);

	ReportGroupAutomationDetailDto getAutomatedReportByName(String automatedReportName);

	ReportAuditDto saveReportAuditRow(ReportAuditDto auditRowDto) throws IllegalAccessException, InvocationTargetException, Exception;

	void updateInvoiceGroupStatus(Long invoiceGroupId, String status) throws Exception;

	void updateAdjustedErTaxes(List<AdjustmentDto> erTaxes);

	void updateAdjustedBillingTaxes(List<AdjustmentDto> billingTaxes);

	List<GtnGarnishmentDto> getGarnishmentList(Long invoiceGroupId, String payDate) throws Exception;

	SubmitReportAuditDto saveSubmitReportAuditRow(SubmitReportAuditDto auditRowDto) throws Exception;

	void removeAuditRowById(Map<String, String> deleteParams) throws Exception;

	List<GtnGarnishmentWorkPeriod> getGarnishmentWorkPeriodList(Long invoiceGroupId, Integer eorEmployeeId, Integer eorEmployeeGarnishmentId);

	List<DeductionDto> getOffsettingDeductionsByPaySheetId(Long paySheetId);

	void updateInvoiceGroupStatuses(List<GtnCheckPrintingDto> invoiceGroups) throws Exception;

	int updateInvoiceGroupPayDate(Long invoiceGroupId, String payDate, Integer updateUser) throws Exception;

	void updateInvoiceGroupsForCheck(List<GtnCheckPrintingDto> checkPrintingDtos) throws Exception;

	int setChecksPrinted(Long invoiceGroupId);

	GtnCheckPrintingDto getInvoiceGroupDetailsById(Long invoiceGroupId);

	List<GtnGarnishmentRecoupDto> getGarnishmentPeriodRecoupAndNetAmountByPaySheetId(Long paySheetId,
			Integer workPeriod);

	GtnBatchInfoDto getBatchInfoByBatchIds(List<Long> batchIds);

	List<GtnReissuePaymentDto> getReissueEmployeeDetails(Long invoiceGroupId);

	String getConsolidatedInvoiceNumber(Integer eorId);

	void saveInvoiceLog(Long invoiceGroupId, Integer updateUser, String processType);
	
	void updatePayDateInPaySheet(List<GtnCheckPrintingDto> checkPrintingDtos) throws Exception;

	BigDecimal getEorEmployeeCheckAmount(Long invoiceGroupId, Integer eorEmployeeId,Long paySheetId);

	void updateEorEmployeeCheckAmount(Long invoiceGroupId, Integer eorEmployeeId, BigDecimal diffAmount);

	boolean getBatchLiveChecksOnlyStatus(Long invoiceGroupId) throws Exception;

	List<InvoiceDataVO> getInvoiceDataByInvoiceNumber(String invoiceIds) throws Exception;


	void updateInvoiceProcesStatus(Long invoiceGroupId, int status);

	public List<GtnYtdTaxGrossDto> loadEmployeesBillingYtdGross(GtnGrossData gtnData, boolean isAdjustment);

	public List<GtnYtdTaxGrossDto> loadEmployeesBillingQtdGross(GtnGrossData gtnData);

	public List<GtnYtdTaxGrossDto> loadEmployeesBillingMtdGross(GtnGrossData gtnData);

	void updateInvoiceGroupsForCheckAndPayDateInPaysheet(List<GtnCheckPrintingDto> checkPrintingDtos)throws Exception;

	List<ReportGroupAutomationDetailDto> getReportGroupDetailsByInvGrp(long invoiceGroupId) throws Exception;

	List<String> getInvoiceGroupsStatus(String invoiceGroupIds) throws Exception;

	void updateInvoiceGroupsStatus(List<Long> invoiceGroupIds) throws Exception;

	int setAutoChecksPrinted(Long invoiceGroupId);

	int updatetFlagsForSkipAutoChecksPrint(Long invoiceGroupId);

	List<Long> getInvoiceGroupIdsByProcessStatus(List<Long> invoiceGroupIds) throws Exception;

	int setIsReadyToPrint(Long invoiceGroupId, Integer bankId);
	
	List<TaxOverrideAmountDto> getTaxOverrideAmountList(Long invoiceGroupId);
	
	List<GtnCalculatedTaxData> taxOverrideChanges (GtnGrossData gtnData, Long invoiceGroupId);

	void saveHomePlanContractPaidEmployees(HomePlanContractPaidEmployees homePlanContractPaidEmployees) throws Exception;

	List<HomePlanContractPaidEmployeesDto> getHomePlanContractPaidEmployeesByInvoiceGroupId(String invoiceGroupIds) throws Exception;

	List<GtnFcrBCRData> getBillingFcrBCRList(Long invoiceGroupId, String payDate);
	boolean isCustomException(Long invoiceGroupId) throws Exception;
}
