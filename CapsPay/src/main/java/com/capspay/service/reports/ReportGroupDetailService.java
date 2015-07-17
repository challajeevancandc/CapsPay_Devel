package com.capspay.service.reports;

import java.util.List;

import com.capspay.dto.combo.ReportComboDto;
import com.capspay.dto.reports.ReportGroupDetailDto;

public interface ReportGroupDetailService {
	List<ReportComboDto> getReportComboList();

	List<ReportGroupDetailDto> getReportListBasedUponReportGroup(
			Long reportGroupId);

	List<ReportGroupDetailDto> getReportListBasedUponReportGroup1(
			Long reportGroupId);

	ReportGroupDetailDto saveOrUpdateReportInReportGroup(
			ReportGroupDetailDto reportGroupDetailDto);
}
