package com.capspay.dao.reports;

import java.util.List;

import com.capspay.dto.combo.ReportComboDto;
import com.capspay.model.reports.Report;
import com.capspay.model.reports.ReportAudit;
import com.capspay.model.reports.ReportParam;

public interface SubmitReportDao {
	List<Report> getSubmitReportComboList();
	List<Object[]> getSubmitReportComboList1();
	List<ReportParam> getSubmitReportParams(
			String reportCode) ;
	
	List<Object[]> getSubmitReportParams1(
			String reportCode) ;
	ReportComboDto getReportById(int reportId);
	ReportComboDto getChildReportById(int reportId);
	ReportComboDto getClientDiskReport(int reportId, String invoiceNum,
			String eorId);
	ReportAudit insertReportAuditRow(ReportAudit auditRow);
	ReportAudit updateReportAuditRow(ReportAudit auditRow);
}
