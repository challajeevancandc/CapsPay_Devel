package com.capspay.dao.gtn;

import java.util.List;

import com.capspay.dto.setup.ContractUnionScheduleOccupationDto;
import com.capspay.dto.timecard.EmployeeTotalsForPeriodDto;
import com.capspay.dto.timecard.HtgCurrentPeriodDeductionDto;
import com.capspay.dto.timecard.HtgDeductionDto;
import com.capspay.dto.timecard.TimecardGrossDto;
import com.capspay.dto.timecard.VacationHolidayGross;

public interface GtnDeductionDao {
	
	public Integer deleteBillingFeesForBillableDeduction(Long invoiceGroupId);
	
	public List<HtgDeductionDto> getGtnDeductionList(Long invoiceGroupId, String payDate);

	public List<EmployeeTotalsForPeriodDto> getEmployeeTotalsForPeriod(Long invoiceGroupId, Long timecardHeaderId, Integer eorEmployeeId, Integer contractUnionId, Integer employeeTypeId, Integer unionLocalId, Integer workPeriod, String effectiveDate, Integer contractUnionDeductionId);
	
	public HtgCurrentPeriodDeductionDto getSumOfDeductionForCurrentPeriod(Long invoiceGroupId, Integer eorEmployeeId, 
			Integer eorEmployeeDeductionId, Integer contractUnionDeductionId, Integer workPeriod, String payDate);
	
	public HtgCurrentPeriodDeductionDto getSumOfDeductionMtd(Long invoiceGroupId, Integer eorEmployeeId, Integer eorEmployeeDeductionId, Integer contractUnionDeductionId, String payDate); 
	
	public HtgCurrentPeriodDeductionDto getSumOf401KDeductionYtd(Long invoiceGroupId, Integer eorEmployeeId, Integer symmetryTaxId, String payDate, Integer deductionTypeId); 
	
	public HtgCurrentPeriodDeductionDto getSumOfDeductionYtd(Long invoiceGroupId, Integer eorEmployeeId, Integer eorEmployeeDeductionId,  String payDate, Integer deductionTypeId, Integer contractUnionDeductionId);
	
	public HtgCurrentPeriodDeductionDto getSumOfDeductionLtd(Integer eorEmployeeId, Integer eorEmployeeDeductionId, Integer contractUnionDeductionId, String payDate);

	void deleteTimecardDeductionsByInvoiceGroup(Long invoiceGroupId, Integer updateUser);
	
	VacationHolidayGross getVacationHolidayGross(Long timecardHeaderId);

	List<ContractUnionScheduleOccupationDto> getPresumedSalary(Long timecardHeaderId);
}
