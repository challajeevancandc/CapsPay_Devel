package com.capspay.dao.inquiry;

import java.util.List;

import com.capspay.dto.batch.OccupationcodeComboDto;
import com.capspay.dto.combo.UnionComboDto;
import com.capspay.dto.inquiry.ClientInquiryDto;
import com.capspay.dto.inquiry.EmployeeBatchInquiryDto;
import com.capspay.dto.inquiry.EmployeeInquiryDto;
import com.capspay.dto.inquiry.PayTypeComboDto;
import com.capspay.dto.inquiry.ProjectInquiryDto;

public interface EmployeeInquiryDao {

	public List<EmployeeInquiryDto> getEmployeeInquiryList(Integer eorEmployeeId, Integer clientId, Integer projectId, Integer unionLocalId, String occupationCode, Integer payType, Long batchId, String voucherNumber, String checkNumber, Integer isAllWorkDates,
														   String workStartDateFrom, String workStartDateTo, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer consolidatedBy, Integer paymentStatus, Integer startIndex, String sortColumn, String sortOrder, Integer pageSize, String batchType, Integer taxable, Integer workedHours);

	public List<ClientInquiryDto> getClientListOfEmployee(Integer eorEmployeeId);
	
	public List<ProjectInquiryDto> getProjectListOfEmployee(Integer eorEmployeeId, Integer clientId);
	
	public List<EmployeeBatchInquiryDto> getBatchListOfEmployee(Integer eorEmployeeId, Integer clientId, Integer projectId);
	
	public List<UnionComboDto> getUnionComboDetails(String contractType, Integer eorEmployeeId);
	
	public List<OccupationcodeComboDto> getPerformanceTypeComboDetails(Integer eorEmployeeId);
	
	public List<PayTypeComboDto> getPayTypeComboDetails(String description, Integer eorEmployeeId);

}
