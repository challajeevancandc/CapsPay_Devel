package com.capspay.service.reports;

import java.util.List;

import com.capspay.dto.reports.ReportManagerDto;

public interface ReportManagerService {

	List<ReportManagerDto> getReportManagerList(Integer userId) throws Exception;
	
}
