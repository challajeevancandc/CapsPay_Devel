package com.capspay.service.inquiry;

import java.util.List;

import com.capspay.dto.batch.OccupationcodeComboDto;
import com.capspay.dto.combo.UnionComboDto;
import com.capspay.dto.inquiry.ClientInquiryDto;
import com.capspay.dto.inquiry.EmployeeBatchInquiryDto;
import com.capspay.dto.inquiry.EmployeeInquiryDto;
import com.capspay.dto.inquiry.PayTypeComboDto;
import com.capspay.dto.inquiry.ProjectInquiryDto;

public interface EmployeeInquiryService {

	public List<EmployeeInquiryDto> getEmployeeInquiryList(Integer eorEmployeeId, Integer clientId, Integer projectId, Integer unionLocalId, String occupationCode, Integer payType, Long batchId, String voucherNumber, String checkNumber, Integer isAllWorkDates 
			, String workStartDateFrom, String workStartDateTo, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer consolidatedBy, Integer paymentStatus, Integer startIndex 
			, String sortColumn, String sortOrder, Integer pageSize, String batchType,Integer isTaxable,Integer isWorkedHours) throws Exception;
	
	public List<ClientInquiryDto> getClientListOfEmployee(Integer eorEmployeeId) throws Exception;
	
	public List<ProjectInquiryDto> getProjectListOfEmployee(Integer eorEmployeeId, Integer clientId) throws Exception;
	
	public List<EmployeeBatchInquiryDto> getBatchListOfEmployee(Integer eorEmployeeId, Integer clientId, Integer projectId) throws Exception;
	
	public List<UnionComboDto> getUnionComboDetails(String contractType, Integer eorEmployeeId) throws Exception;
	
	public List<OccupationcodeComboDto> getPerformanceTypeComboDetails(Integer eorEmployeeId) throws Exception;
	
	public List<PayTypeComboDto> getPayTypeComboDetails(String description, Integer eorEmployeeId) throws Exception;
	
}
