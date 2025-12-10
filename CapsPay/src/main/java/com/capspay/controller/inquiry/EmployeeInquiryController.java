package com.capspay.controller.inquiry;

import java.io.File;
import java.util.ArrayList;
import java.util.List;

import javax.servlet.http.HttpServletResponse;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.io.FileSystemResource;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.batch.OccupationcodeComboDto;
import com.capspay.dto.combo.UnionComboDto;
import com.capspay.dto.inquiry.ClientInquiryDto;
import com.capspay.dto.inquiry.EmployeeBatchInquiryDto;
import com.capspay.dto.inquiry.EmployeeInquiryDto;
import com.capspay.dto.inquiry.PayTypeComboDto;
import com.capspay.dto.inquiry.ProjectInquiryDto;
import com.capspay.service.inquiry.EmployeeInquiryService;
import com.capspay.utils.DateUtil;
import com.capspay.utils.ExcelColumnDataTypeEnum;
import com.capspay.utils.ExcelExportService;
import com.capspay.utils.ExcelStyleTypeEnum;
import com.capspay.utils.ResponseList;
import com.capspay.utils.reports.ExcelColumnData;
import com.capspay.utils.reports.ExcelColumnHeader;
import com.capspay.utils.reports.ExcelRowData;

@RestController
public class EmployeeInquiryController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(EmployeeInquiryController.class);
	
	@Autowired
	private EmployeeInquiryService employeeInquiryService;
	
	@Autowired
	ExcelExportService excelExportService;
	
	@RequestMapping(value = "/employeeInquiryController/getEmployeeInquiryList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	ResponseList<EmployeeInquiryDto> getEmployeeInquiryList(Integer eorEmployeeId,
			Integer clientId, Integer projectId, Integer unionLocalId,
			String occupationCode, Integer payType, Long batchId,
			String voucherNumber, String checkNumber, Integer isAllWorkDates,
			String workStartDateFrom, String workStartDateTo,
			Integer isAllCheckDates, String checkDateFrom, String checkDateTo,
			Integer consolidatedBy, Integer paymentStatus, Integer startIndex,
			String sortColumn, String sortOrder, Integer pageSize, String batchType,Integer isTaxable,Integer isWorkedHours) throws Exception {
		logger.info("EmployeeInquiryController -> getEmployeeInquiryList");
		checkNumber = escapeHtml(checkNumber);
		checkDateFrom = escapeHtml(checkDateFrom);
		checkDateTo = escapeHtml(checkDateTo);
		sortColumn = escapeHtml(sortColumn);
		sortOrder = escapeHtml(sortOrder);
		voucherNumber = escapeHtml(voucherNumber);
		workStartDateFrom = escapeHtml(workStartDateFrom);
		workStartDateTo = escapeHtml(workStartDateTo);
		occupationCode = escapeHtml(occupationCode);
		EmployeeInquiryDto employeeInquiryDto = new EmployeeInquiryDto();
		Integer totalRecords = 0;
		List<EmployeeInquiryDto> employeeInquirydetailsList = this.employeeInquiryService.getEmployeeInquiryList(eorEmployeeId, clientId, projectId, unionLocalId,
				occupationCode, payType, batchId, voucherNumber,
						checkNumber, isAllWorkDates, workStartDateFrom,
						workStartDateTo, isAllCheckDates, checkDateFrom,
						checkDateTo, consolidatedBy, paymentStatus, startIndex,
						sortColumn, sortOrder, pageSize, batchType,isTaxable,isWorkedHours);
		employeeInquiryDto = employeeInquirydetailsList.get(employeeInquirydetailsList.size() - 1);
		employeeInquirydetailsList.remove(employeeInquirydetailsList.size() - 1);
		totalRecords = employeeInquiryDto.getOffsetRecordsCount();
		ResponseList<EmployeeInquiryDto> employeeInquiryList = new ResponseList<EmployeeInquiryDto>(employeeInquirydetailsList, totalRecords, employeeInquiryDto, true);
		return employeeInquiryList;
	}
	
	@RequestMapping(value = "/employeeInquiryController/getClientListOfEmployee", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody List<ClientInquiryDto> getClientListOfEmployee(Integer eorEmployeeId) throws Exception {
		logger.info("EmployeeInquiryController -> getClientListOfEmployee");
		return this.employeeInquiryService.getClientListOfEmployee(eorEmployeeId);
	}
	
	@RequestMapping(value = "/employeeInquiryController/getProjectListOfEmployee", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody List<ProjectInquiryDto> getProjectListOfEmployee(Integer eorEmployeeId, Integer clientId) throws Exception {
		logger.info("EmployeeInquiryController -> getProjectListOfEmployee");
		return this.employeeInquiryService.getProjectListOfEmployee(eorEmployeeId, clientId);
	}
	
	@RequestMapping(value = "/employeeInquiryController/getBatchListOfEmployee", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody List<EmployeeBatchInquiryDto> getBatchListOfEmployee(Integer eorEmployeeId, Integer clientId, Integer projectId) throws Exception {
		logger.info("EmployeeInquiryController -> getBatchListOfEmployee");
		return this.employeeInquiryService.getBatchListOfEmployee(eorEmployeeId, clientId, projectId);
	}
	
	@RequestMapping(value = "/employeeInquiryController/getUnionComboDetails", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody List<UnionComboDto> getUnionComboDetails(String contractType, Integer eorEmployeeId) throws Exception {
		logger.info("EmployeeInquiryController -> getUnionComboDetails");
		contractType = escapeHtml(contractType);
		return this.employeeInquiryService.getUnionComboDetails(contractType, eorEmployeeId);
	}
	
	@RequestMapping(value = "/employeeInquiryController/getPerformanceTypeComboDetails", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody List<OccupationcodeComboDto> getPerformanceTypeComboDetails(Integer eorEmployeeId) throws Exception {
		logger.info("EmployeeInquiryController -> getPerformanceTypeComboDetails");
		return this.employeeInquiryService.getPerformanceTypeComboDetails(eorEmployeeId);
	}
	
	@RequestMapping(value = "/employeeInquiryController/getPayTypeComboDetails", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody List<PayTypeComboDto> getPayTypeComboDetails(String description, Integer eorEmployeeId) throws Exception {
		logger.info("EmployeeInquiryController -> getPayTypeComboDetails");
		description = escapeHtml(description);
		return this.employeeInquiryService.getPayTypeComboDetails(description, eorEmployeeId);
	}
	
	@RequestMapping(value = "/employeeInquiryController/getEmployeeInquiryForCsv", method = RequestMethod.GET, headers = "Accept=application/json", produces = "application/xls")
	public @ResponseBody FileSystemResource getEmployeeInquiryForCsv(Integer eorEmployeeId,
			Integer clientId, Integer projectId, Integer unionLocalId,
			String occupationCode, Integer payType, Long batchId,
			String voucherNumber, String checkNumber, Integer isAllWorkDates,
			String workStartDateFrom, String workStartDateTo,
			Integer isAllCheckDates, String checkDateFrom, String checkDateTo,
			Integer consolidatedBy, Integer paymentStatus, Integer startIndex,
			String sortColumn, String sortOrder, Integer pageSize,String batchType,Integer isTaxable,Integer isWorkedHours, HttpServletResponse response) throws Exception {
		logger.info("EmployeeInquiryController -> getEmployeeInquiryList");
		checkNumber = escapeHtml(checkNumber);
		checkDateFrom = escapeHtml(checkDateFrom);
		checkDateTo = escapeHtml(checkDateTo);
		sortColumn = escapeHtml(sortColumn);
		sortOrder = escapeHtml(sortOrder);
		workStartDateFrom = escapeHtml(workStartDateFrom);
		workStartDateTo = escapeHtml(workStartDateTo);
		voucherNumber = escapeHtml(voucherNumber);
		occupationCode = escapeHtml(occupationCode);
		List<EmployeeInquiryDto> employeeInquiryDetailList = new ArrayList<EmployeeInquiryDto>();
		
		employeeInquiryDetailList = employeeInquiryService.getEmployeeInquiryList(eorEmployeeId, clientId, projectId, unionLocalId, occupationCode, payType, batchId, voucherNumber, checkNumber, isAllWorkDates, workStartDateFrom, workStartDateTo, isAllCheckDates, checkDateFrom, checkDateTo, consolidatedBy, paymentStatus, startIndex, sortColumn, sortOrder, pageSize, batchType, isTaxable, isWorkedHours);
		
		if (employeeInquiryDetailList != null && !employeeInquiryDetailList.isEmpty()) {
			
			employeeInquiryDetailList.remove(employeeInquiryDetailList.size() - 1);
			
			// Create column header
			List<ExcelColumnHeader> columnHeaderList = new ArrayList<ExcelColumnHeader>();
			
			ExcelColumnHeader columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Project");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Batch");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("SSN");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Name");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Work Start Date");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Work End Date");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Client Name");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Loc");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Occ Code");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Pay Code");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Pay Units");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Pay Amount");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Hourly Scale Rate");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Pay Rate");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Union");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Contract Type");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Agent");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Invoice Number");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Check Number");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Check Date");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Exp Mask Corp");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Rev Mask");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Job Number");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Customer Number");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);

			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Voucher");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			

			List<ExcelRowData> rowList = new ArrayList<ExcelRowData>();
			// Create respective rows
			for (EmployeeInquiryDto employeeInquiry : employeeInquiryDetailList) {
				ExcelRowData row = new ExcelRowData();
				
				List<ExcelColumnData> columnDataList = new ArrayList<ExcelColumnData>();
				
				ExcelColumnData columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getProjectName());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.LONG);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getBatchId() == null ? null : employeeInquiry.getBatchId().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.LONG);
				columnData.setStyleType(ExcelStyleTypeEnum.NUMBER);
				columnData.setColumnValue(employeeInquiry.getSsn()); //SSN
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getEmployeeName());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getWorkStartDate() == null ? null : DateUtil.getFormatDate(employeeInquiry.getWorkStartDate()).toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getWorkEndDate() == null ? null : DateUtil.getFormatDate(employeeInquiry.getWorkEndDate()).toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getClientName());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getLocationCode());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getOccupationCode());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getPayCode());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getPayUnits() == null ? null : employeeInquiry.getPayUnits().toString());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(employeeInquiry.getPayAmount() == null ? null : employeeInquiry.getPayAmount().toString());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(employeeInquiry.getHourlyScaleRate() == null ? null : employeeInquiry.getHourlyScaleRate().toString());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(employeeInquiry.getPayRate() == null ? null : employeeInquiry.getPayRate().toString());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getUnionId());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getContractType());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getAgentNumber());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.LONG);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getInvoiceNumber() == null ? null : employeeInquiry.getInvoiceNumber().toString());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.LONG);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getCheckNumber() == null ? null : employeeInquiry.getCheckNumber().toString());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DATE);
				columnData.setStyleType(ExcelStyleTypeEnum.DATE);
				columnData.setColumnValue(employeeInquiry.getCheckDate() == null ? null : employeeInquiry.getCheckDate().toString());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getRevMaskCorp());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getProjectName());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getJobNumber());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getCustomerNumber());
				columnDataList.add(columnData);

				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeInquiry.getVoucherNumber());
				columnDataList.add(columnData);
				
				row.setExcelColumnDataList(columnDataList);
				rowList.add(row);
				
			}
			File excelFile = excelExportService.exportToExcel("EmployeeInquiry_", "Employee Inquiry", columnHeaderList, rowList, 0, response);
			return new FileSystemResource(excelFile);
		}
		throw new Exception ("Not able to generate file");
	}
	
	public void setEmployeeInquiryService(EmployeeInquiryService employeeInquiryService) {
		this.employeeInquiryService = employeeInquiryService;
	}
}
