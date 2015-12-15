package com.capspay.dao.projects;

import java.util.List;

import com.capspay.dto.projects.ProjectContractDto;
import com.capspay.model.projects.ProjectContract;

public interface ProjectContractDao {
	
	public List<ProjectContractDto> getProjectContractList(Integer projectId);
	
	public ProjectContract saveOrUpdateProjectContract(ProjectContract projectContract);

	public Integer checkTargetProjectHasContracts(Integer copyToProjectId);

	public ProjectContractDto deleteTargetContracts(Integer copyToProjectId);

	public void copyContracts(Integer copyToProjectId, Integer updateUser, Integer projectId);
	
	public Integer checkDuplicateProjectContracts(Integer projectId, Integer contractId);

}
