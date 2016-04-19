package com.capspay.dao.projects;

import java.util.List;

import com.capspay.dto.projects.ReportGroupAutomationDetailDto;
import com.capspay.dto.projects.ReportGroupDetailProjectDto;
import com.capspay.model.projects.ReportGroupDetailProject;

public interface ReportGroupDetailProjectDao {

	List<ReportGroupDetailProjectDto> getReportGroupDetailList(Integer projectId);
	
	ReportGroupDetailProject saveOrUpateReportGroupDetail(ReportGroupDetailProject reportGroupDetailProject);

	List<ReportGroupAutomationDetailDto> getReportGroupAutomationDetailList(Integer projectId, Long reportGroupId);

	List<String> fetchCPJNRowsForInvoiceGroup(Long invoiceGroupId);
	
}
