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
import com.capspay.dto.combo.YearDto;
import com.capspay.dto.eor.EorSUIDto;
import com.capspay.service.eor.EorSUIService;
import com.capspay.utils.ExcelColumnDataTypeEnum;
import com.capspay.utils.ExcelExportService;
import com.capspay.utils.ExcelStyleTypeEnum;
import com.capspay.utils.reports.ExcelColumnData;
import com.capspay.utils.reports.ExcelColumnHeader;
import com.capspay.utils.reports.ExcelRowData;
import com.fasterxml.jackson.core.type.TypeReference;

/**
 * This controller is used to perform CRUD operation on aa_eor_sui(eor EorSUI)
 * table.
 * 
 * @author svangara
 * 
 */

@RestController
public class EorSUIController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(EorSUIController.class);

	@Autowired
	private EorSUIService eorSUIService;
	
	@Autowired
	ExcelExportService excelExportService;

	/**
	 * get all EorSUI list of eor section
	 * 
	 * @return
	 */
	@RequestMapping(value = "/eorSUIController/getEorSUIList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<EorSUIDto> getEorSUIList(Integer eorId, Integer year) throws Exception {
		logger.info("EorSUIController -> getEorSUIList");
		List<EorSUIDto> eorSUIDtos = new ArrayList<EorSUIDto>();
		try {
			eorSUIDtos = eorSUIService.getEorSUIList(eorId, year);
			return eorSUIDtos;
		} catch (Exception e) {
			throw e;
		}
	}

	/**
	 * For adding/Updating/Deleting(means just update deleted column)
	 * aa_eor_sui(EorSUI) table data
	 * 
	 */
	@RequestMapping(value = "/eorSUIController/saveOrUpdateEorSUI", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	EorSUIDto saveOrUpdateEorSUI(@RequestBody EorSUIDto eorSUIDto) throws Exception {
		logger.info("EorSUIController -> saveOrUpdateEorSUI");
		try {
			eorSUIDto = encodeClass(EorSUIDto.class, eorSUIDto);
			eorSUIDto = this.eorSUIService.saveOrUpdateEorSUI(eorSUIDto);
		} catch (Exception e) {
			throw e;
		}
		return eorSUIDto;
	}

	/**
	 * this return all Year combo list
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/eorSUIController/getYearComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<YearDto> getYearComboList(Integer eorId, String filterParam) throws Exception {
		logger.info("eorSUIController -> getYearComboList");
		filterParam = escapeHtml(filterParam);
		if (eorId == null || eorId < 1) {
			eorId = 1;
		}
		return this.eorSUIService.getYearComboList(eorId, filterParam);
	}
	
	
	@RequestMapping(value = "/eorSUIController/getEorSUIListExport", method = RequestMethod.GET, headers = "Accept=application/json", produces = "application/xls")
	public @ResponseBody FileSystemResource getEorSUIListExport(Integer eorId, Integer year, HttpServletResponse response) throws Exception {
		logger.info("eorSUIController -> getEorSUIListCsv");
		
		List<EorSUIDto> eorSuiList = new ArrayList<EorSUIDto>();
		eorSuiList = eorSUIService.getEorSUIList(eorId, year);
		
		if (eorSuiList != null && !eorSuiList.isEmpty()) {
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
			for (EorSUIDto eorsuiDto : eorSuiList) {
				ExcelRowData row = new ExcelRowData();
				
				List<ExcelColumnData> columnDataList = new ArrayList<ExcelColumnData>();
				
				ExcelColumnData columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.lOCKED);
				columnData.setColumnValue(eorsuiDto.getState());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.INTEGER);
				columnData.setStyleType(ExcelStyleTypeEnum.NUMBER);
				columnData.setColumnValue(eorsuiDto.getYear().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.NUMBER);
				columnData.setColumnValue(eorsuiDto.getRate().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.INTEGER);
				columnData.setStyleType(ExcelStyleTypeEnum.NUMBER);
				columnData.setColumnValue(eorsuiDto.getIncludeOtherStateSuiWagesInYtd() == null ? "0" : eorsuiDto.getIncludeOtherStateSuiWagesInYtd().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(eorsuiDto.getEffectiveDate());
				columnDataList.add(columnData);
				
				row.setExcelColumnDataList(columnDataList);
				rowList.add(row);
			}
			
			File excelFile = excelExportService.exportToExcel("EorSui_", "Eor Sui", columnHeaderList, rowList, 1, response);
			return new FileSystemResource(excelFile);
		}
		throw new Exception ("Not able to generate file");
	}
	
	@RequestMapping(value = "/eorSUIController/importEorSui", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody String importEorSui(@RequestBody List<EorSUIDto> eorSUIList) throws Exception {
		try {
			eorSUIList = encodeClassList(new TypeReference<List<EorSUIDto>>() {}, eorSUIList);
			eorSUIService.saveOrUpdateEorSuiList(eorSUIList);
		} catch(Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return "success";
	}

	public void setEorSUIService(EorSUIService eorSUIService) {
		this.eorSUIService = eorSUIService;
	}

}
