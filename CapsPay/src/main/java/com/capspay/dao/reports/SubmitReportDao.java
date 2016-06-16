package com.capspay.dao.reports;

import java.util.List;
import java.util.Map;

import com.capspay.dto.combo.ReportComboDto;
import com.capspay.dto.projects.ReportGroupAutomationDetailDto;
import com.capspay.dto.reports.ParamsComboDto;
import com.capspay.dto.reports.PointZeroDto;
import com.capspay.dto.reports.ReportParamsDto;
import com.capspay.model.reports.ReportAudit;
import com.capspay.model.reports.SubmitReportAudit;

public interface SubmitReportDao {
	List<ReportComboDto> getSubmitReportComboList();
	
	List<ReportParamsDto> getSubmitReportParams(String reportCode) ;
	
	List<ParamsComboDto> populateReportParamCombo(String sourceTable, String sourceDisplayValue, String sourceReportValue, String sourceSql, String filter, String searchValue);
	
	//List<Object[]> getSubmitReportParams1(String reportCode) ;
	
	ReportComboDto getReportById(int reportId);
	
	ReportComboDto getChildReportById(int reportId);
	
	ReportComboDto getClientDiskReport(int reportId, String invoiceNumber,String eorId);
	
	ReportAudit insertReportAuditRow(ReportAudit auditRow);
	
	ReportAudit updateReportAuditRow(ReportAudit auditRow);
	
	SubmitReportAudit saveSubmitReportAuditRow(SubmitReportAudit auditRow);

	ReportAudit getAuditRowById(Integer auditReportId);

	void removeAuditRowById(Map<String, String> deleteParams);
	
	Integer getReportAuditIdByFuzzyName(String fuzzyName);
	
	Integer setInvoiceStatus(Long invoiceGroupId, String status);

	ReportGroupAutomationDetailDto getAutomatedReportByName(String automatedReportName);

	Integer getBatchEntryAuditRowByFuzzyName(String fuzzyName);

	List<PointZeroDto> getPointZeroData(int batchId);
	
	Integer getCheckStubReportId (Integer reportCode);
	
	public SubmitReportAudit getAuditRowByIdForSubmitReports(Integer auditReportId);
	
	public SubmitReportAudit insertSubmitReportAuditRow(SubmitReportAudit auditRow);
}
