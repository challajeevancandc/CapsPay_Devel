package com.capspay.service.timecard;

import java.util.List;

import com.capspay.dto.timecard.CrewTimecardDayDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.GrossDto;
import com.capspay.dto.timecard.TimecardDetailDto;
import com.capspay.dto.timecard.TimecardProjectEmployeeOccupationDto;

public interface CrewTimecardService {

	public CrewTimecardHeaderDto getCrewTimecardDefaultsSettingBySsn(Integer eorId, Integer clientId, Integer projectId, Long batchId, String ssn, Integer eorEmployeeId, Long timecardHeaderId, String timecardType) throws Exception;
	
	public CrewTimecardHeaderDto saveOrUpdateCrewTimecard(CrewTimecardHeaderDto crewTimecardDto) throws Exception;
	
	public CrewTimecardHeaderDto getCrewTimecardHeaderDetail(Long timecardHeaderId, String timecardType) throws Exception;
	
	public List<CrewTimecardDayDto> getCrewTimecardDayList(Long timecardHeaderId) throws Exception;

	public CrewTimecardHeaderDto getCrewTimecardDefaultsSettingByBatchId(Long batchId) throws Exception;

	public List<TimecardDetailDto> getTimecardDetails(Long timecardHeaderId, Integer isClientUser) throws Exception;

	public List<GrossDto> getTimecardGrossList(Long timecardHeaderId) throws Exception;

	public List<TimecardProjectEmployeeOccupationDto> getProjectEmployeeOccupationComboListForTimecard( Long projectEmployeeId) throws Exception;
}
