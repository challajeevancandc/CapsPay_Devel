package com.capspay.dao.reports;

import java.util.List;

import com.capspay.dto.combo.ReportsComboDto;
import com.capspay.dto.reports.ReportGroupDetailDto;
import com.capspay.model.reports.Report;
import com.capspay.model.reports.ReportGroupDetail;

public interface ReportGroupDetailDao {

	List<ReportsComboDto> getReportComboList();

	List<ReportGroupDetailDto> getReportGroupDetailList(Integer reportGroupId);
	
	ReportGroupDetail saveOrUpateReportGroupDetail(ReportGroupDetail reportGroupDetail);
	
	Report getReportById(final Integer reportId);

	Integer getReportIdByName(String reportName);

}
