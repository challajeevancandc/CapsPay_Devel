package com.capspay.dao.reports;

import java.util.List;

import com.capspay.dto.reports.ReportManagerDto;

public interface ReportManagerDao {

	List<ReportManagerDto> getReportManagerList(Integer userId, String reportInterval, String searchOptional, Integer basedOnId, String reportType, Integer programType);
}
