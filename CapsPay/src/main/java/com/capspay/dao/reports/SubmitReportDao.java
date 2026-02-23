package com.capspay.dao.reports;

import java.text.ParseException;
import java.util.List;
import java.util.Map;

import com.capspay.dto.combo.ReportComboDto;
import com.capspay.dto.projects.ReportGroupAutomationDetailDto;
import com.capspay.dto.reports.HotBudgetDto;
import com.capspay.dto.reports.ParamsComboDto;
import com.capspay.dto.reports.PointZeroDto;
import com.capspay.dto.reports.ReportAuditDto;
import com.capspay.dto.reports.ReportParamsDto;
import com.capspay.dto.reports.SubmitReportAuditDto;
import com.capspay.model.reports.SubmitReportAudit;

public interface SubmitReportDao {
	List<ReportComboDto> getSubmitReportComboList();
	
	List<ReportParamsDto> getSubmitReportParams(String reportCode) ;
	
	List<ParamsComboDto> populateReportParamCombo(String sourceTable, String sourceDisplayValue, String sourceReportValue, String reportCode, String filter, String searchValue, String parameterId, Integer eorId) throws Exception;
	
	ReportComboDto getReportById(int reportId);
	
	ReportComboDto getChildReportById(int reportId);
	
	ReportComboDto getClientDiskReport(String invoiceNumber,String eorId);
	
	void removeAuditRowById(Map<String, String> deleteParams);
	
	Integer getReportAuditIdByFuzzyName(String fuzzyName);
	
	Integer setInvoiceStatus(Long invoiceGroupId, String status);

	ReportGroupAutomationDetailDto getAutomatedReportByName(String automatedReportName);

	Integer getBatchEntryAuditRowByFuzzyName(String fuzzyName);

	List<PointZeroDto> getPointZeroData(int batchId);
	
	Integer getCheckStubReportId (Long checkNumber);
	
	public SubmitReportAudit getAuditRowByIdForSubmitReports(Integer auditReportId);
	
	SubmitReportAuditDto getSubmitAuditRowById(Integer auditReportId) throws Exception;

	SubmitReportAuditDto getAuditRowById(Integer auditReportId);
	
	String getBatchEntryAuditReportName (Integer projectId);

	ReportComboDto getReportByDiskFormat(String diskFormat);

	List<String> getInvoiceNumberByIg(Long invoiceGroupId);
	
	void updateBatchInvoiceOffice(Long invoiceGroupId);
	
	Integer getReportId (String reportCode);

	public void updateDDEffectiveDate(Long invoiceGroupId) throws ParseException;

	List<Object[]> adjestmentConsolidatedReportInfo(Long invoiceGroupId);

	ReportAuditDto getReportAuditDataByFuzzyName(String fuzzyName);

	String fetchFileReferenceIdByCheckNumber(String checkNumber, Integer eorEmployeeId);

	void updateBatchInvoiceOfficeDDEffectiveDate(List<Long> invoiceGroups);

	Map<String, String> fetchFileReferenceIdByCheckNum(String checkNumber);
	
	List<Map<String, String>> getBatchesForBatchCoverSheetByInvoiceGroupId(Long invoiceGroupId);

	List<ParamsComboDto> populateReportParam(Integer reportId, String searchValue, Integer parameterId, Integer eorId)
			throws Exception;


	List<Map<String, String>> getCheckNumbersBasedOnParams(String sscn, String startDate, String endDate) throws Exception;

	Map<String, Object> isDiskFormatAvailable(final Integer clientId,final Integer projectId) throws Exception;

	List<HotBudgetDto> getHotBudgetData(Long batchId, Long invoiceGroupId);

    String inprogressSubmitReportRequest(Integer securityUserId, Integer reportId, String reportParams);
}
