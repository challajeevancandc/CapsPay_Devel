package com.capspay.service.timecard;

import java.util.List;

import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.GrossDto;
import com.capspay.dto.timecard.TimecardDayDto;
import com.capspay.dto.timecard.TimecardDetailDto;

public interface CrewTimecardService {

	public CrewTimecardHeaderDto getCrewTimecardDefaultsSettingBySsn(Integer eorId, Integer clientId, Integer projectId, Long batchId, String ssn, Integer eorEmployeeId, Long timecardHeaderId) throws Exception;
	
	public CrewTimecardHeaderDto getCrewTimecardFromBatch(Integer batchId, Integer timecardHeaderId, String lastName, String firstName, String ssn, String startOfWeek,String type) throws Exception;
	
	public CrewTimecardHeaderDto saveOrUpdateCrewTimecard(CrewTimecardHeaderDto crewTimecardDto) throws Exception;
	
	public CrewTimecardHeaderDto getCrewTimecardHeaderDetail(Long timecardHeaderId, String timecardType) throws Exception;
	
	public List<TimecardDayDto> getCrewTimecardDayList(Long timecardHeaderId) throws Exception;

	public CrewTimecardHeaderDto getCrewTimecardDefaultsSettingByBatchId(Long batchId) throws Exception;

	public List<TimecardDetailDto> getTimecardDetails(Long timecardHeaderId, Integer isClientUser) throws Exception;

	public List<GrossDto> getTimecardGrossList(Long timecardHeaderId) throws Exception;
}
