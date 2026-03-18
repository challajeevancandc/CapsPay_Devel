package com.capspay.dao.timecard;

import java.util.List;
import java.util.Map;

import com.capspay.dto.client.ClientProdJobNumberDto;
import com.capspay.dto.projects.BatchDefaultsDto;
import com.capspay.dto.projects.ProjectEmployeeDto;
import com.capspay.dto.projects.ProjectEmployeeOccupationDto;
import com.capspay.dto.projects.ProjectLocationDto;
import com.capspay.dto.timecard.*;
import com.capspay.dto.system.LocationDto;
import com.capspay.model.batch.TaxOverride;
import com.capspay.model.client.ClientEmployee;
import com.capspay.model.common.Note;
import com.capspay.model.projects.ProjectEmployee;
import com.capspay.model.projects.ProjectEmployeeOccupation;
import com.capspay.model.timecard.TimecardDay;
import com.capspay.model.timecard.TimecardGross;
import com.capspay.model.timecard.TimecardHeader;
import com.capspay.model.timecard.TimecardHeaderTrackingKeys;

public interface HourTimecardDao {
	
	public List<HourTimecardDto> getEmployeeDetailsBySSN(Integer eorId, Integer clientId, Integer projectId, Long batchId, String sscn, Integer eorEmployeeId, Long timecardHeaderId);
	
	public BatchDefaultsDto getBatchDefaultsByBatchId(Long batchId);
	
	public ProjectEmployeeOccupationDto getOccupationDetail(Integer projectEmployeeId, Integer contractUnionScheduleOccupationId);
	
	public ProjectEmployeeOccupationDto createNewOccupation(HourTimecardGrossDto hourTimecardGrossDto, ProjectEmployeeDto projectEmployeeDto);
	
	public ProjectEmployee saveOrUpdateProjectEmployee(ProjectEmployee projectEmployee);
	
	public ProjectEmployeeOccupation saveOrUpdateProjectEmployeeOccupation(ProjectEmployeeOccupation projectEmployeeOccupation);
	
	public TimecardHeader saveOrUpdateTimecardHeader(TimecardHeader timecardHeader);
	
	public TimecardHeaderTrackingKeys saveOrUpdateTimecardHeaderTrackingkeys(TimecardHeaderTrackingKeys timecardHeaderTrackingKeys);
	
	public TimecardHeaderDto getTimecardHeaderDetail(Long timecardHeaderId);
	
	public TimecardDay saveOrUpdateTimecardDay(TimecardDay timecardDay);
	
//	public TimecardDay updateTimecardDayBasedOnWorkStartDate(TimecardDay timecardDay);
	
	public TimecardGross saveOrUpdateTimecardGross(TimecardGross timecardGross);
	
	public List<HourTimecardGrossDto> getHourTimecardHeaderDetail(Long timecardHeaderId);
	
	public List<HourTimecardGrossDto> getHourTimecardHeaderOverrideDetail(Long timecardHeaderId);

	public ClientEmployee saveOrUpdateClientEmployee(ClientEmployee clientEmployee);
	
	public TimecardDayDto getExistingTimecardDetails(Long timecardHeaderId, String workStartDate);

	public ProjectEmployeeDto getProjectEmployeeDetail(Integer projectEmployeeId);
	
	public ProjectEmployeeForTimecardDto getExistingProjectEmployee(Integer clientEmployeeId, Integer contractId, Integer contractUnionId, Integer contractUnionScheduleId, Integer projectId);
	
	public Integer updateTimecardDay(Long timecardHeaderId);
	
	public void deleteTimecardGross(Long timecardHeaderId, Integer userId);
	
	public void updatePayCodes(Long timecardHeaderId, Long batchId);

	public void refreshTimecardHeader(TimecardHeader timecardHeader);

	public void deleteOverridenExpenseOtherPay(Long timecardHeaderId);
	
	void deleteTrackingKeysetValues(Long timecardHeaderId, Integer updateUser);

	void saveOrUpdateTimecardNotes(Note note);

	void updatePayCodesForFringes(Long timecardHeaderId, Long batchId);
	
	public void updateSickTimeHours(Long timecardHeaderId);
	
	public HomeStateDto getHomeStateLocationId(Integer projectId,Integer eorEmployeeId);
	
	public void updateTimecardAdjustment(Long timecardHeaderId, Long timecardHeaderOverridenFromId, Integer updateUser);
	
	public void updateTimecardDayOccupation(Long timecardHeaderId);
	
	public List<TaxOverrideDto> getTaxTypeList(Long timecardHeaderId) throws Exception;
	
	public void saveOrUpdateTaxOverrideAmount(TaxOverride taxOverride ) throws Exception;
    void deleteExistingGrosses(Long timecardHeaderId);


	void deleteExistingTimecardHeader(Long timecardHeaderId);

    List<TimecardHeaderStatusDto> getTimeCardHeaderStatusData(String timecardHeaderId);

    HomeStateForBDDto getHomeStateLocationIdforBD(Integer projectId, Integer eorEmployeeId, String zip, String LocationCode);

	List<Integer> getLocationIdByZipCode (String zipCode);

	List<LocationDto> getLocationDetailsByState (String state);

	List<ProjectLocationDto> getProjectLocationIdByZipCode (Integer projectId, String zip);

	Map<String, Object> isLocationExistsInContractWorkLocation (Integer projectId, Integer contractId, Integer locationId);

	TimecardHeaderDto getTimecardHeaderData(Long timecardHeaderId);

	List<ImportTimecardMessageDto> getHourTimecardIssues (Long timecardHeaderId);

	List<Long> getTimecardHeaderIdList(Long BatchId) throws Exception;

	List<Long> getContractIdList(Long timecardHeaderId);

	String getTaxFrequency(TaxFrequencyHeaderRequest taxFrequencyHeaderRequest);

	ClientProdJobNumberDto getCpjnDetails(Integer clientId, String cpjn);

	 Boolean hasCreatedCountMetEstimatedCount (Long batchId, Integer projectId);

    Integer checkIs111MpFlagForContract(Integer contractId);

	Integer resolveScheduleOccupationId(Long timecardDayId, Integer occupationId);

    Integer getDistinctWarningTimecardCount(Long batchId);
}
 