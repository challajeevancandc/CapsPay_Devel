package com.capspay.dao.inquiry;

import java.util.List;

import com.capspay.dto.inquiry.PayrollHistoryDeductionsDto;
import com.capspay.dto.inquiry.PayrollHistoryEarningsDto;
import com.capspay.dto.inquiry.PayrollHistoryEftInformationDto;
import com.capspay.dto.inquiry.PayrollHistoryEmployerContributionDto;
import com.capspay.dto.inquiry.PayrollHistoryFedaralDto;
import com.capspay.dto.inquiry.PayrollHistoryLocalDto;
import com.capspay.dto.inquiry.PayrollHistoryStateDto;
import com.capspay.dto.inquiry.PayrollHistoryW4InformationDto;

public interface PayrollHistoryDao {

	public List<PayrollHistoryDeductionsDto> getPayrollHistoryDeductionsList(Integer eorEmployeeId, Long paySheetId, Integer checkNumber, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, Integer quarter);
	
	public PayrollHistoryEarningsDto getPayrollHistoryEarningsDetails(Integer eorEmployeeId, Long paySheetId, Integer checkNumber, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, Integer quarter);
	
	public List<PayrollHistoryEftInformationDto> getPayrollHistoryEtfInformationDetails(Integer eorEmployeeId);
	
	public PayrollHistoryFedaralDto getPayrollHistoryFedaralDetails(Integer eorEmployeeId, Long paySheetId, Integer checkNumber, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, Integer quarter);
	
	public List<PayrollHistoryLocalDto> getPayrollHistoryLocalDetailList(Integer eorEmployeeId, Long paySheetId, Integer checkNumber, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, Integer quarter);
	
	public List<PayrollHistoryStateDto> getPayrollHistoryStateDetailList(Integer eorEmployeeId, Long paySheetId, Integer checkNumber, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, Integer quarter);
	
	public List<PayrollHistoryW4InformationDto> getPayrollHistoryW4InformationDetail(Integer eorEmployeeId, Integer checkNumber);
	
	public PayrollHistoryEmployerContributionDto getPayrollHistoryFedaralemployeeContributionDetails(Integer eorEmployeeId, Long paySheetId, Integer checkNumber, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, Integer quarter);
}
