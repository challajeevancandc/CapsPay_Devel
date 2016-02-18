package com.capspay.controller.inquiry;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.batch.OccupationcodeComboDto;
import com.capspay.dto.combo.UnionComboDto;
import com.capspay.dto.inquiry.ClientInquiryDto;
import com.capspay.dto.inquiry.EmployeeBatchInquiryDto;
import com.capspay.dto.inquiry.EmployeeInquiryDto;
import com.capspay.dto.inquiry.PayTypeComboDto;
import com.capspay.dto.inquiry.ProjectInquiryDto;
import com.capspay.service.inquiry.EmployeeInquiryService;
import com.capspay.utils.ResponseList;

@RestController
public class EmployeeInquiryController {

	private static final Logger logger = LoggerFactory.getLogger(EmployeeInquiryController.class);
	
	@Autowired
	private EmployeeInquiryService employeeInquiryService;
	
	@RequestMapping(value = "/employeeInquiryController/getEmployeeInquiryList", method = RequestMethod.GET)
	public @ResponseBody
	ResponseList<EmployeeInquiryDto> getEmployeeInquiryList(String ssn,
			Integer clientId, Integer projectId, Integer unionId,
			Integer occupationId, String payType, Long batchId,
			String voucherNumber, String checkNumber, Integer isAllWorkDates,
			String workStartDateFrom, String workStartDateTo,
			Integer isAllCheckDates, String checkDateFrom, String checkDateTo,
			Integer consolidatedBy, Integer paymentStatus, Integer startIndex,
			String sortColumn, String sortOrder, Integer pageSize) throws Exception {
		logger.info("EmployeeInquiryController -> getEmployeeInquiryList");
		EmployeeInquiryDto employeeInquiryDto = new EmployeeInquiryDto();
		Integer totalRecords = 0;
		List<EmployeeInquiryDto> employeeInquirydetailsList = this.employeeInquiryService.getEmployeeInquiryList(ssn, clientId, projectId, unionId,
						occupationId, payType, batchId, voucherNumber,
						checkNumber, isAllWorkDates, workStartDateFrom,
						workStartDateTo, isAllCheckDates, checkDateFrom,
						checkDateTo, consolidatedBy, paymentStatus, startIndex,
						sortColumn, sortOrder, pageSize);
		employeeInquiryDto = employeeInquirydetailsList.get(employeeInquirydetailsList.size() - 1);
		employeeInquirydetailsList.remove(employeeInquirydetailsList.size() - 1);
		totalRecords = employeeInquiryDto.getTotalCount();
		ResponseList<EmployeeInquiryDto> responseDuplicatePaymentList = new ResponseList<EmployeeInquiryDto>(employeeInquirydetailsList, totalRecords, employeeInquiryDto, true);
		return responseDuplicatePaymentList;
	}
	
	@RequestMapping(value = "/employeeInquiryController/getClientListOfEmployee", method = RequestMethod.GET)
	public @ResponseBody List<ClientInquiryDto> getClientListOfEmployee(Integer eorEmployeeId) throws Exception {
		logger.info("EmployeeInquiryController -> getClientListOfEmployee");
		return this.employeeInquiryService.getClientListOfEmployee(eorEmployeeId);
	}
	
	@RequestMapping(value = "/employeeInquiryController/getProjectListOfEmployee", method = RequestMethod.GET)
	public @ResponseBody List<ProjectInquiryDto> getProjectListOfEmployee(Integer eorEmployeeId, Integer clientId) throws Exception {
		logger.info("EmployeeInquiryController -> getProjectListOfEmployee");
		return this.employeeInquiryService.getProjectListOfEmployee(eorEmployeeId, clientId);
	}
	
	@RequestMapping(value = "/employeeInquiryController/getBatchListOfEmployee", method = RequestMethod.GET)
	public @ResponseBody List<EmployeeBatchInquiryDto> getBatchListOfEmployee(Integer eorEmployeeId, Integer clientId, Integer projectId) throws Exception {
		logger.info("EmployeeInquiryController -> getBatchListOfEmployee");
		return this.employeeInquiryService.getBatchListOfEmployee(eorEmployeeId, clientId, projectId);
	}
	
	@RequestMapping(value = "/employeeInquiryController/getUnionComboDetails", method = RequestMethod.GET)
	public @ResponseBody List<UnionComboDto> getUnionComboDetails(String contractType, Integer eorEmployeeId) throws Exception {
		logger.info("EmployeeInquiryController -> getUnionComboDetails");
		return this.employeeInquiryService.getUnionComboDetails(contractType, eorEmployeeId);
	}
	
	@RequestMapping(value = "/employeeInquiryController/getPerformanceTypeComboDetails", method = RequestMethod.GET)
	public @ResponseBody List<OccupationcodeComboDto> getPerformanceTypeComboDetails(Integer projectEmployeeId, Integer contractUnionScheduleOccupationId) throws Exception {
		logger.info("EmployeeInquiryController -> getPerformanceTypeComboDetails");
		return this.employeeInquiryService.getPerformanceTypeComboDetails(projectEmployeeId, contractUnionScheduleOccupationId);
	}
	
	@RequestMapping(value = "/employeeInquiryController/getPayTypeComboDetails", method = RequestMethod.GET)
	public @ResponseBody List<PayTypeComboDto> getPayTypeComboDetails(String description, Integer eorEmployeeId) throws Exception {
		logger.info("EmployeeInquiryController -> getPayTypeComboDetails");
		return this.employeeInquiryService.getPayTypeComboDetails(description, eorEmployeeId);
	}
	
	public void setEmployeeInquiryService(EmployeeInquiryService employeeInquiryService) {
		this.employeeInquiryService = employeeInquiryService;
	}
}
