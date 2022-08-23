package com.capspay.controller.eor;

import java.io.File;
import java.util.ArrayList;
import java.util.List;

import javax.servlet.http.HttpServletResponse;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.io.FileSystemResource;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.eor.BillingSuiDto;
import com.capspay.service.eor.BillingSuiService;
import com.capspay.utils.ExcelColumnDataTypeEnum;
import com.capspay.utils.ExcelExportService;
import com.capspay.utils.ExcelStyleTypeEnum;
import com.capspay.utils.reports.ExcelColumnData;
import com.capspay.utils.reports.ExcelColumnHeader;
import com.capspay.utils.reports.ExcelRowData;
import com.fasterxml.jackson.core.type.TypeReference;

/**
 * This controller is used to perform CRUD operation on cl_client_sui(eor
 * BillingSui) table.
 * 
 * @author svangara
 * 
 */

@RestController
public class BillingSuiController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(BillingSuiController.class);

	@Autowired
	private BillingSuiService billingSuiService;
	
	@Autowired
	ExcelExportService excelExportService;

	/**
	 * get all BillingSui list of eor section
	 * 
	 * @return
	 */
	@RequestMapping(value = "/billingSuiController/getBillingSuiList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<BillingSuiDto> getBillingSuiList(Integer eorId, Integer year) throws Exception {
		logger.info("BillingSuiController -> getBillingSuiList");
		List<BillingSuiDto> billingSuiDto = billingSuiService.getBillingSuiList(eorId, year);
		return billingSuiDto;
	}

	/**
	 * For adding/Updating/Deleting(means just update deleted column)
	 * cl_client_sui(BillingSui) table data
	 * 
	 */
	@RequestMapping(value = "/billingSuiController/saveOrUpdateBillingSui", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	BillingSuiDto saveOrUpdateBillingSui(@RequestBody BillingSuiDto billingSuiDto) throws Exception {
		logger.info("BillingSuiController -> saveOrUpdateBillingSui");
		try {
			
			billingSuiDto = encodeClass(BillingSuiDto.class, billingSuiDto);
			billingSuiDto = this.billingSuiService.saveOrUpdateBillingSui(billingSuiDto);
			billingSuiDto.setSuccess(true);
			return billingSuiDto;
		} catch (Exception e) {
			throw e;
		}
	}

	/**
	 * this return all Year combo list
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/billingSuiController/getYearBillingSuiComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<BillingSuiDto> getYearBillingSuiComboList(Integer eorId, String filterParam) throws Exception {
		logger.info("billingSuiController -> getYearBillingSuiComboList");
		filterParam = escapeHtml(filterParam);
		if(eorId == null || eorId < 1){
			eorId = 1;
		}
		return this.billingSuiService.getYearBillingSuiComboList(eorId, filterParam);
	}
	
	
	@RequestMapping(value = "/billingSuiController/getBillingSuiListExport", method = RequestMethod.GET, headers = "Accept=application/json", produces = "application/xls")
	public @ResponseBody FileSystemResource getBillingSuiListExport(Integer eorId, Integer year, HttpServletResponse response) throws Exception {
		logger.info("billingSuiController -> getBillingSuiListCsv");
		
		List<BillingSuiDto> billingSuiList = billingSuiService.getBillingSuiList(eorId, year);
		
		if (billingSuiList != null && !billingSuiList.isEmpty()) {
			List<ExcelColumnHeader> columnHeaderList = new ArrayList<ExcelColumnHeader>();
			
			ExcelColumnHeader columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("State");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Year");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Rate");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Include Other State SUI Wages In YTD");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Effective Date");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			List<ExcelRowData> rowList = new ArrayList<ExcelRowData>();
			
			// Create respective rows
			for (BillingSuiDto billingSui : billingSuiList) {
				ExcelRowData row = new ExcelRowData();
				
				List<ExcelColumnData> columnDataList = new ArrayList<ExcelColumnData>();
				
				ExcelColumnData columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.lOCKED);
				columnData.setColumnValue(billingSui.getState());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.INTEGER);
				columnData.setStyleType(ExcelStyleTypeEnum.NUMBER);
				columnData.setColumnValue(billingSui.getYear().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.NUMBER);
				columnData.setColumnValue(billingSui.getRate().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.INTEGER);
				columnData.setStyleType(ExcelStyleTypeEnum.NUMBER);
				columnData.setColumnValue(billingSui.getIncludeOtherStateSuiWagesInYtd() == null ? "0" : billingSui.getIncludeOtherStateSuiWagesInYtd().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(billingSui.getEffectiveDate());
				columnDataList.add(columnData);
				
				row.setExcelColumnDataList(columnDataList);
				rowList.add(row);
			}
			
			File excelFile = excelExportService.exportToExcel("BillingSui_", "Billing Sui", columnHeaderList, rowList, 1, response);
			return new FileSystemResource(excelFile);
		}
		throw new Exception ("Not able to generate file");
	}
	
	@RequestMapping(value = "/billingSUIController/importBillingSui", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody String importBillingSui(@RequestBody List<BillingSuiDto> BillingSuiList) throws Exception {
		try {
			BillingSuiList = encodeClassList(new TypeReference<List<BillingSuiDto>>() {}, BillingSuiList);
			billingSuiService.saveOrUpdateBillingSuiList(BillingSuiList);
		} catch(Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return "success";
	}

	public void setBillingSuiService(BillingSuiService billingSuiService) {
		this.billingSuiService = billingSuiService;
	}

}
