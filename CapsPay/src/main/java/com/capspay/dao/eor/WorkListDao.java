package com.capspay.dao.eor;

import java.util.List;

import com.capspay.dto.combo.ProjectHeaderComboDto;
import com.capspay.dto.eor.BatchCoverSheetDto;
import com.capspay.dto.eor.WorkListDto;

public interface WorkListDao {

    public List<WorkListDto> getWorkListDetails(Integer eorId, Integer clientId, Integer projectId, Long batchId, Integer clientTypeId, Integer projectTypeId, Integer officeId, Integer coordinatorUserId, String batchStatus, String fromDueDate, String toDueDate, Integer updatedBy, Integer clientParentId, String checkPrintDate,Integer isToIncludeAdditional);

    public void updateWorkListDetailsInBatch(WorkListDto workListDto);
    
    public List<ProjectHeaderComboDto> getProjectComboListByClientId(final Integer clientId);
    
    public List<BatchCoverSheetDto> getBatchCoverSheetDataByBatchId(Integer batchId, Integer updatedBy) throws Exception;
    
    public void updateBatchCoverSheet(BatchCoverSheetDto coverSheetDto);

    String isPayrollCoordinator(Integer securityUserId);
}