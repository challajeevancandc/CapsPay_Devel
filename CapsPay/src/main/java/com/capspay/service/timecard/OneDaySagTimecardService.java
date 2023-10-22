package com.capspay.service.timecard;

import java.util.List;
import java.util.Map;

import com.capspay.dto.common.KeyValuePairDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.OneDaySagHeaderDto;
import com.capspay.model.common.TcHtgLog;

public interface OneDaySagTimecardService {
	
	public OneDaySagHeaderDto getTimecardDefaultsSettingBySsn(Integer eorId, Integer clientId, Integer projectId, Long batchId, String ssn, Integer eorEmployeeId, Long timecardHeaderId, String timecardType) throws Exception;
	
	public OneDaySagHeaderDto saveOrUpdateOneDaySagTimecard(OneDaySagHeaderDto oneDaySagHeaderDto,Map<String,TcHtgLog> logs) throws Exception;
	
	public OneDaySagHeaderDto getTimecardHeaderDetail(Long timecardHeaderId, String timecardType) throws Exception;

	public OneDaySagHeaderDto getTimecardDefaultsSettingByBatchId(Long batchId) throws Exception;

	public List<KeyValuePairDto> getPayDetails(Long timecardHeaderId);
	
	public CrewTimecardHeaderDto saveOrUpdateOneDaySagTc(CrewTimecardHeaderDto crewTimecardDto,Map<String,TcHtgLog> logs) throws Exception;

	CrewTimecardHeaderDto coiWarningMessage(CrewTimecardHeaderDto crewTimecardDto) throws Exception;
}
