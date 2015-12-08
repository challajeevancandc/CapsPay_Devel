package com.capspay.dao.projects;

import java.util.List;

import com.capspay.dto.projects.ProjectEmployeeDto;

public interface ProjectEmployeeDao {

	List<ProjectEmployeeDto> getProjectEmployeeList(Long projectId,
			Long projectEmployeeId, Integer page, Integer startIndex,
			Integer pageSize, String sortColumn, String sortDirection,
			String filter);

	Long getTotalProjectEmployee(Long projectId);
}
