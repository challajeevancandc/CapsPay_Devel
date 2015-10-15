package com.capspay.service.reports;

import java.util.List;

import com.capspay.dto.combo.ReportGroupComboDto;
import com.capspay.dto.reports.ReportGroupDto;

public interface ReportGroupService {

	List<ReportGroupDto> getReportGroupList() throws Exception;

	ReportGroupDto saveOrUpdateReportGroup(ReportGroupDto reportGroupDto) throws Exception;
	
	List<ReportGroupComboDto> getReportGroupComboWithDetailList() throws Exception;
}
