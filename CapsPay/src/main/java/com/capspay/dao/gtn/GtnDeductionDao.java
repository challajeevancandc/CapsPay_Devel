package com.capspay.dao.gtn;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

import com.capspay.dto.timecard.EmployeeTotalsForPeriodDto;
import com.capspay.dto.timecard.HtgCurrentPeriodDeductionDto;
import com.capspay.dto.timecard.HtgDeductionDto;
import com.capspay.dto.timecard.VacationHolidayGross;

public interface GtnDeductionDao {

    public Integer deleteBillingFeesForBillableDeduction(Long invoiceGroupId);

    public List<HtgDeductionDto> getGtnDeductionList(Long invoiceGroupId, String payDate);

    public List<EmployeeTotalsForPeriodDto> getEmployeeTotalsForPeriod(Long invoiceGroupId, Long timecardHeaderId, Integer eorEmployeeId, Integer contractUnionId, Integer employeeTypeId, Integer unionLocalId, Integer workPeriod, String effectiveDate, Integer contractUnionDeductionId,Integer deductionTypeId);

    public HtgCurrentPeriodDeductionDto getSumOfDeductionForCurrentPeriod(Long invoiceGroupId, Integer eorEmployeeId,
                                                                          Integer eorEmployeeDeductionId, Integer contractUnionDeductionId, Integer workPeriod, String payDate);

    public HtgCurrentPeriodDeductionDto getSumOfDeductionMtd(Long invoiceGroupId, Integer eorEmployeeId, Integer eorEmployeeDeductionId, Integer contractUnionDeductionId, String payDate);

    public HtgCurrentPeriodDeductionDto getSumOf401KDeductionYtd(Long invoiceGroupId, Integer eorEmployeeId, Integer symmetryTaxId, String payDate, Integer deductionTypeId);

    public HtgCurrentPeriodDeductionDto getSumOfDeductionYtd(Long invoiceGroupId, Integer eorEmployeeId, Integer eorEmployeeDeductionId,  String payDate, Integer deductionTypeId, Integer contractUnionDeductionId);

    public HtgCurrentPeriodDeductionDto getSumOfDeductionLtd(Integer eorEmployeeId, Integer eorEmployeeDeductionId, Integer contractUnionDeductionId, String payDate);

    void deleteTimecardDeductionsByInvoiceGroup(Long invoiceGroupId, Integer updateUser);

    VacationHolidayGross getVacationHolidayGross(Long timecardHeaderId);

    Map<String, Object> getPayPeriodAndPayPeriodDate(Integer eorEmployeeDeductionId, Integer eorEmployeeId, Integer clientId);

    BigDecimal getEmployeeFlatDeductedAmount(Long invoiceGroupId, Integer eorEmployeeId, Integer eorEmployeeDeductionId, String startPayPeriodDate, String endPayPeriodDate, Integer clientId, Integer isRestrictToClientParent);

    List<String> getPayDatesForTimecardHeader(Long timecardHeaderId);
}