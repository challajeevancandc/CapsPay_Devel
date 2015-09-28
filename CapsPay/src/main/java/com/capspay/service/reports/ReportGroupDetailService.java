package com.capspay.service.reports;

import java.util.List;

import com.capspay.dto.combo.ReportsComboDto;
import com.capspay.dto.reports.ReportGroupDetailDto;

public interface ReportGroupDetailService {
	
	List<ReportsComboDto> getReportComboList();

	List<ReportGroupDetailDto> getReportGroupDetailList(Long reportGroupId);

	ReportGroupDetailDto saveOrUpateReportGroupDetail(ReportGroupDetailDto reportGroupDetailDto);

}
