package com.capspay.dao.projects;

import java.util.List;

import com.capspay.dto.projects.ProjectContractDto;
import com.capspay.model.projects.ProjectContract;

public interface ProjectContractDao {
	
	public List<ProjectContractDto> getProjectContractList(Long projectId);
	
	public ProjectContract saveOrUpdateProjectContract(ProjectContract projectContract);

	public Integer checkTargetProjectHasContracts(Long copyToProjectId);

	public ProjectContractDto deleteTargetContracts(Long copyToProjectId);

	public void copyContracts(Long copyToProjectId, Long updateUser, Long projectId);
	
	public Integer checkDuplicateProjectContracts(Long projectId, Long contractId);

}
