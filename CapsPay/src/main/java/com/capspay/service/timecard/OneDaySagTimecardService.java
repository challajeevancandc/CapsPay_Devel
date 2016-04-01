package com.capspay.service.timecard;

import com.capspay.dto.timecard.OneDaySagHeaderDto;

public interface OneDaySagTimecardService {
	
	public OneDaySagHeaderDto getTimecardDefaultsSettingBySsn(Integer eorId, Integer clientId, Integer projectId, Long batchId, String ssn, Integer eorEmployeeId, Long timecardHeaderId, String timecardType) throws Exception;
	
	public OneDaySagHeaderDto saveOrUpdateOneDaySagTimecard(OneDaySagHeaderDto oneDaySagHeaderDto) throws Exception;
	
	public OneDaySagHeaderDto getTimecardHeaderDetail(Long timecardHeaderId, String timecardType) throws Exception;

	public OneDaySagHeaderDto getTimecardDefaultsSettingByBatchId(Long batchId) throws Exception;
}
