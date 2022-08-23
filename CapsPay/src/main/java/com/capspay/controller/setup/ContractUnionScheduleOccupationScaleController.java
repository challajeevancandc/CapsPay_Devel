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
import com.capspay.dto.setup.ContractUnionScheduleOccupationScaleDto;
import com.capspay.service.setup.ContractUnionScheduleOccupationScaleService;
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
public class ContractUnionScheduleOccupationScaleController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(ContractUnionScheduleOccupationScaleController.class);

	@Autowired
	private ContractUnionScheduleOccupationScaleService occupationScaleService;
	
	@Autowired
	ExcelExportService excelExportService;

	@RequestMapping(value = "/contractUnionScheduleOccupationScaleController/getContractUnionScheduleOccupationScaleList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ContractUnionScheduleOccupationScaleDto> getContractUnionScheduleOccupationScaleList(Integer contractUnionScheduleOccupationId) throws Exception {
		List<ContractUnionScheduleOccupationScaleDto> occupationScaleDtoList = null;
		logger.info("ContractUnionScheduleOccupationScaleController -> getContractUnionScheduleOccupationScaleList");
		try {
			occupationScaleDtoList = occupationScaleService.getContractUnionScheduleOccupationScaleList(contractUnionScheduleOccupationId);
			return occupationScaleDtoList;
		} catch (Exception e) {
			throw e;
		}
	}

	@RequestMapping(value = "/contractUnionScheduleOccupationScaleController/saveOrUpdateContractUnionScheduleOccupationScale", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ContractUnionScheduleOccupationScaleDto saveOrUpdateContractUnionScheduleOccupationScale(
			@RequestBody ContractUnionScheduleOccupationScaleDto occupationScaleDto)
			throws Exception {
		logger.info("ContractUnionScheduleOccupationScaleController -> saveOrUpdateContractUnionScheduleOccupationScale");
		try {
			occupationScaleDto = encodeClass(ContractUnionScheduleOccupationScaleDto.class, occupationScaleDto);
			occupationScaleDto = this.occupationScaleService.saveOrUpdateContractUnionScheduleOccupationScale(occupationScaleDto);
			return occupationScaleDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/contractUnionScheduleOccupationScaleController/importScaleRates", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody String importScaleRates(@RequestBody List<ContractUnionScheduleOccupationScaleDto> occupationScaleDtoList) throws Exception {
		try {
			occupationScaleDtoList = encodeClassList(new TypeReference<List<ContractUnionScheduleOccupationScaleDto>>() {}, occupationScaleDtoList);
			occupationScaleService.saveImportedScaleRates(occupationScaleDtoList);
		} catch(Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return "success";
	}
			
	@RequestMapping(value = "/contractUnionScheduleOccupationScaleController/exportScaleRates", method = RequestMethod.GET, headers = "Accept=application/json", produces = "application/xls")
	public @ResponseBody FileSystemResource exportScaleRates(Integer contractId, Integer updateUser, HttpServletResponse response) throws Exception {
		List<ContractUnionScheduleOccupationScaleDto> contractScaleRateList = occupationScaleService.getContractScheduleRateByContractId(contractId);
		
		if (contractScaleRateList != null && !contractScaleRateList.isEmpty()) {
			// Create column header
			List<ExcelColumnHeader> columnHeaderList = new ArrayList<ExcelColumnHeader>();
			ExcelColumnHeader columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Contract Name");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Union Id");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Schedule Code");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Occ Code");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Schedule Occupation Id");
			columnHeader.setIsHidden(1);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Scale Rate Id");
			columnHeader.setIsHidden(1);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Prod");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Effective Date");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Scale Rate");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Distant Scale Rate");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Rate Units");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Hourly Scale Rate");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Distant Hourly Scale Rate");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Hourly Scale OT Rate");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Distant Hourly Scale OT Rate");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader.setHeaderName("Scale Prod Fee");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Scale Prod Fee Units");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Distant Scale Prod Fee");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			columnHeader = new ExcelColumnHeader();
			columnHeader.setHeaderName("Benefit Hourly Scale Rate");
			columnHeader.setIsHidden(0);
			columnHeaderList.add(columnHeader);
			
			
			List<ExcelRowData> rowList = new ArrayList<ExcelRowData>();
			// Create respective rows
			for (ContractUnionScheduleOccupationScaleDto scaleRateDto : contractScaleRateList) {
				ExcelRowData row = new ExcelRowData();
				
				List<ExcelColumnData> columnDataList = new ArrayList<ExcelColumnData>();
				
				ExcelColumnData columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.lOCKED);
				columnData.setColumnValue(scaleRateDto.getContractName());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.lOCKED);
				columnData.setColumnValue(scaleRateDto.getUnionId());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.lOCKED);
				columnData.setColumnValue(scaleRateDto.getScheduleCode());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.lOCKED);
				columnData.setColumnValue(scaleRateDto.getOccCode());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.lOCKED);
				columnData.setColumnValue(scaleRateDto.getContractUnionScheduleOccupationId().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.lOCKED);
				columnData.setColumnValue(scaleRateDto.getContractUnionScheduleOccupationScaleId().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(scaleRateDto.getProd());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.DATE);
				columnData.setColumnValue(scaleRateDto.getEffectiveDate());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(scaleRateDto.getScaleRate().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(scaleRateDto.getDistantScaleRate().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(scaleRateDto.getRateUnits());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(scaleRateDto.getHourlyScaleRate().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(scaleRateDto.getDistantHourlyScaleRate().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(scaleRateDto.getHourlyScaleOtRate().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(scaleRateDto.getDistantHourlyScaleOtRate().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(scaleRateDto.getScaleProdFee().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.STRING);
				columnData.setStyleType(ExcelStyleTypeEnum.TEXT);
				columnData.setColumnValue(scaleRateDto.getScaleProdFeeUnits());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(scaleRateDto.getDistantScaleProdFee().toString());
				columnDataList.add(columnData);
				
				columnData = new ExcelColumnData();
				columnData.setDataType(ExcelColumnDataTypeEnum.DECIMAL);
				columnData.setStyleType(ExcelStyleTypeEnum.DECIMAL);
				columnData.setColumnValue(scaleRateDto.getBenefitHourlyScaleRate().toString());
				columnDataList.add(columnData);
				
				row.setExcelColumnDataList(columnDataList);
				rowList.add(row);
			}
			
			File excelFile = excelExportService.exportToExcel("Scale_Rates_" + contractId, "Scale Rates", columnHeaderList, rowList, 5 ,response);
			return new FileSystemResource(excelFile);
		}
		throw new Exception ("Not able to generate file");
	}
	

	public void setOccupationScaleService(
			ContractUnionScheduleOccupationScaleService occupationScaleService) {
		this.occupationScaleService = occupationScaleService;
	}

}
