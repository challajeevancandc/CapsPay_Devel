package com.capspay.service.inquiry;

import java.util.List;

import com.capspay.dto.inquiry.EmployeeCheckDto;

public interface EmployeeCheckService {

	public List<EmployeeCheckDto> getEmployeeCheckList(Integer eorId, Integer eorEmployeeId, String checkNumber, Integer allCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, String quarter, String checks, String sortColumn, String sortOrder, Integer pageOffset, Integer pageLimit) throws Exception;
	
	public void stopPaymentRequest(String checkNumber, String stopPaymentActionType, Integer userId) throws Exception;
}
