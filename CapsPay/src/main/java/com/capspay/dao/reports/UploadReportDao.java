package com.capspay.dao.reports;

import java.util.List;

import com.capspay.dto.combo.ReportsComboDto;
import com.capspay.dto.reports.ReportGroupDetailDto;
import com.capspay.dto.reports.UploadReportDto;
import com.capspay.model.reports.UploadReport;

public interface UploadReportDao {
	public UploadReport saveOrUpateUploadReport(UploadReport uploadReport) throws Exception;
	
	public List<UploadReportDto> getUploadReportList() throws Exception;

	List<ReportsComboDto> getReportComboList();
}
