package com.capspay.service.reports;

import java.util.List;

import com.capspay.dto.combo.ReportComboDto;
import com.capspay.dto.reports.ReportGroupDetailDto;

public interface ReportGroupDetailService {
	List<ReportComboDto> getReportComboList();
	List<ReportGroupDetailDto> getReportListBasedUponReportGroup(Long reportGroupId);
}
