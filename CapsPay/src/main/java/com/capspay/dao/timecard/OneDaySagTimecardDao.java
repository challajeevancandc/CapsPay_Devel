package com.capspay.dao.timecard;

import java.util.List;

import com.capspay.dto.common.KeyValuePairDto;
import com.capspay.dto.projects.BatchDefaultDto;
import com.capspay.dto.setup.HolidayDateDto;
import com.capspay.dto.timecard.BatchDetailsData;
import com.capspay.dto.timecard.CrewTimecardDayDto;
import com.capspay.dto.timecard.ExpenseScaleRateData;
import com.capspay.dto.timecard.OneDaySagHeaderDto;
import com.capspay.dto.timecard.OtherPayScaleRateData;
import com.capspay.dto.timecard.SagExpenseDataDto;
import com.capspay.model.timecard.TimecardOtherPay;

public interface OneDaySagTimecardDao {
	
	List<OneDaySagHeaderDto> getTimecardDefaultsSettingBySsn(Integer eorId, Integer clientId, Integer projectId, Long batchId, String sscn, Integer eorEmployeeId, Long timecardHeaderId);

	OneDaySagHeaderDto getTimecardHeaderDetail(Long timecardHeaderId);
	
	List<CrewTimecardDayDto> getTimecardDayList(Long timecardHeaderId);

	OneDaySagHeaderDto getTimecardDefaultsSettingByBatchId(Long batchId);

	List<HolidayDateDto> getWorkWeeksHolidayListForContractUnion(Integer contractId, String unionId, String startOfWeek, String endOfWeek);

	List<BatchDefaultDto> getBatchDefaultList(Long batchId);

	OneDaySagHeaderDto saveOrUpdateOneDaySagTimecard(OneDaySagHeaderDto oneDaySagHeaderDto);
	
	BatchDetailsData getBatchStatus(Long batchId);
	
	TimecardOtherPay saveOrUpdateTimecardOtherPay(TimecardOtherPay timecardOtherPay);
	
//	OtherPayScaleRateData getOtherPayScaleRate(Integer otherPayDefinitionId, Integer contractId);
	
	Integer deletePreviousOtherPay(Long timecardHeaderId, Integer updateUser, Long timecardDayId);
	
	OtherPayScaleRateData getBatchOtherPayDefAndAssignment(String otherPayCode, Integer hireLocationId, Integer contractUnionScheduleOccupationId, Integer contractUnionId, Integer clientId, Integer contractId, Integer contractUnionScheduleId, String contractType, Long batchId);
	
	List<KeyValuePairDto> getPayDetails(Long timecardHeaderId);	
	
	List<ExpenseScaleRateData> getClientDefaultExpenseDefinition(Integer clientId, Integer contractId);
	
	ExpenseScaleRateData getExpenseDefAndAssignmentList(Integer clientId, String expenseCode, Integer hireLocationId, Integer contractUnionScheduleOccupationId, Integer contractUnionId, Integer contractId, Long batchId, Integer scheduleId, String contractType);
	
	SagExpenseDataDto getSagExpenseDetails(Long timecardHeaderId);
	
	SagExpenseDataDto getOtherPayDetails(Long timecardHeaderId);
}
