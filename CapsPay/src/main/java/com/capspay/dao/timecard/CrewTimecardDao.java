package com.capspay.dao.timecard;

import java.util.List;

import com.capspay.dto.timecard.CrewTimecardDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.TimecardDayDto;

public interface CrewTimecardDao {
	
	public List<CrewTimecardHeaderDto> getCrewTimecardDefaultsSettingBySsn(Integer eorId, Integer clientId, Integer projectId, Long batchId, String ssn, Integer eorEmployeeId, Long timecardHeaderId) ;
	
	public CrewTimecardDto getCrewTimecardFromBatch(Integer batchId, Integer timecardHeaderId, String lastName, String firstName, String ssn, String startOfWeek,String type) ;
	
	public CrewTimecardDto saveOrUpdateCrewTimecard(CrewTimecardDto crewTimecardDto);
	
	public CrewTimecardDto getCrewTimecardHeaderDetail(Long timecardHeaderId);
	
	public List<TimecardDayDto> getCrewTimecardDayList(Long timecardHeaderId);
	
	public CrewTimecardHeaderDto getCrewTimecardDefaultsSettingByBatchId(Long batchId);
	
}
