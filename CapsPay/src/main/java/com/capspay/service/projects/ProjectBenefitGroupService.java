package com.capspay.service.projects;

import java.util.List;

import com.capspay.dto.combo.XMLContractTypeComboDto;
import com.capspay.dto.projects.ProjectBenefitGroupDto;

public interface ProjectBenefitGroupService {
	
	public List<ProjectBenefitGroupDto> getProjectBenefitGroupList(Integer projectId) throws Exception;
	
	public ProjectBenefitGroupDto saveOrUpdateProjectBenefitGroup(ProjectBenefitGroupDto projectBenefitGroupDto) throws Exception;

	public List<XMLContractTypeComboDto> getXMLContractTypeList(Integer projectId) throws Exception;

	public List<ProjectBenefitGroupDto> getProjectBenefitGroupListOnlySAGAFRA(Integer projectId) throws Exception;

	public List<XMLContractTypeComboDto> getXMLContractTypeListFORSAGAFTRA(Integer projectId) throws Exception;
	
}
