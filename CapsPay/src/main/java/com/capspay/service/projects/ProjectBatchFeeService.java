package com.capspay.service.projects;

import java.util.List;


import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.projects.ProjectBatchFeeDto;

public interface ProjectBatchFeeService {
	
	public List<ProjectBatchFeeDto> getProjectBatchFeeList(Integer projectId) throws Exception;
	
	public ProjectBatchFeeDto saveOrUpdateProjectBatchFee(ProjectBatchFeeDto projectBatchFeeDto) throws Exception;

	List<RulesEffectiveDateComboDto> getProjectBatchEffectiveDateList(Integer feeTypeId) throws Exception;

	public ProjectBatchFeeDto getProjBatchDetails(Integer feeTypeId, String effectiveDate)throws Exception;;
}
