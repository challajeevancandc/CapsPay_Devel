package com.capspay.service.timecard;

import com.capspay.dto.timecard.AutomationInput;

public interface AutomationTimecardService {

	public Long saveAutomationPayload(AutomationInput input, Integer isErrored) throws Exception;
	
	public void createDefaultBatch(AutomationInput input, Long payrollInputId) throws Exception;
	
	public void sendToQueue(AutomationInput input, String id);
	
	public void saveProjectEmployee(Long payrollInputId, Integer UserId) throws Exception;
}
