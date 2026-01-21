package com.capspay.dao.timecard;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

import com.capspay.dto.common.ClientCOIDetailsDto;
import com.capspay.dto.common.KeyValuePairDto;
import com.capspay.dto.common.ProcessTimecardDto;
import com.capspay.dto.eor.EorEmployeeCorporationStateDto;
import com.capspay.dto.projects.BatchDefaultDto;
import com.capspay.dto.setup.HolidayDateDto;
import com.capspay.dto.timecard.AutomateIngestionTimecardDto;
import com.capspay.dto.timecard.CrewTimecardDayDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.GrossDto;
import com.capspay.dto.timecard.ModifiedTimecardTrackingKeysDto;
import com.capspay.dto.timecard.TimecardDayTrackingKeysDto;
import com.capspay.dto.timecard.TimecardDetailDto;
import com.capspay.dto.timecard.TimecardExpenseTrackingKeysDto;
import com.capspay.dto.timecard.TimecardOccupationComboDto;
import com.capspay.dto.timecard.TimecardTrackingKeysDto;

public interface CrewTimecardDao {

	List<CrewTimecardHeaderDto> getCrewTimecardDefaultsSettingBySsn(Integer eorId, Integer clientId, Integer projectId, Long batchId, String sscn, Integer eorEmployeeId, Long timecardHeaderId);

	CrewTimecardHeaderDto saveOrUpdateCrewTimecard(CrewTimecardHeaderDto crewTimecardDto);

	CrewTimecardHeaderDto getCrewTimecardHeaderDetail(Long timecardHeaderId);

	List<CrewTimecardDayDto> getCrewTimecardDayList(Long timecardHeaderId);

	CrewTimecardHeaderDto getCrewTimecardDefaultsSettingByBatchId(Long batchId);

	List<HolidayDateDto> getWorkWeeksHolidayListForContractUnion(Integer contractId, String unionId, String startOfWeek, String endOfWeek);

	List<HolidayDateDto> getWorkWeeksHolidayList(Long timecardHeaderId, Integer projectEmployeeId, String startOfWeek, String endOfWeek);

	List<BatchDefaultDto> getBatchDefaultList(Long batchId);

	List<BatchDefaultDto> getBatchDefaultListForVenueClient(Long batchId, Integer occupationId);

	List<TimecardDetailDto> getTimecardDetails(Long timecardHeaderId, Integer isClientUser);

	List<GrossDto> getTimecardGrossList(Long timecardHeaderId);

	List<TimecardOccupationComboDto> getProjectEmployeeOccupationComboListForTimecard( Long projectEmployeeId);

	List<KeyValuePairDto> getTotalWindowData(Long timecardHeaderId);

	List<CrewTimecardHeaderDto> getCrewTimecardHeaderDetailListByBatch(Long batchId);

	void unDeleteTimecards(Integer updateUser, String timecardHeaderId, String hourTimecardHeaderId);

	List<AutomateIngestionTimecardDto> getAutomateTimecards(Long PayrollInputId, Long batchId, Integer userId);

	void updatePayrollInputProcessed(Long payrollInputId, Integer status);

	String getPayrollInput(Long payrollInputId);

	void updatePayrollInputErrored(Long payrollInputId, Integer status);

	void updateEmployeeGrossWithRoundingValue(Long timecardHeaderId);

	List<ModifiedTimecardTrackingKeysDto> getTimecardTrackingKeys (Long timecardHeaderId, String changeType);

	Integer getTimecardModifiedTkId(Long timecardHeaderId, String changeType);

	Integer insertTimecardModifiedTk(Long timecardHeaderId, String currentTkJson,
			String previousTkJson, Integer createdBy, String changeType);

	Integer updateTimecardModifiedTk(Long timecardHeaderId, String currentTkJson,
			String previousTkJson, Integer updatedBy, String changeType);

	Integer updateTrackingKeys(Long timecardHeaderId);

	Map<String, String> getClientCOIErrorMessage(Long timecardHeaderId, Long batchId);

	void updateCOIExpireMailSentOn(Long timecardHeaderId);

	String getMainCoordinator(Long batchId);

	void crewcardCalculationWithPresumedSalary(Long timecardHeaderId);

	
	void deleteTimecardDetails(Long payrollInputId, Long batchId, Integer updateUser) throws Exception;

	List<ProcessTimecardDto> saveOrUpdateCrewTimecardFromPayrollInput(Long payrollInputId, Long batchId, Integer updateUser) throws Exception;

	List<ProcessTimecardDto> validateTimecardDetails(Long payrollInputId, Long batchId, Integer updateUser) throws Exception;

	ClientCOIDetailsDto getDetailsForClientCOIExpired(Long timeCardHeaderId, Long batchId, Integer clientId);

	void calculateNonDiscretionaryGrossMP(Long timecardHeaderId,Integer updatedUser);

	List<Map<String, Object>>  get401KDeductionDetails (Long timecardHeaderId) throws Exception;

	int checkTimecardModified(Long timecardHeaderId, String updateDatetime)throws Exception;

	Map<Object, Object> getIgnorePremiumOt(Long batchId);

	Map<String, Object> getMinCallHours(Integer contractId,Integer unionLocalId,Integer scheduleId,String occCode, String workStartDate) throws Exception;

    void calculateNonDiscretionaryGrossOT(Long timecardHeaderId, Integer updatedUser);

	String getPayFrequencyByTimecardHeaderId(Long batchId,Integer eorEmployeeId,Long timecardHeaderId) throws Exception;

	Integer getIsStandardTimeSelection(Integer clientId, Integer projectId, Long batchId, Long timecardHeaderId);

    Integer isUnionAndMpApproved(Integer unionLocalId);
}
