package com.capspay.dao.timecard;

import java.util.List;

import com.capspay.dto.timecard.EmployeeTotalsForPeriodDto;
import com.capspay.dto.timecard.HtgCurrentPeriodDeductionDto;
import com.capspay.dto.timecard.HtgDeductionDto;
import com.capspay.model.batch.TimecardDeduction;

public interface HtgDeductionDao {

	public Integer deleteOneTimeDeductions(Long batchId, Long timecardHeaderId, Integer updateUser);
	
	public List<HtgDeductionDto> getAllDedcutionsByBatch(Long batchId, Long timecardHeaderId, String payDate, int isPensionAdjustment);
	
	// Calculate Deduction
	
	public HtgCurrentPeriodDeductionDto getTotalDeductionLimitOfCurrentWorkPeriod(Integer eorEmployeeDeductionId, Integer contractUnionDeductionId, Integer batchDeductionId, Integer eorEmployeeId, Integer workPeriod);
	
	public HtgCurrentPeriodDeductionDto getTotalDeductionMTDLimit(Integer eorEmployeeDeductionId, Integer contractUnionDeductionId, Integer batchDeductionId, Integer eorEmployeeId, String payDate);
	
	public HtgCurrentPeriodDeductionDto getTotalDeductionYTDLimit(Integer eorEmployeeDeductionId, Integer contractUnionDeductionId, Integer batchDeductionId, Integer eorEmployeeId, String payDate);
	
	public HtgCurrentPeriodDeductionDto getTotalDeductionLTDLimit(Integer eorEmployeeDeductionId, Integer contractUnionDeductionId, Integer batchDeductionId, Integer eorEmployeeId);
	
	public TimecardDeduction saveOrUpdateTimecardDeduction(TimecardDeduction timecardDeduction);
	
	public List<EmployeeTotalsForPeriodDto> getEmployeeTotalsForPeriod(Long batchId, Long timecardHeaderId, Integer eorEmployeeId, Integer contractUnionId, Integer employeeTypeId, Integer unionLocalId, Integer workPeriod, String effectiveDate, Integer contractUnionDeductionId);
	
}
