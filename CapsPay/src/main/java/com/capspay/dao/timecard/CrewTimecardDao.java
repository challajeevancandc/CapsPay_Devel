package com.capspay.dao.timecard;

import java.util.List;

import com.capspay.dto.projects.BatchDefaultDto;
import com.capspay.dto.setup.HolidayDateDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.GrossDto;
import com.capspay.dto.timecard.TimecardDayDto;
import com.capspay.dto.timecard.TimecardDetailDto;

public interface CrewTimecardDao {
	
	public List<CrewTimecardHeaderDto> getCrewTimecardDefaultsSettingBySsn(Integer eorId, Integer clientId, Integer projectId, Long batchId, String ssn, Integer eorEmployeeId, Long timecardHeaderId) ;
	
	public CrewTimecardHeaderDto getCrewTimecardFromBatch(Integer batchId, Integer timecardHeaderId, String lastName, String firstName, String ssn, String startOfWeek,String type) ;
	
	public CrewTimecardHeaderDto saveOrUpdateCrewTimecard(CrewTimecardHeaderDto crewTimecardDto);
	
	public CrewTimecardHeaderDto getCrewTimecardHeaderDetail(Long timecardHeaderId);
	
	public List<TimecardDayDto> getCrewTimecardDayList(Long timecardHeaderId);
	
	public CrewTimecardHeaderDto getCrewTimecardDefaultsSettingByBatchId(Long batchId);
	
	public List<HolidayDateDto> getWorkWeeksHolidayListForContractUnion(Integer contractId, String unionId, String startOfWeek, String endOfWeek);
	
	public List<HolidayDateDto> getWorkWeeksHolidayList(Long timecardHeaderId, String startOfWeek, String endOfWeek);
	
	public List<BatchDefaultDto> getBatchDefaultList(Long batchId);
	
	public List<BatchDefaultDto> getBatchDefaultListForVenueClient(Long batchId, Integer occupationId);

	public List<TimecardDetailDto> getTimecardDetails(Long timecardHeaderId, Integer isClientUser);

	public List<GrossDto> getTimecardGrossList(Long timecardHeaderId);
	
}
