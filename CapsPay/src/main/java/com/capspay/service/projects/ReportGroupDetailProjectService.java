package com.capspay.service.projects;

import java.util.List;

import com.capspay.dto.projects.ReportGroupDetailProjectDto;

public interface ReportGroupDetailProjectService {
	
	List<ReportGroupDetailProjectDto> getReportGroupDetailList(Integer projectId) throws Exception;
	
	ReportGroupDetailProjectDto saveOrUpateReportGroupDetail(ReportGroupDetailProjectDto reportGroupDetailProjectDto) throws Exception;
}
