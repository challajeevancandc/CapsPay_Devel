package com.capspay.controller.setup;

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
import com.capspay.dto.setup.WcGroupDetailDto;
import com.capspay.service.setup.WcGroupDetailService;
import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import com.capspay.utils.ExcelColumnDataTypeEnum;
import com.capspay.utils.ExcelExportService;
import com.capspay.utils.ExcelStyleTypeEnum;
import com.capspay.utils.reports.ExcelColumnData;
import com.capspay.utils.reports.ExcelColumnHeader;
import com.capspay.utils.reports.ExcelRowData;
import com.fasterxml.jackson.core.type.TypeReference;

/**
 * 
 * @author svangara
 * 
 */

@RestController
public class WcGroupDetailsController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(WcGroupDetailsController.class);

	@Autowired
	private WcGroupDetailService wcGroupDetailService;
	
	@Autowired
	ExcelExportService excelExportService;
	

	@RequestMapping(value = "/wcGroupDetailsController/getWcGroupDetailList", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody
	List<WcGroupDetailDto> getWcGroupDetailList(Integer wcGroupId, String state) throws Exception {
		logger.info("WcGroupDetailController -> getWcGroupDetailList");
		state = escapeHtml(state);
		List<WcGroupDetailDto> wcGroupDetailDtoList = new ArrayList<WcGroupDetailDto>();
		try {
			wcGroupDetailDtoList = wcGroupDetailService.getWcGroupDetailList(wcGroupId, state);
			return wcGroupDetailDtoList;
		} catch (Exception e) {
			throw e;
		}
	}

	@RequestMapping(value = "/wcGroupDetailsController/saveOrUpateWcGroupDetail", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	WcGroupDetailDto saveOrUpateWcGroupDetail(@RequestBody WcGroupDetailDto wcGroupDetailDto) throws Exception {
		logger.info("WcGroupDetailController -> saveOrUpateWcGroupDetail");
		try {
			wcGroupDetailDto = encodeClass(WcGroupDetailDto.class, wcGroupDetailDto);
			wcGroupDetailDto = this.wcGroupDetailService.saveOrUpateWcGroupDetail(wcGroupDetailDto);
			return wcGroupDetailDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/wcGroupDetailsController/getWcGroupDetailExportList", method = RequestMethod.GET, headers = "Accept=application/json", produces = "application/xls")
	public @ResponseBody FileSystemResource getWcGroupDetailExportList(Integer wcGroupId, HttpServletResponse response) throws Exception {
		logger.info("WcGroupDetailController -> getWcGroupDetailExportList");
		
		List<WcGroupDetailDto> wcGroupDetailExportList = new ArrayList<WcGroupDetailDto>();
		wcGroupDetailExportList = wcGroupDetailService.getWcGroupDetailExportList(wcGroupId);
		
		if (wcGroupDetailExportList != null && !wcGroupDetailExportList.isEmpty()) {
			
			List<ExcelColumnHeader> columnHeaderList = new ArrayList<ExcelColumnHeader>();
			
			ExcelColumnHeader columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("WC Group");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("WC State");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("WC Code");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Is Based On Hours");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Is exclude Corp");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Rate");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Limit");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Effective Date");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Sub W/C Code");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			List<ExcelRowData> rowList = new ArrayList<ExcelRowData>();
			
			for (WcGroupDetailDto wcGroupDetailExportData : wcGroupDetailExportList) {
				ExcelRowData row = new ExcelRowData();
				
				List<ExcelColumnData> columnDataList = new ArrayList<ExcelColumnData>();
				
				ExcelColumnData columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.lOCKED);
				columnData.setColumnValue(wcGroupDetailExportData.getWcGroup());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.lOCKED);
				columnData.setColumnValue(wcGroupDetailExportData.getState());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.lOCKED);
				columnData.setColumnValue(wcGroupDetailExportData.getWcCode());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.INTEGER);
				columnData.setStyleType(ExcelStyleTypeEnum.NUMBER);
				columnData.setColumnValue(wcGroupDetailExportData.getIsBasedOnHours() == null ? "0" : wcGroupDetailExportData.getIsBasedOnHours().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.INTEGER);
				columnData.setStyleType(ExcelStyleTypeEnum.NUMBER);
				columnData.setColumnValue(wcGroupDetailExportData.getIsExcludeCorporations() == null ? "0" : wcGroupDetailExportData.getIsExcludeCorporations().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(wcGroupDetailExportData.getRate() == null ? "0.0000" : wcGroupDetailExportData.getRate().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(wcGroupDetailExportData.getLimit() == null ? "0.0000" : wcGroupDetailExportData.getLimit().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(wcGroupDetailExportData.getEffectiveDate());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(wcGroupDetailExportData.getSubWorkersCompCode() == null ? EMPTY_STRING : wcGroupDetailExportData.getSubWorkersCompCode());
				columnDataList.add(columnData);
				
				row.setExcelColumnDataList(columnDataList);
				rowList.add(row);
			}
			
			File excelFile = excelExportService.exportToExcel("WcGroupDetail_" + wcGroupDetailExportList.get(0).getWcGroup(), "WC Group", columnHeaderList, rowList, 3, response);
			return new FileSystemResource(excelFile);
		}
		throw new Exception ("Not able to generate file");
		
	}
	
	@RequestMapping(value = "/wcGroupDetailsController/importWcGroupDetail", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody String importWcGroupDetail(@RequestBody List<WcGroupDetailDto> wcGroupDetailList) throws Exception {
		try {
			wcGroupDetailList = encodeClassList(new TypeReference< List<WcGroupDetailDto>>() {}, wcGroupDetailList);
			wcGroupDetailService.saveOrUpdateImportedWcGroupDetails(wcGroupDetailList);
		} catch(Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return "success";
	}

	public void setWcGroupDetailService(WcGroupDetailService wcGroupDetailService) {
		this.wcGroupDetailService = wcGroupDetailService;
	}

}
