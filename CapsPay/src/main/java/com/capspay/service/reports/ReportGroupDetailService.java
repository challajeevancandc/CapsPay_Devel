package com.capspay.service.reports;

import java.util.List;

import com.capspay.dto.combo.ReportsComboDto;
import com.capspay.dto.reports.ReportGroupDetailDto;

public interface ReportGroupDetailService {
	
	List<ReportsComboDto> getReportComboList() throws Exception;

	List<ReportGroupDetailDto> getReportGroupDetailList(Integer reportGroupId) throws Exception;

	ReportGroupDetailDto saveOrUpateReportGroupDetail(ReportGroupDetailDto reportGroupDetailDto) throws Exception;

}
