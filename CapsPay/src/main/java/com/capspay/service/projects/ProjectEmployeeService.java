package com.capspay.service.projects;

import java.util.List;

import com.capspay.dto.projects.ProjectEmployeeDto;

public interface ProjectEmployeeService {
	
	List<ProjectEmployeeDto> getProjectEmployeeList(Long projectId,
			Long projectEmployeeId, Integer page, Integer startIndex,
			Integer pageSize, String sortColumn, String sortDirection,
			String filter) throws Exception;

	Long getTotalProjectEmployee(Long projectId) throws Exception;
}
