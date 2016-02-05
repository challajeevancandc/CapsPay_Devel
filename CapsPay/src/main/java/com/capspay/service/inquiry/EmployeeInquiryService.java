package com.capspay.service.inquiry;

import java.util.List;

import com.capspay.dto.inquiry.EmployeeInquiryDto;

public interface EmployeeInquiryService {

//	public List<EmployeeInquiryDto> getEmployeeInquiryList(EmployeeInquiryFormDto employeeInquiryFormDto);
	
	public List<EmployeeInquiryDto> getEmployeeInquiryList(String ssn, Integer clientId, Integer projectId, Integer unionId, Integer occupationId, String payType, Long batchId, String voucherNumber, String checkNumber, Integer isAllWorkDates 
			, String workStartDateFrom, String workStartDateTo, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer consolidatedBy, Integer paymentStatus, Integer startIndex 
			, String sortColumn, String sortOrder, Integer pageSize) throws Exception ;
}
