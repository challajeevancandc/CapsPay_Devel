package com.capspay.dao.projects;

import java.util.List;
import java.util.Map;

import com.capspay.dto.timecard.FileInputDto;
import com.capspay.model.projects.PayrollInput;
import com.fasterxml.jackson.core.JsonProcessingException;

public interface PayrollInputDao {
	
	PayrollInput saveOrUpdatePayrollInput(PayrollInput payrollInput, Integer userId);
	
	PayrollInput getDetailsByTrackingId(String packageTrackingId);
	
	String getJsonforBatchTimecarsds(Long batchId);
	
	List<Integer> getFileInputIdsForBatch(Long batchId);
	
	List<FileInputDto> getFileInputIdsForRefIds(List<String> fileIds);
	
	Integer processReviewTimecards(Long payrollInputId, Integer userId, String comments);
	
	void updateIsEmptyInput(Long batchId, String fileRefId, Integer isEmpty);
	
	Integer getReviewLogIdForFile(Long batchId, String fileName);
	
	Integer updateStatusForFile(Integer fileInputId, Integer updateUser);

	Integer getIngestedTimecardCountByBatchId(Long batchId);

	Integer getDistinctIngestedTimecardCountByBatchId(Long batchId);
}

