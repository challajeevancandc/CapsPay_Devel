package com.capspay.service.reports;

import java.util.List;

import com.capspay.dto.combo.ReportGroupComboDto;
import com.capspay.dto.reports.ReportGroupDto;

public interface ReportGroupService {

	List<ReportGroupDto> getReportGroupList();

	ReportGroupDto saveOrUpdateReportGroup(ReportGroupDto reportGroupDto);
	
	List<ReportGroupComboDto> reportGroupComboWithDetailList();
}
