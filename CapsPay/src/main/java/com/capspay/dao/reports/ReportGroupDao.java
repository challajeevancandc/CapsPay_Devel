package com.capspay.dao.reports;

import java.util.List;

import com.capspay.model.reports.ReportGroup;

public interface ReportGroupDao {

	List<ReportGroup> getReportGroupList();

	ReportGroup saveOrUpdateReportGroup(ReportGroup reportGroup);
	
	List<Object[]> reportGroupComboWithDetailList();
}
