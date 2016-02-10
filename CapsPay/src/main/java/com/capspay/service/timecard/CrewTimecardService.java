package com.capspay.service.timecard;

import java.util.List;

import com.capspay.dto.timecard.CrewTimecardDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.TimecardDayDto;

public interface CrewTimecardService {

	public CrewTimecardHeaderDto getCrewTimecardDefaultsSettingBySsn(Integer eorId, Integer clientId, Integer projectId, Long batchId, String ssn, Integer eorEmployeeId, Long timecardHeaderId) throws Exception;
	
	public CrewTimecardDto getCrewTimecardFromBatch(Integer batchId, Integer timecardHeaderId, String lastName, String firstName, String ssn, String startOfWeek,String type) throws Exception;
	
	public CrewTimecardDto saveOrUpdateCrewTimecard(CrewTimecardDto crewTimecardDto) throws Exception;
	
	public CrewTimecardDto getCrewTimecardHeaderDetail(Long timecardHeaderId) throws Exception;
	
	public List<TimecardDayDto> getCrewTimecardDayList(Long timecardHeaderId) throws Exception;

	public CrewTimecardHeaderDto getCrewTimecardDefaultsSettingByBatchId(Long batchId) throws Exception;
}
