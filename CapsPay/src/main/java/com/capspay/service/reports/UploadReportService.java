package com.capspay.service.reports;

import java.util.List;

import org.springframework.web.bind.annotation.ResponseBody;

import com.capspay.dto.combo.ReportsComboDto;
import com.capspay.dto.reports.UploadReportDto;

public interface UploadReportService {
	
	public UploadReportDto saveOrUpateUploadReport(UploadReportDto uploadReportDto) throws Exception;
	
	public @ResponseBody List<UploadReportDto> getUploadReportList() throws Exception;

	List<ReportsComboDto> getReportComboList() throws Exception;
}
