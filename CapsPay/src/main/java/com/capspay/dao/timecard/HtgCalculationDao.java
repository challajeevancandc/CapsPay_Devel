package com.capspay.dao.timecard;

import com.capspay.dto.htg.*;
import com.capspay.dto.rules.OtRuleMultiplierDetailDto;
import com.capspay.dto.timecard.CrewTimeCardHtgDetails;
import com.capspay.dto.timecard.CrewTimecardDayDto;
import com.capspay.dto.timecard.OverlapingDaysDto;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

public interface HtgCalculationDao {
	HtgCdRule getCdRule(Map<String, Object> params);
	
	BigDecimal getPreviousTimecardGross(Map<String, Object> params);
	
	List<HtgPreviousTcDayDetails> getPreviousTimecardDetails(Map<String, Object> params);
	
	CrewTimeCardHtgDetails getBatchInformation(long batchId);

	List<CrewTimeCardHtgDetails> getContractInformation(Map<String, Object> params);
	
	HtgMinCallDto getMinimumCallSetup(Map<String, Object> params);

	HtgMpRule getMpRule(Map<String, Object> params);

	List<HtgMpRuleDetail> getMpRuleDetails(int mpRuleDetailId);
	
	HtgNpRule getNpRule(Map<String, Object> params);
	
	HtgCodRule getCodRule(Map<String, Object> params);

	List<HtgNpRuleDetail> getNpRuleDetails(int nightPremiumId);
	
	Integer verifyProdFee(Map<String, Object> params);
	
	HtgOtRule getOtRule(Map<String, Object> params);
	
	List<OtRuleMultiplierDetailDto> getOtRuleMultiplier(int otRuleDetailId);
	
	List<Integer> getUniqueContractId(Map<String, Object> params);

	List<Integer> getUniqueContractIdByHireLocations(Map<String, Object> params);
	
	Integer getDaysWorkedAfterHNW(Map<String, Object> params);
	
	Integer getDaysWorkedBeforeHNW(Map<String, Object> params);

	HtgDayScheduleRate getScaleRateInformation(Map<String, Object> params);

	HtgRvRule getRvRule(Map<String, Object> params);

	List<OverlapingDaysDto> getOverlappingDays(Long timecardHeaderId, Integer projectEmployeeId, Long timecardHeaderAdjustFromId,
			Long batchId, String startOfWeek, int dayRange, int employeeId);

	HtgSpecialRuleDto getHtgSpecialRules(Long batchId);

	CrewTimeCardHtgDetails getFeatureContractInformation(Map<String, Object> params);
	
	List<HtgOtPremiumMultiplierDto> getOtPremiumMultipliers(Integer clientId, int otPremiumBasedOn);

	//List<OtRuleMultiplierDetailDto> getOtRuleMultiplierForDay1to5(int otRuleHeaderId);

	HtgOtRule getOtRuleByRuleForDay1to5(Integer otRuleHeaderId);

	List<HtgLongDayRule> getLongDayRuleDetails(Integer longDayRuleId, String effectiveDate, String dayOfWeek);
	
	HtgPreviousTcDayDetails getPreviousDayMultiplier(Long timecardDayId);

	List<Integer> getUniqueFeatureContractId(Integer projectEmployeeId);

	List<OtRuleMultiplierDetailDto> getOtRuleMultiplierByDayTypeCode(Integer otRuleHeaderId, String dayTypeCode);
	
	List<HtgStateMinimumWage> getStateMinimumWage(Integer locationId, String effectiveDate, String workState);
	
	HtgPreviousTcDayDetails getPreviousTotalHours(Integer projectEmployeeId, Long timecardHeaderId, int dayNumber,
			String startOfWeek);
	
	HtgSohRule getSohRule(Map<String, Object> params);
	HtgSohRule getSohRuleByContract(Map<String, Object> params);
	HtgSohRule getSohRuleByContractForFED(Map<String, Object> params);
	
	String checkExpensesActiveorNot(Long timecardHeaderId);
	
	String checkExpenseDefinitionActiveorNot(Integer expenseDefinitionId);
	
	Integer getWeeklyMpsforTC(Long timecardHeaderId, Integer projectEmpId);
	
	Integer getConsecutiveDaysCount(Long timecardHeaderId, Integer projectEmpId, Integer limit);
	
	List<CrewTimecardDayDto> getPrevWeekTcDetials(Long timecardHeaderId);
	
	Integer getPrevWeekMaxConsecDay(Long batchId, Integer projEmpId, String startOfWeek);

	BigDecimal getStateminCallhours(Integer unionLocalId, Integer locationId, String workState, String workDate);

	String getHourlyPayRate(Long contractId,Long otRuleId);


}
