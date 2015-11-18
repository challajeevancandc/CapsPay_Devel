package com.capspay.service.reports;

import java.util.List;

import com.capspay.dto.combo.ReportComboDto;
import com.capspay.dto.reports.ReportParamsDto;

public interface SubmitReportService {

	List<ReportComboDto> getSubmitReportComboList() throws Exception;
	
	List<ReportComboDto> getSubmitReportComboList1() throws Exception;
	
	List<ReportParamsDto> getSubmitReportParams(String reportCode) throws Exception;
	
	List<ReportParamsDto> getSubmitReportParams1(String reportCode) throws Exception;
}
