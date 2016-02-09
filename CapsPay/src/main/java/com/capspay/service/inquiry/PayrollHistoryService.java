package com.capspay.service.inquiry;

import com.capspay.dto.inquiry.PayrollHistoryDetailDto;


public interface PayrollHistoryService {
	
	
	public PayrollHistoryDetailDto getPayrollHistoryDetails(Integer eorEmployeeId, Long paySheetId, Integer checkNumber, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, Integer quarter) throws Exception;

	/*public PayrollHistoryDeductionsDto getPayrollHistoryDeductionsList(Integer eorEmployeeId, Long paySheetId, Integer checkNumber, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, Integer quarter) throws Exception;
	
	public PayrollHistoryEarningsDto getPayrollHistoryEarningsDetails(Integer eorEmployeeId, Long paySheetId, Integer checkNumber, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, Integer quarter) throws Exception;
	
	public PayrollHistoryEftInformationDto getPayrollHistoryEtfInformationDetails(Integer eorEmployeeId, Long paySheetId, Integer checkNumber, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, Integer quarter) throws Exception;
	
	public PayrollHistoryFedaralDto getPayrollHistoryFedaralDetails(Integer eorEmployeeId, Long paySheetId, Integer checkNumber, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, Integer quarter) throws Exception;
	
	public PayrollHistoryLocalDto getPayrollHistoryLocalDetailList(Integer eorEmployeeId, Long paySheetId, Integer checkNumber, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, Integer quarter) throws Exception;
	
	public PayrollHistoryStateDto getPayrollHistoryStateDetailList(Integer eorEmployeeId, Long paySheetId, Integer checkNumber, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, Integer quarter) throws Exception;
	
	public PayrollHistoryW4InformationDto getPayrollHistoryW4InformationDetail(Integer eorEmployeeId, Long paySheetId, Integer checkNumber, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, Integer quarter) throws Exception;
*/
}
