package com.capspay.dao.inquiry;

import java.util.List;

import com.capspay.dto.inquiry.*;

public interface PayrollHistoryDao {

	public List<PayrollHistoryDeductionsDto> getPayrollHistoryDeductionsList(Integer eorEmployeeId, Long paySheetId, Integer checkNumber, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, Integer quarter);
	
	public PayrollHistoryEarningsDto getPayrollHistoryEarningsDetails(Integer eorEmployeeId, Long paySheetId, Integer checkNumber, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, Integer quarter);
	
	public List<PayrollHistoryEftInformationDto> getPayrollHistoryEtfInformationDetails(Integer eorEmployeeId);
	
	public PayrollHistoryFedaralDto getPayrollHistoryFedaralDetails(Integer eorEmployeeId, Long paySheetId, Integer checkNumber, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, Integer quarter);
	
	public List<PayrollHistoryLocalDto> getPayrollHistoryLocalDetailList(Integer eorEmployeeId, Long paySheetId, Integer checkNumber, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, Integer quarter);
	
	public List<PayrollHistoryStateDto> getPayrollHistoryStateDetailList(Integer eorEmployeeId, Long paySheetId, Integer checkNumber, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, Integer quarter);
	
	public List<PayrollHistoryW4InformationDto> getPayrollHistoryW4InformationDetail(Integer eorEmployeeId, Integer checkNumber);
	
	public PayrollHistoryEmployerContributionDto getPayrollHistoryFedaralemployeeContributionDetails(Integer eorEmployeeId, Long paySheetId, Integer checkNumber, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, Integer quarter);

    public PayrollHistoryCanadaFederalDto getPayrollHistoryCanadaFederalDetails(Integer eorEmployeeId, Long paySheetId, Integer checkNumber, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, Integer quarter);

    public List<PayrollHistoryCanadaProvinceDto> getPayrollHistoryCanadaProvinceDetailList(Integer eorEmployeeId, Long paySheetId, Integer checkNumber, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, Integer quarter);
}
