package com.capspay.service.eor;

import java.util.List;

import com.capspay.dto.combo.ProjectHeaderComboDto;
import com.capspay.dto.eor.BatchCoverSheetDto;
import com.capspay.dto.eor.WorkListDto;

public interface WorkListService {

	public List<WorkListDto> getWorkListDetails(Integer eorId, Integer clientId, Integer projectId, Long batchId, Integer clientTypeId,
			Integer projectTypeId, Integer officeId, Integer coordinatorUserId, String batchStatus, String fromDueDate, String toDueDate, Integer updatedBy, Integer clientParentId, String checkPrintDate,Integer isToIncludeAdditional) throws Exception;
	
	public List<WorkListDto> updateWorkListDetailsInBatch(List<WorkListDto> workListDto) throws Exception;
	
	public List<ProjectHeaderComboDto> getProjectComboListByClientId(final Integer clientId) throws Exception;

	public List<BatchCoverSheetDto> getBatchCoverSheetDataByBatchId(Integer batchId, Integer updatedBy) throws Exception;
	
	public BatchCoverSheetDto updateBatchCoverSheet(BatchCoverSheetDto coverSheetDto) throws Exception;

	String isPayrollCoordinator(Integer securityUserId);
}