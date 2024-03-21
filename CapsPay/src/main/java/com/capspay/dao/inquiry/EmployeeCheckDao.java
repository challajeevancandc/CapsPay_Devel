package com.capspay.dao.inquiry;

import java.util.List;

import com.capspay.dto.inquiry.EmployeeCheckDto;
import com.capspay.model.eor.EmployeeCheck;

public interface EmployeeCheckDao {
	public List<EmployeeCheckDto> getEmployeeCheckList(Integer eorId, Integer eorEmployeeId, String checkNumber, Integer allCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, String quarter, String checks, String sortColumn, String sortOrder, Integer pageOffset, Integer pageLimit);
	
	public void stopPaymentRequest(String checkNumber, String stopPaymentActionType, Integer userId);

	public EmployeeCheck isStopPayment(String chekcNumber)throws Exception;
}
