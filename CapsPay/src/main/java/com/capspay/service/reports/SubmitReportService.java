package com.capspay.service.reports;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import com.capspay.dto.combo.ReportComboDto;
import com.capspay.dto.reports.ParamsComboDto;
import com.capspay.dto.reports.ReportParamsDto;

public interface SubmitReportService {

	List<ReportComboDto> getSubmitReportComboList() throws Exception;
	
	List<ReportParamsDto> getSubmitReportParams(String reportCode) throws Exception;
	
	public List<ParamsComboDto> populateReportParamCombo(String sourceTable, String sourceDisplayValue, String sourceReportValue, String sourceSql, String filter, String searchValue) throws Exception;
	
	Map<String,String> buildReport(LinkedHashMap<String, String> params);
}
