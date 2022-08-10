package com.capspay.service.timecard;

import java.util.Map;

import com.capspay.dto.timecard.AutomationInput;
import com.capspay.dto.timecard.BatchFileUploadDto;

public interface AutomationTimecardService {

	public Long saveAutomationPayload(AutomationInput input, Integer isErrored) throws Exception;
	
	public void createDefaultBatch(AutomationInput input, Long payrollInputId) throws Exception;
	
	public void sendToQueue(AutomationInput input, String id);
	
	public void saveProjectEmployee(Long payrollInputId, Integer UserId) throws Exception;

	public void uploadBatchFilesToStudioPlus(BatchFileUploadDto batchFileUploadDto) throws Exception;
	
	public Map<String, Map<Integer, String>>  getEnumMap();
	
	public Long updateReviewedPayload(AutomationInput input) throws Exception;
}

