package com.capspay.dao.reports;

import java.util.List;

import com.capspay.model.reports.Report;
import com.capspay.model.reports.ReportGroupDetail;

public interface ReportGroupDetailDao {

	List<Object[]> getReportComboList();

	List<ReportGroupDetail> getReportGroupDetailList(Integer reportGroupId);
	
	ReportGroupDetail saveOrUpateReportGroupDetail(ReportGroupDetail reportGroupDetail);
	
	Report getReportById(final Integer reportId);

}
