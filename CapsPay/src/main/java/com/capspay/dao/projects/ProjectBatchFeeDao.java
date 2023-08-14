package com.capspay.dao.projects;

import java.util.Date;
import java.util.List;

import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.dto.projects.ProjectBatchFeeDto;
import com.capspay.model.projects.ProjectBatchFee;

public interface ProjectBatchFeeDao {
	
	public List<ProjectBatchFeeDto> getProjectBatchFeeList(Integer projectId) throws Exception;
	
	public ProjectBatchFee saveOrUpdateProjectBatchFee(ProjectBatchFee projectBatchFee) throws Exception;

	public List<RulesEffectiveDateComboDto> getProjBatchEffectiveDateList(Integer feeTypeId)throws Exception;

	ProjectBatchFeeDto getProjBatchDetails(Integer feeTypeId, Date effectiveDate)throws Exception;

	ProjectBatchFeeDto getProjBatchExistingEffectiveDate(Integer feeTypeId, String effectiveDate);

	void updateExistingExpDate(Integer feeTypeId, String effectiveDate, String expiryDate);

}
