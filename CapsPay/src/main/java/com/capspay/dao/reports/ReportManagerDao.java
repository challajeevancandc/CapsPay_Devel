package com.capspay.dao.reports;

import java.util.List;

import com.capspay.dto.reports.ReportManagerDto;

public interface ReportManagerDao {

	List<ReportManagerDto> getReportManagerList(Integer userId, String reportInterval, String searchOptional, String searchText, String reportType, String programType);
}
