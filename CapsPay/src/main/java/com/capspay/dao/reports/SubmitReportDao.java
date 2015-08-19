package com.capspay.dao.reports;

import java.util.List;

import com.capspay.model.reports.Report;
import com.capspay.model.reports.ReportParam;

public interface SubmitReportDao {
	List<Report> getSubmitReportComboList();
	List<Object[]> getSubmitReportComboList1();
	List<ReportParam> getSubmitReportParams(
			String reportCode) ;
	
	List<Object[]> getSubmitReportParams1(
			String reportCode) ;
}
