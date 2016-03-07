package com.capspay.dao.reports;

import java.util.List;

import com.capspay.dto.combo.ReportGroupComboDto;
import com.capspay.model.reports.ReportGroup;

public interface ReportGroupDao {

	List<ReportGroup> getReportGroupList();

	ReportGroup saveOrUpdateReportGroup(ReportGroup reportGroup);
	
	List<ReportGroupComboDto> getReportGroupComboWithDetailList();
	
	Integer copyReportGroup(Integer oldReportGroupId, Integer newReportGroupId, Integer updateUser);
}
