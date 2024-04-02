package com.capspay.service.timecard;

import java.util.Map;

import com.capspay.dto.timecard.AutomationInput;
import com.capspay.dto.timecard.AutomationPayrollInputDto;
import com.capspay.dto.timecard.BatchFileUploadDto;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.upload.ipcp.vo.SendTcDetailsResponse;

public interface AutomationTimecardService {

	public Long saveAutomationPayload(AutomationInput input, Integer isErrored, Long payrollInputId) throws Exception;
	
	public void createDefaultBatch(AutomationInput input, Long payrollInputId) throws Exception;
	
	public void sendToQueue(AutomationInput input, String id);
	
	public void saveProjectEmployee(Long payrollInputId, Integer UserId) throws Exception;

	public void uploadBatchFilesToStudioPlus(BatchFileUploadDto batchFileUploadDto) throws Exception;
	
	public Map<String, Map<Integer, String>>  getEnumMap();
	
	public Long updateReviewedPayload(AutomationInput input) throws Exception;
	
	public SendTcDetailsResponse sendBatchTimecardsToIpcp(AuthResponse auth, String jsonStr, int retryCount, long batchId, int updateUser, Long payrollInputId) throws Exception; 
	
	public void updatedReviewLogForBatchFiles(Long batchId, String status, Integer userId);
	
	public void updatedReviewLogByFileName(String fineName, String status,  Long batchId, Integer updatedBy);
	
	public void sendEmail(String toEmail, String subject, String message);
	
}

