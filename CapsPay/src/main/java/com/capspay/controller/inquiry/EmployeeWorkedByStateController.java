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
import com.capspay.dto.inquiry.EmployeeWorkedByStateDto;
import com.capspay.service.inquiry.EmployeeWorkedByStateService;
import com.capspay.utils.ExcelColumnDataTypeEnum;
import com.capspay.utils.ExcelExportService;
import com.capspay.utils.ExcelStyleTypeEnum;
import com.capspay.utils.ResponseList;
import com.capspay.utils.reports.ExcelColumnData;
import com.capspay.utils.reports.ExcelColumnHeader;
import com.capspay.utils.reports.ExcelRowData;

@RestController
public class EmployeeWorkedByStateController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(EmployeeWorkedByStateController.class);
	
	@Autowired
	EmployeeWorkedByStateService employeeWorkedByStateService; 
	
	@Autowired
	ExcelExportService excelExportService;
	
	@RequestMapping(value = "/employeeWorkedByStateController/getEmployeeWorkedByStateList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	ResponseList<EmployeeWorkedByStateDto> getEmployeeWorkedByStateList(Integer eorEmployeeId, Integer officeId, String searchState, Integer allCheckDates, String checkDateFrom, String checkDateTo, Integer allWorkDates, String workDateFrom, String workDateTo, String sortColumn, String sortOrder, Integer consolidateBy,
			Integer weekStartDay, Integer startIndex, Integer pageSize) throws Exception {
		logger.info("EmployeeWorkedByStateController -> getEmployeeWorkedByStateList");
		searchState = escapeHtml(searchState);
		checkDateFrom = escapeHtml(checkDateFrom);
		checkDateTo = escapeHtml(checkDateTo);
		workDateFrom = escapeHtml(workDateFrom);
		workDateTo = escapeHtml(workDateTo);
		sortColumn = escapeHtml(sortColumn);
		sortOrder = escapeHtml(sortOrder);
		List<EmployeeWorkedByStateDto> employeeWorkedByStateDtoList = employeeWorkedByStateService.getEmployeeWorkedByStateList(eorEmployeeId, officeId, searchState, allCheckDates, checkDateFrom, checkDateTo, allWorkDates, workDateFrom, workDateTo, sortColumn, sortOrder, consolidateBy, weekStartDay, startIndex, pageSize);
		EmployeeWorkedByStateDto employeeWorkedByStateDto = new EmployeeWorkedByStateDto();
		employeeWorkedByStateDto = employeeWorkedByStateDtoList.get(employeeWorkedByStateDtoList.size() - 1);
		employeeWorkedByStateDtoList.remove(employeeWorkedByStateDtoList.size() - 1);
		ResponseList<EmployeeWorkedByStateDto> response = new ResponseList<EmployeeWorkedByStateDto>(employeeWorkedByStateDtoList, employeeWorkedByStateDto.getOffsetRecordsCount(), employeeWorkedByStateDto, true);
		return response;
	}
	
	@RequestMapping(value = "/employeeWorkedByStateController/getEmployeeWorkedByStateListCsv", method = RequestMethod.GET, headers = "Accept=application/json", produces = "application/xls")
	public @ResponseBody
	FileSystemResource getEmployeeWorkedByStateListCsv(Integer eorEmployeeId, Integer officeId, String searchState, Integer allCheckDates, String checkDateFrom, String checkDateTo, Integer allWorkDates, String workDateFrom, String workDateTo, String sortColumn, String sortOrder, Integer consolidateBy, Integer weekStartDay, Integer startIndex, Integer pageSize, HttpServletResponse response) throws Exception {
		logger.info("EmployeeWorkedByStateController -> getEmployeeWorkedByStateList");
		searchState = escapeHtml(searchState);
		checkDateFrom = escapeHtml(checkDateFrom);
		checkDateTo = escapeHtml(checkDateTo);
		workDateFrom = escapeHtml(workDateFrom);
		workDateTo = escapeHtml(workDateTo);
		sortColumn = escapeHtml(sortColumn);
		sortOrder = escapeHtml(sortOrder);
		List<EmployeeWorkedByStateDto> employeeWorkedByStateDtoList = employeeWorkedByStateService.getEmployeeWorkedByStateList(eorEmployeeId, officeId, searchState, allCheckDates, checkDateFrom, checkDateTo, allWorkDates, workDateFrom, workDateTo, sortColumn, sortOrder, consolidateBy, weekStartDay, startIndex, pageSize);
		
		if (employeeWorkedByStateDtoList != null && !employeeWorkedByStateDtoList.isEmpty() && employeeWorkedByStateDtoList.size() > 1) {
			employeeWorkedByStateDtoList.remove(employeeWorkedByStateDtoList.size() - 1);
			
			// Create column header
			List<ExcelColumnHeader> columnHeaderList = new ArrayList<ExcelColumnHeader>();
			
			ExcelColumnHeader columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("SSN");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("WorkStartDate");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("WorkEndDate");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("WorkState");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Units");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("GrossAmount");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("WorkDays");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("TaxableGross");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("NonTaxableGross");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			List<ExcelRowData> rowList = new ArrayList<ExcelRowData>();
			
			for (EmployeeWorkedByStateDto employeeWorkedByState : employeeWorkedByStateDtoList) {
				
				ExcelRowData row = new ExcelRowData();
				
				List<ExcelColumnData> columnDataList = new ArrayList<ExcelColumnData>();
				
				ExcelColumnData columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeWorkedByState.getSsn());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.DATE);
				columnData.setColumnValue(employeeWorkedByState.getWorkStartDate());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.DATE);
				columnData.setColumnValue(employeeWorkedByState.getWorkEndDate());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(employeeWorkedByState.getWorkState());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.NUMBER);
				columnData.setColumnValue(employeeWorkedByState.getPayUnits());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.NUMBER);
				columnData.setColumnValue(employeeWorkedByState.getGrossAmount());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.NUMBER);
				columnData.setColumnValue(employeeWorkedByState.getWorkDays());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.NUMBER);
				columnData.setColumnValue(employeeWorkedByState.getTaxableGross());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.NUMBER);
				columnData.setColumnValue(employeeWorkedByState.getNonTaxableGross());
				columnDataList.add(columnData);

				row.setExcelColumnDataList(columnDataList);
				rowList.add(row);
				
			}
			File excelFile = excelExportService.exportToExcel("EmployeeWorkedByState_", "Employee Worked By State", columnHeaderList, rowList, 0, response);
			return new FileSystemResource(excelFile);
		}
		
		throw new Exception ("Not able to generate file");
	}
}
