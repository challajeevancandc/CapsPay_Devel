package com.capspay.dao.projects;

import java.util.List;

import com.capspay.dto.combo.XMLContractTypeComboDto;
import com.capspay.dto.projects.ProjectBenefitGroupDto;
import com.capspay.model.projects.ProjectBenefitGroup;

public interface ProjectBenefitGroupDao {
	
	public List<ProjectBenefitGroupDto> getProjectBenefitGroupList(Integer projectId);
	
	public ProjectBenefitGroup saveOrUpdateProjectBenefitGroup(ProjectBenefitGroup projectBenefitGroup);
	
	public List<XMLContractTypeComboDto> getXMLContractTypeList();
}
