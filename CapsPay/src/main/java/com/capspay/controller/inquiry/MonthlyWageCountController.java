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
import com.capspay.dto.inquiry.MonthlyWageCountDto;
import com.capspay.service.inquiry.MonthlyWageCountService;
import com.capspay.utils.ExcelColumnDataTypeEnum;
import com.capspay.utils.ExcelExportService;
import com.capspay.utils.ExcelStyleTypeEnum;
import com.capspay.utils.reports.ExcelColumnData;
import com.capspay.utils.reports.ExcelColumnHeader;
import com.capspay.utils.reports.ExcelRowData;

@RestController
public class MonthlyWageCountController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(MonthlyWageCountController.class);
	
	@Autowired
	MonthlyWageCountService monthlyWageCountService;
	
	@Autowired
	ExcelExportService excelExportService;
	
	@RequestMapping(value = "/monthlyWageCountController/getMonthlyWageCountList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody List<MonthlyWageCountDto> getMonthlyWageCountList(Integer eorId, String workStartDate, String workEndDate, Integer isAllWorkDates, String checkDateFrom, String checkDateTo, Integer isAllCheckDates) throws Exception {
		logger.info("MonthlyWageCountController -> getMonthlyWageCountList");
		checkDateTo = escapeHtml(checkDateTo);
		workStartDate = escapeHtml(workStartDate);
		workEndDate = escapeHtml(workEndDate);
		checkDateFrom = escapeHtml(checkDateFrom);
		return this.monthlyWageCountService.getMonthlyWageCountList(eorId, workStartDate, workEndDate, isAllWorkDates, checkDateFrom, checkDateTo, isAllCheckDates);
	}
	
	@RequestMapping(value = "/monthlyWageCountController/getMonthlyWageCountListCsv", method = RequestMethod.GET, headers = "Accept=application/json", produces = "application/xls")
	public @ResponseBody FileSystemResource getMonthlyWageCountListCsv(Integer eorId, String workStartDate, String workEndDate, Integer isAllWorkDates, String checkDateFrom, String checkDateTo, Integer isAllCheckDates, HttpServletResponse response) throws Exception {
		logger.info("MonthlyWageCountController -> getMonthlyWageCountListCsv");
		checkDateFrom = escapeHtml(checkDateFrom);
		checkDateTo = escapeHtml(checkDateTo);
		workEndDate = escapeHtml(workEndDate);
		workStartDate = escapeHtml(workStartDate);
		List<MonthlyWageCountDto> monthlyWageCountList = monthlyWageCountService.getMonthlyWageCountList(eorId, workStartDate, workEndDate, isAllWorkDates, checkDateFrom, checkDateTo, isAllCheckDates);
		
		if (monthlyWageCountList != null && !monthlyWageCountList.isEmpty()) {
			// Create column header
			List<ExcelColumnHeader> columnHeaderList = new ArrayList<ExcelColumnHeader>();
			
			ExcelColumnHeader columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Work State");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Month to Date Gross");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Month to Date Count");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			List<ExcelRowData> rowList = new ArrayList<ExcelRowData>();
			
			// Create respective rows
			for (MonthlyWageCountDto monthlyWageCount : monthlyWageCountList) {
				ExcelRowData row = new ExcelRowData();
				
				List<ExcelColumnData> columnDataList = new ArrayList<ExcelColumnData>();
				
				ExcelColumnData columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(monthlyWageCount.getWorkState());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(monthlyWageCount.getMonthToDateGross() == null ? null : monthlyWageCount.getMonthToDateGross().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.LONG);
				columnData.setStyleType(ExcelStyleTypeEnum.NUMBER);
				columnData.setColumnValue(monthlyWageCount.getMonthToDateCount() == null ? null : monthlyWageCount.getMonthToDateCount().toString());
				columnDataList.add(columnData);
				
				row.setExcelColumnDataList(columnDataList);
				rowList.add(row);
			}
			
			File excelFile = excelExportService.exportToExcel("MonthlyWageCount_", "Monthly Wage Count", columnHeaderList, rowList, 0, response);
			return new FileSystemResource(excelFile);
		}
		throw new Exception ("Not able to generate file");
	}

	public void setMonthlyWageCountService(MonthlyWageCountService monthlyWageCountService) {
		this.monthlyWageCountService = monthlyWageCountService;
	}
}
