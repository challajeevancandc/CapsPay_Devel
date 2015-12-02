package com.capspay.dao.projects;

import java.util.List;

import com.capspay.dto.projects.ProjectBatchFeeDto;
import com.capspay.model.projects.ProjectBatchFee;

public interface ProjectBatchFeeDao {
	
	public List<ProjectBatchFeeDto> getProjectBatchFeeList(Long projectId) throws Exception;
	
	public ProjectBatchFee saveOrUpdateProjectBatchFee(ProjectBatchFee projectBatchFee) throws Exception;

}
