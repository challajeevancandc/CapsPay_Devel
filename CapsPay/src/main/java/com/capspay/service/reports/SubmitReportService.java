package com.capspay.service.reports;

import java.util.List;

import com.capspay.dto.combo.ReportComboDto;
import com.capspay.dto.reports.ReportParamsDto;

public interface SubmitReportService {

	List<ReportComboDto> getSubmitReportComboList();
	List<ReportComboDto> getSubmitReportComboList1();
	List<ReportParamsDto> getSubmitReportParams(String reportCode);
	List<ReportParamsDto> getSubmitReportParams1(String reportCode);
}
