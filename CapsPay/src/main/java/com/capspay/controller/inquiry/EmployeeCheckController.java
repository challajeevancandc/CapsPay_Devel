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
import com.capspay.dto.inquiry.EmployeeCheckDto;
import com.capspay.service.inquiry.EmployeeCheckService;
import com.capspay.utils.ExcelColumnDataTypeEnum;
import com.capspay.utils.ExcelExportService;
import com.capspay.utils.ExcelStyleTypeEnum;
import com.capspay.utils.ResponseList;
import com.capspay.utils.reports.ExcelColumnData;
import com.capspay.utils.reports.ExcelColumnHeader;
import com.capspay.utils.reports.ExcelRowData;

@RestController
public class EmployeeCheckController extends ErrorHandlingController {
private static final Logger logger = LoggerFactory.getLogger(EmployeeCheckController.class);
	
	@Autowired
	EmployeeCheckService employeeCheckService;
	
	@Autowired
	ExcelExportService excelExportService;
	
	
	@RequestMapping(value = "/employeeCheckController/getEmployeeCheckList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	ResponseList<EmployeeCheckDto> getEmployeeCheckList(Integer eorId, Integer eorEmployeeId, String checkNumber, Integer allCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, String quarter, String checkStatus, String sortColumn, String sortOrder, Integer startIndex, Integer pageSize) throws Exception {
		logger.info("EmployeeCheckController -> getEmployeeCheckList");
		checkNumber = escapeHtml(checkNumber);
		checkDateFrom = escapeHtml(checkDateFrom);
		checkDateTo = escapeHtml(checkDateTo);
		sortColumn = escapeHtml(sortColumn);
		sortOrder = escapeHtml(sortOrder);
		quarter = escapeHtml(quarter);
		checkStatus = escapeHtml(checkStatus);
		List<EmployeeCheckDto> employeeCheckList = employeeCheckService.getEmployeeCheckList(eorId, eorEmployeeId, checkNumber, allCheckDates, checkDateFrom, checkDateTo, taxYear, quarter, checkStatus, sortColumn, sortOrder, startIndex, pageSize);
		EmployeeCheckDto employeeCheckDto = new EmployeeCheckDto();
		employeeCheckDto = employeeCheckList.get(employeeCheckList.size() - 1);
		employeeCheckList.remove(employeeCheckList.size() - 1);
		ResponseList<EmployeeCheckDto> response = new ResponseList<EmployeeCheckDto>(employeeCheckList, employeeCheckDto.getOffsetRecordsCount(), employeeCheckDto, true);
		return response;
	}
	
	@RequestMapping(value = "/employeeCheckController/getEmployeeCheckListCsv", method = RequestMethod.GET, headers = "Accept=application/json", produces = "application/xls")
	public @ResponseBody FileSystemResource getEmployeeCheckListCsv(Integer eorId, Integer eorEmployeeId, String checkNumber, Integer allCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, String quarter, String checkStatus, String sortColumn, String sortOrder, Integer startIndex, Integer pageSize, HttpServletResponse response) throws Exception {
		logger.info("EmployeeCheckController -> getEmployeeCheckListCsv");
		checkNumber = escapeHtml(checkNumber);
		checkDateFrom = escapeHtml(checkDateFrom);
		checkDateTo = escapeHtml(checkDateTo);
		sortColumn = escapeHtml(sortColumn);
		sortOrder = escapeHtml(sortOrder);
		quarter = escapeHtml(quarter);
		checkStatus = escapeHtml(checkStatus);
		List<EmployeeCheckDto> employeeCheckList = employeeCheckService.getEmployeeCheckList(eorId, eorEmployeeId, checkNumber, allCheckDates, checkDateFrom, checkDateTo, taxYear, quarter, checkStatus, sortColumn, sortOrder, startIndex, pageSize);
		
		if (employeeCheckList != null && employeeCheckList.size() > 1) {
			
			employeeCheckList.remove(employeeCheckList.size() - 1);
			
			List<ExcelColumnHeader> columnHeaderList = new ArrayList<ExcelColumnHeader>();
			
			ExcelColumnHeader columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Check #");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Bank #");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Check Date");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Start Date");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("End Date");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Check Amount");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("EFT Amount");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Paid");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Paid Date");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Voided");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Void Date");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Taxable Amount");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Non Tax Amount");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("CheckType");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Batch#");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Invoice#");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			List<ExcelRowData> rowList = new ArrayList<ExcelRowData>();
			// Create respective rows
			for (EmployeeCheckDto employeeCheckDto : employeeCheckList) {
				ExcelRowData row = new ExcelRowData();
				
				List<ExcelColumnData> columnDataList = new ArrayList<ExcelColumnData>();
				
				ExcelColumnData columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.LONG);
				columnData.setStyleType(ExcelStyleTypeEnum.NUMBER);
				columnData.setColumnValue(employeeCheckDto.getCheckNumber());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeCheckDto.getBankNumber());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeCheckDto.getCheckDate());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeCheckDto.getStartDate());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeCheckDto.getEndDate());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(employeeCheckDto.getCheckAmount());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(employeeCheckDto.getEftAmount());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(employeeCheckDto.getPaid());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeCheckDto.getPaidDate());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeCheckDto.getVoided());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeCheckDto.getVoidDate());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(employeeCheckDto.getTaxAmount());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(employeeCheckDto.getNontaxAmount());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeCheckDto.getCheckType());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.LONG);
				columnData.setStyleType(ExcelStyleTypeEnum.NUMBER);
				columnData.setColumnValue(employeeCheckDto.getBatchId());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.LONG);
				columnData.setStyleType(ExcelStyleTypeEnum.NUMBER);
				columnData.setColumnValue(employeeCheckDto.getInvoiceNumber());
				columnDataList.add(columnData);
				row.setExcelColumnDataList(columnDataList);
				rowList.add(row);
			}
			
			File excelFile = excelExportService.exportToExcel("EmployeeCheck_", "Employee Check", columnHeaderList, rowList, 0, response);
			return new FileSystemResource(excelFile);
		}
		throw new Exception ("Not able to generate file");
	}

	@RequestMapping(value = "/employeeCheckController/stopPaymentRequest", method = RequestMethod.POST,headers = "Accept=application/json")
	public @ResponseBody
	void stopPaymentRequest(String checkNumber, String stopPaymentActionType, Integer userId) throws Exception {
		logger.info("EmployeeCheckController -> stopPaymentRequest");
		employeeCheckService.stopPaymentRequest(checkNumber, stopPaymentActionType, userId);
	}
}
