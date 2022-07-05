package com.capspay.controller.client;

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
import com.capspay.dto.client.ClientBillingSuiDto;
import com.capspay.dto.combo.YearDto;
import com.capspay.service.client.ClientBillingSuiService;
import com.capspay.utils.ExcelColumnDataTypeEnum;
import com.capspay.utils.ExcelExportService;
import com.capspay.utils.ExcelStyleTypeEnum;
import com.capspay.utils.reports.ExcelColumnData;
import com.capspay.utils.reports.ExcelColumnHeader;
import com.capspay.utils.reports.ExcelRowData;
import com.fasterxml.jackson.core.type.TypeReference;

@RestController
public class ClientBillingSuiController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientBillingSuiController.class);
	
	@Autowired
	private ClientBillingSuiService clientBillingSuiService; 
	
	@Autowired
	ExcelExportService excelExportService;
	
	@RequestMapping(value = "/clientBillingSuiController/getClientBillingSuiList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ClientBillingSuiDto> getClientBillingSuiList(final Integer clientId, final Integer eorId, final Integer year) throws Exception {
		logger.info("ClientBillingSuiController->getClientBillingSuiList");
		List<ClientBillingSuiDto> clientBillingSuiDto = this.clientBillingSuiService.getClientBillingSuiList(clientId, eorId, year);
		return clientBillingSuiDto;
		
	}
	
	/**
	 * this return all Year combo list
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/clientBillingSuiController/getClientBillingSuiYearComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<YearDto> getClientBillingSuiYearComboList(Integer eorId, String filterParam) throws Exception {
		logger.info("clientBillingSuiController -> getClientBillingSuiYearComboList");
		if (eorId == null || eorId < 1) {
			eorId = 1;
		}
		filterParam = escapeHtml(filterParam);
		return this.clientBillingSuiService.getClientBillingSuiYearComboList(eorId, filterParam);
	}
	
	@RequestMapping(value = "/clientBillingSuiController/saveOrUpdateClientBillingSui", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientBillingSuiDto saveOrUpdateClientBillingSui(@RequestBody ClientBillingSuiDto clientBillingSuiDto) throws Exception {
		try {
			logger.info("ClientBillingSuiController -> saveOrUpdateClientBillingSui");
			clientBillingSuiDto = encodeClass(ClientBillingSuiDto.class, clientBillingSuiDto);
			clientBillingSuiDto = this.clientBillingSuiService.saveOrUpdateClientBillingSui(clientBillingSuiDto);
			return clientBillingSuiDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	
	@RequestMapping(value = "/clientbillingSuiController/getClientBillingSuiListExport", method = RequestMethod.GET, headers = "Accept=application/json", produces = "application/xls")
	public @ResponseBody FileSystemResource getClientBillingSuiListExport(final Integer clientId, final Integer eorId, final Integer year, HttpServletResponse response) throws Exception {
		logger.info("ClientBillingSuiController -> getClientBillingSuiListExport");
		
		List<ClientBillingSuiDto> clientBillingSuiList = this.clientBillingSuiService.getClientBillingSuiList(clientId, eorId,year);
		
		if (clientBillingSuiList != null && !clientBillingSuiList.isEmpty()) {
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
			for (ClientBillingSuiDto clientBillingSui : clientBillingSuiList) {
				ExcelRowData row = new ExcelRowData();
				
				List<ExcelColumnData> columnDataList = new ArrayList<ExcelColumnData>();
				
				ExcelColumnData columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.lOCKED);
				columnData.setColumnValue(clientBillingSui.getState());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.INTEGER);
				columnData.setStyleType(ExcelStyleTypeEnum.NUMBER);
				columnData.setColumnValue(clientBillingSui.getYear().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.NUMBER);
				columnData.setColumnValue(clientBillingSui.getRate().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.INTEGER);
				columnData.setStyleType(ExcelStyleTypeEnum.NUMBER);
				columnData.setColumnValue(clientBillingSui.getIsIncludeOtherStateSuiWagesInYtd() == null ? "0" : clientBillingSui.getIsIncludeOtherStateSuiWagesInYtd().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(clientBillingSui.getEffectiveDate());
				columnDataList.add(columnData);
				
				row.setExcelColumnDataList(columnDataList);
				rowList.add(row);
			}
			
			File excelFile = excelExportService.exportToExcel("ClientBillingSui_", "Client Billing Sui", columnHeaderList, rowList, 1, response);
			return new FileSystemResource(excelFile);
		}
		throw new Exception ("Not able to generate file");
	}
	
	@RequestMapping(value = "/clientbillingSuiController/importClientBillingSui", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody String importBillingSui(@RequestBody List<ClientBillingSuiDto> clientBillingSuiList) throws Exception {
		try {
			clientBillingSuiList = encodeClassList(new TypeReference<List<ClientBillingSuiDto>>() {}, clientBillingSuiList);
			clientBillingSuiService.saveImportedClientBillingSuiList(clientBillingSuiList);
		} catch(Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return "success";
	}

	public void setClientBillingSuiService(ClientBillingSuiService clientBillingSuiService) {
		this.clientBillingSuiService = clientBillingSuiService;
	}

}
