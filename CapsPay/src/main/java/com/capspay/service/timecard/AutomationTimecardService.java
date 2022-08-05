package com.capspay.service.timecard;

import java.util.Map;

import com.capspay.dto.timecard.AutomationInput;
import com.capspay.dto.timecard.BatchFileUploadDto;

public interface AutomationTimecardService {

	public Long saveAutomationPayload(AutomationInput input, Integer isErrored, Map<Integer, String> inputTypeMap, Map<Integer, String> sourceMap) throws Exception;
	
	public void createDefaultBatch(AutomationInput input, Long payrollInputId) throws Exception;
	
	public void sendToQueue(AutomationInput input, String id);
	
	public void saveProjectEmployee(Long payrollInputId, Integer UserId) throws Exception;

	public void uploadBatchFilesToStudioPlus(BatchFileUploadDto batchFileUploadDto) throws Exception;
}

