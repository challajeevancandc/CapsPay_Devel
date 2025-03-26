package com.capspay.service.timecard;

import java.text.ParseException;
import java.util.List;
import java.util.Map;


import com.capspay.dto.common.KeyValuePairDto;
import com.capspay.dto.common.TimecardCreationDto;
import com.capspay.dto.projects.BatchDefaultDto;
import com.capspay.dto.timecard.CrewTimeCardHtgDetails;
import com.capspay.dto.timecard.CrewTimecardDayDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.GrossDto;
import com.capspay.dto.timecard.TimecardDetailDto;
import com.capspay.dto.timecard.TimecardOccupationComboDto;

public interface CrewTimecardService {

	CrewTimecardHeaderDto getCrewTimecardDefaultsSettingBySsn(Integer eorId, Integer clientId, Integer projectId, Long batchId, String ssn, Integer eorEmployeeId, Long timecardHeaderId, String timecardType) throws Exception;
	
	CrewTimecardHeaderDto saveOrUpdateCrewTimecard(CrewTimecardHeaderDto crewTimecardDto) throws Exception;
	
	CrewTimecardHeaderDto getCrewTimecardHeaderDetail(Long timecardHeaderId, String timecardType, boolean isFirstCompute) throws Exception;
	
	List<CrewTimecardDayDto> getCrewTimecardDayList(Long timecardHeaderId) throws Exception;

	CrewTimecardHeaderDto getCrewTimecardDefaultsSettingByBatchId(Long batchId) throws Exception;

	List<TimecardDetailDto> getTimecardDetails(Long timecardHeaderId, Integer isClientUser) throws Exception;

	List<GrossDto> getTimecardGrossList(Long timecardHeaderId) throws Exception;

	List<TimecardOccupationComboDto> getProjectEmployeeOccupationComboListForTimecard( Long projectEmployeeId) throws Exception;

	CrewTimecardHeaderDto processCrewTimecardHeaderDetail(Long timecardHeaderId, String timecardType, CrewTimecardHeaderDto timecardHeaderDto, boolean isFirstCompute) throws Exception, ParseException;

	List<KeyValuePairDto> getTotalWindowData(Long timecardHeaderId);
	
	CrewTimeCardHtgDetails assignContractAndScheduleInformation(CrewTimeCardHtgDetails crewTimeCardHtgDetails, CrewTimecardHeaderDto tch) throws Exception;
	
	CrewTimeCardHtgDetails computeTimecard(CrewTimecardHeaderDto tch) throws Exception;
	
	List<BatchDefaultDto> getBatchDefaultList(Long batchId, Integer occupationId);
	
	List<com.capspay.dto.setup.HolidayDateDto> getHolidayDateList(String clientType, String timecardType, 
			Integer contractId, String unionId, String startOfWeek, String endOfWeek,
			Long timecardHeaderId, Integer projectEmployeeId);
	
	public void unDeleteTimecards(Integer updateUser, String timecardHeaderId, String hourTimecardHeaderId) throws Exception;
	
	void automateSaveOrUpdateTimecard(Long pyrollInputId, Long batchId, Integer userId) throws Exception;

	String saveModifiedTkValues(String timecardTrackingKeys);

	String sendCOIErrorEmail(Integer clientId, Long batchId,String amCustomerNumber, Long timeCardHeaderId);

	void crewcardCalculationWithPresumedSalary(Long timecardHeaderId);

	List<Map<String, Object>> saveOrUpdateCrewTimecardFromPayrollInput(TimecardCreationDto timecardCreationDto, Integer isUpdateRequest)throws Exception;

	List<Map<String, Object>> timecardValidations(TimecardCreationDto timecardCreationDto, Integer isUpdateRequest)
			throws Exception;

	CrewTimeCardHtgDetails getContractAndScheduleInformation(CrewTimecardHeaderDto tch, Boolean isHireLocationRequest) throws Exception;

	void calculateNonDiscretionaryGrossMP(Long timecardHeaderId,Integer updatedUser);

    void calculateNonDiscretionaryGrossOT(Long timecardHeaderId, Integer updatedUser);

	TimecardCreationDto saveUpdateCrewTimecard(TimecardCreationDto timecardCreationDto)throws Exception;

	List<Map<String, Object>> processSaveOrUpdateCrewTimecard(TimecardCreationDto timecardCreationDto, Integer isUpdateRequest)throws Exception;

	Map<String, Object> getContractScheduleOccupationDetails(Integer unionLocalId, Integer clientId, Integer projectId, Integer locationId, String contractType, Integer scheduleOccupationId, Integer hireLocationId, String occCode) throws Exception;
}
