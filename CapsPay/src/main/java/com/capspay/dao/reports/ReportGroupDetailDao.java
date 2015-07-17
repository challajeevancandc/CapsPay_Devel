package com.capspay.dao.reports;

import java.util.List;

import com.capspay.model.reports.Report;
import com.capspay.model.reports.ReportGroupDetail;

public interface ReportGroupDetailDao {
	List<Report> getReportComboList();

	List<ReportGroupDetail> getReportListBasedUponReportGroup(Long reportGroupId);

	List<Object[]> getReportListBasedUponReportGroup1(Long reportGroupId);

	Object[] saveOrUpdateReportInReportGroup(
			ReportGroupDetail reportGroupDetail);
	/*ReportGroupDetail saveOrUpdateReportInReportGroup(
			ReportGroupDetail reportGroupDetail);*/
}
