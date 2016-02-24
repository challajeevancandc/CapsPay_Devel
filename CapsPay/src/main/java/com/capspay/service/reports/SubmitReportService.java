package com.capspay.service.reports;

import java.util.List;

import com.capspay.dto.combo.ReportComboDto;
import com.capspay.dto.reports.ReportParamsDto;

public interface SubmitReportService {

	List<ReportComboDto> getSubmitReportComboList() throws Exception;
	
	List<ReportParamsDto> getSubmitReportParams(String reportCode) throws Exception;
	
}
