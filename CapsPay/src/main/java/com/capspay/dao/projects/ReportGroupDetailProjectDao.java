package com.capspay.dao.projects;

import java.util.List;

import com.capspay.dto.projects.ReportGroupDetailProjectDto;
import com.capspay.model.projects.ReportGroupDetailProject;

public interface ReportGroupDetailProjectDao {

	List<ReportGroupDetailProjectDto> getReportGroupDetailList(Integer projectId);
	
	ReportGroupDetailProject saveOrUpateReportGroupDetail(ReportGroupDetailProject reportGroupDetailProject);
	
}
