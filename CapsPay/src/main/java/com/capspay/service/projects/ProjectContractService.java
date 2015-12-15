package com.capspay.service.projects;

import java.util.List;

import com.capspay.dto.projects.ProjectContractDto;

public interface ProjectContractService {
	
public List<ProjectContractDto> getProjectContractList(Integer projectId) throws Exception;
	
	public ProjectContractDto saveOrUpdateProjectContract(ProjectContractDto projectContractDto) throws Exception;
	
}
