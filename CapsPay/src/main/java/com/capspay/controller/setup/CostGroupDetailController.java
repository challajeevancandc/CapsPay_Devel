package com.capspay.controller.setup;

import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.servlet.http.HttpServletResponse;

import org.apache.poi.hssf.usermodel.HSSFCellStyle;
import org.apache.poi.hssf.usermodel.HSSFFont;
import org.apache.poi.hssf.usermodel.HSSFRow;
import org.apache.poi.hssf.usermodel.HSSFSheet;
import org.apache.poi.hssf.usermodel.HSSFWorkbook;
import org.apache.poi.hssf.util.HSSFColor;
import org.apache.poi.ss.usermodel.BorderStyle;
import org.apache.poi.util.IOUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.combo.CategoryTypeComboDto;
import com.capspay.dto.combo.CostCodeComboDto;
import com.capspay.dto.setup.CostCodeDetailsImportVO;
import com.capspay.dto.setup.CostCodeExportDataVO;
import com.capspay.dto.setup.CostGroupDetailDto;
import com.capspay.dto.setup.CostGroupOverHeadDto;
import com.capspay.dto.setup.OverheadExportDataVO;
import com.capspay.service.setup.CategoryTypeService;
import com.capspay.service.setup.CostGroupDetailService;
import com.capspay.utils.DateUtil;
import com.fasterxml.jackson.core.type.TypeReference;

/**
 * 
 * @author svangara
 * 
 */

@RestController
public class CostGroupDetailController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(CostGroupDetailController.class);
	@Autowired
	private CostGroupDetailService costGroupDetailService;

	@Autowired
	private CategoryTypeService categoryTypeService;

	@Autowired
	Environment environment;

	@RequestMapping(value = "/costGroupDetailController/getCostGroupCostCodeList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<CostGroupDetailDto> getCostGroupCostCodeList(Integer eorId, Integer costGroupId, String tk1Value, Integer categoryTypeId) {
		logger.info("CostGroupDetailController -> getCostGroupCostCodeList");
		tk1Value = escapeHtml(tk1Value);
		List<CostGroupDetailDto> costGroupDetailDtoList = new ArrayList<CostGroupDetailDto>();
		try {
			costGroupDetailDtoList = costGroupDetailService.getCostGroupCostCodeList(eorId, costGroupId, tk1Value, categoryTypeId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return costGroupDetailDtoList;
	}

	@RequestMapping(value = "/costGroupDetailController/getCostGroupOverheadTypeList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<CostGroupOverHeadDto> getCostGroupOverheadTypeList(Integer costGroupId, Integer eorId, Integer categoryTypeId) {
		logger.info("CostGroupDetailController -> getCostGroupOverheadTypeList");
		List<CostGroupOverHeadDto> costGroupOverHeadList = new ArrayList<CostGroupOverHeadDto>();
		try {
			costGroupOverHeadList = costGroupDetailService.getCostGroupOverHeadList(costGroupId, eorId, categoryTypeId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return costGroupOverHeadList;
	}

	@RequestMapping(value = "/costGroupDetailController/saveOrUpdateCostGroupCostCode", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody CostGroupDetailDto saveOrUpdateCostGroupDetail(@RequestBody CostGroupDetailDto costGroupDetailDto) throws Exception {
		logger.info("CostGroupDetailController -> saveOrUpdateCostGroupDetail");
		try {
			costGroupDetailDto = encodeClass(CostGroupDetailDto.class, costGroupDetailDto);
			costGroupDetailDto = this.costGroupDetailService.saveOrUpdateCostGroupDetail(costGroupDetailDto);
			if (costGroupDetailDto.getUpdateCount() == -1) {
				costGroupDetailDto.setMessage("Cost Code and Cost Group cannot be the same as an existing record");
			}
			return costGroupDetailDto;
		} catch (Exception e) {
			throw e;
		}
	}

	@RequestMapping(value = "/costGroupDetailController/saveOrUpdateCostGroupOverheadType", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	CostGroupOverHeadDto saveOrUpdateCostGroupOverheadType(@RequestBody CostGroupOverHeadDto costGroupOverHeadDto) throws Exception {
		logger.info("CostGroupDetailController -> saveOrUpdateCostGroupOverheadType");
		try {
			costGroupOverHeadDto = encodeClass(CostGroupOverHeadDto.class, costGroupOverHeadDto);
			costGroupOverHeadDto = this.costGroupDetailService.saveOrUpdateCostGroupOverHead(costGroupOverHeadDto);
			return costGroupOverHeadDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@RequestMapping(value = "/costGroupDetailController/importCostGroupDetails", method = RequestMethod.POST, headers = "Accept=application/json", consumes = MediaType.APPLICATION_JSON_VALUE, produces = MediaType.APPLICATION_JSON_VALUE)
	public @ResponseBody
	String importCostGroupDetails(@RequestBody List<CostCodeDetailsImportVO> costGroupDetailDtos, @RequestParam("eorId") Integer eorId ) throws Exception {
		logger.info("CostGroupDetailController -> saveOrUpdateCostGroupOverheadType");

		if(costGroupDetailDtos == null || costGroupDetailDtos.isEmpty()) {
			throw new Exception("Invalid file data");
		}
		try {
			costGroupDetailDtos = encodeClassList(new TypeReference<List<CostCodeDetailsImportVO>>() {}, costGroupDetailDtos);
			boolean duplicateCheck = false;
			boolean invalidCategory = false;
			List<CategoryTypeComboDto> categoryTypeComboDtoList  = this.categoryTypeService.getCategoryTypeComboList(eorId);
			List<CategoryTypeComboDto> costCodes = costGroupDetailService.fetchAllCostCodeDetails(eorId);
			Map<String, String> costCodesMap = this.prepareCostCodesMap(costCodes);
			Map<String, CategoryTypeComboDto> categoryMap = this.convertCategoryListToMap(categoryTypeComboDtoList);
			for (CostCodeDetailsImportVO costGroupDetailDto : costGroupDetailDtos) {
				if(categoryMap.containsKey(costGroupDetailDto.getCategoryType())) {
					CostCodeComboDto  duplicateCostCodeGroup = costGroupDetailService.getCostCodeComboListByTKValueAndCatType(costGroupDetailDto.getTk1Value(), costGroupDetailDto.getAccountType(), 
							costGroupDetailDto.getDescription(), costGroupDetailDto.getEorId(), costGroupDetailDto.getCostGroupId());

					if(duplicateCostCodeGroup == null) {
						CostGroupDetailDto coGroupDetailDto = new CostGroupDetailDto();
						BeanUtils.copyProperties(costGroupDetailDto, coGroupDetailDto);
						coGroupDetailDto.setCostGroupDetailId(0);
						CategoryTypeComboDto dto = categoryMap.get(costGroupDetailDto.getCategoryType());
						coGroupDetailDto.setCategoryTypeId(dto.getCategoryTypeId());
						if(coGroupDetailDto.getDescription() == null) {
							if(costCodesMap.containsKey(costGroupDetailDto.getTk1Value().trim())) {
								coGroupDetailDto.setDescription(costCodesMap.get(costGroupDetailDto.getTk1Value().trim()));
							}
						}
						coGroupDetailDto = this.costGroupDetailService.saveOrUpdateCostGroupDetail(coGroupDetailDto);
					} else {
						logger.debug("Duplicate data found");
						CostGroupDetailDto coGroupDetailDto = new CostGroupDetailDto();
						BeanUtils.copyProperties(costGroupDetailDto, coGroupDetailDto);
						coGroupDetailDto.setDescription(costGroupDetailDto.getDescription());
						coGroupDetailDto.setCategoryTypeId(categoryMap.get(costGroupDetailDto.getCategoryType()).getCategoryTypeId());
						coGroupDetailDto.setCostGroupDetailId(duplicateCostCodeGroup.getCostGroupDetailId());
						coGroupDetailDto.setCostGroupId(costGroupDetailDto.getCostGroupId());
						coGroupDetailDto.setCostCodeId(duplicateCostCodeGroup.getCostCodeId());
						coGroupDetailDto.setUpdateCount(duplicateCostCodeGroup.getUpdateCount());
						coGroupDetailDto.setMessage("file");
						this.costGroupDetailService.saveOrUpdateCostGroupDetail(coGroupDetailDto);
					}
				} else {
					logger.debug("invalid Category data");
					invalidCategory = true;
				}
			}

			if(duplicateCheck) {
				return "duplicatesIgnored";
			} else if(invalidCategory) {
				return "invalidCategory";
			}else {
				return "Success";
			}
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw new Exception("Error occurred while Importing excel file");
		}
	}

	private Map<String, String> prepareCostCodesMap(List<CategoryTypeComboDto> costCodes) {
		Map<String, String> data = new HashMap<>();
		for(CategoryTypeComboDto costCode : costCodes) {
			data.put(costCode.getCategoryType(), costCode.getDescription());
		}
		return data;
	}

	private Map<String, CategoryTypeComboDto> convertCategoryListToMap(
			List<CategoryTypeComboDto> categoryTypeComboDtoList) {
		Map<String, CategoryTypeComboDto> data = new HashMap<>();
		for (CategoryTypeComboDto categoryTypeComboDto : categoryTypeComboDtoList) {
			data.put(categoryTypeComboDto.getCategoryType().trim(), categoryTypeComboDto);
		}
		return data;
	}

	@RequestMapping(value = "/costGroupDetailController/exportCostCodeDetails", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody
	void exportCostCodeDetails(@RequestParam(value="costGroupId")Integer  costGroupId, 
			@RequestParam(value="tk1Value", required=false)  String tk1Value, 
			@RequestParam(value="category",  required=false)  Integer categoryTypeId,
			@RequestParam(value="eorId" , required=false, defaultValue="") Integer eorId,
			@RequestParam(value="tk1Name" , required=false, defaultValue="") String tk1Name,
			HttpServletResponse response ) throws Exception {
		logger.info("CostGroupDetailController -> saveOrUpdateCostGroupOverheadType");
		List<CostCodeExportDataVO> costGroupDetailDtoList = new ArrayList<CostCodeExportDataVO>();
		InputStream inputStream = null;
		HSSFWorkbook workbook = null;
		try {
			String filename = "CostCodeDetails"+"_"+DateUtil.getCurrentDateByFormat("yyyy_MM_dd_hh_mm_ss")+".xls" ;

			workbook = new HSSFWorkbook();
			HSSFSheet sheet = workbook.createSheet("CostCodes");  
			HSSFRow rowhead = sheet.createRow((short)0);
			rowhead.createCell(0).setCellValue("Cost Group");
			rowhead.createCell(1).setCellValue(tk1Name);
			rowhead.createCell(2).setCellValue("Description");
			rowhead.createCell(3).setCellValue("Category");

			//Create a new font and alter it.
			HSSFFont font = workbook.createFont();
			font.setFontHeightInPoints((short) 30);
			font.setFontName("IMPACT");
			font.setColor(HSSFColor.HSSFColorPredefined.BRIGHT_GREEN.getIndex());

			//Set font into style
			HSSFCellStyle style = workbook.createCellStyle();
			style.setFont(font);style.setBorderBottom(BorderStyle.THIN);

			rowhead.setRowStyle(style);

			tk1Value = escapeHtml(tk1Value);
			costGroupDetailDtoList = costGroupDetailService.getCostGroupCostCodeExportData(eorId, costGroupId, tk1Value, categoryTypeId);

			logger.info("costGroupDetailDtoList    :    " + costGroupDetailDtoList.size());
			for(int i=0; i < costGroupDetailDtoList.size(); i++) {
				HSSFRow rowObj = sheet.createRow((short)(i+1));
				rowObj.createCell(0).setCellValue(costGroupDetailDtoList.get(i).getCostGroup());
				rowObj.createCell(1).setCellValue(costGroupDetailDtoList.get(i).getTk1Value());
				rowObj.createCell(2).setCellValue(costGroupDetailDtoList.get(i).getDescription());
				rowObj.createCell(3).setCellValue(costGroupDetailDtoList.get(i).getCatType());
			}

			String filePath = environment.getProperty("FILESERVER_TMPPATH");

			File excelFile = new File(filePath, filename);
			FileOutputStream out=null;
			//Write the workbook in file system
			try {
				if(excelFile.exists() && excelFile.isDirectory()) {
					out = new FileOutputStream(excelFile);
					workbook.write(out);
				} 

			} catch (Exception e) {
				logger.debug("File does not exist");
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			}finally {
				if(out != null) {
					out.close();
				}
			}

			inputStream = new FileInputStream(excelFile);
			response.setContentType("APPLICATION/OCTET-STREAM");   
			response.setHeader("Content-Disposition", "attachment; filename="+filename ); 
			IOUtils.copy(inputStream, response.getOutputStream());
			excelFile.delete();
			response.flushBuffer();
			logger.debug("Your excel file has been generated!");
		} catch ( Exception ex ) {
			logger.error("Exception in Class : "+ex.getStackTrace()[1].getClassName()+" and Method : "+ex.getStackTrace()[1].getMethodName()+" : "+ex.getMessage());
			throw ex;
		}finally {
			if(inputStream != null) {
				inputStream.close();
			}
			if(workbook!=null){
				workbook.close();
			}
		}
	}

	@RequestMapping(value = "/costGroupDetailController/importOverheadTypesData", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	String saveOrUpdateCostGroupOverheadType(@RequestBody List<CostGroupOverHeadDto> costGroupOverHeadDtos, @RequestParam Integer eorId) throws Exception {
		logger.info("CostGroupDetailController -> saveOrUpdateCostGroupOverheadType");
		try {
			costGroupOverHeadDtos = encodeClassList(new TypeReference<List<CostGroupOverHeadDto>>() {}, costGroupOverHeadDtos);
			boolean duplicateCheck = false;
			List<String> duplicateFilter = new ArrayList<String>();
			Map<String, Integer> mapData = costGroupDetailService.getOverheadTypeData(eorId);
			Integer costGroupId = null;
			Integer categoryTypeId = null;
			for (CostGroupOverHeadDto costGroupOverHeadDto : costGroupOverHeadDtos) {
				costGroupId = costGroupOverHeadDto.getCostGroupId();
				categoryTypeId = costGroupOverHeadDto.getCategoryTypeId();
				break;
			}
			if(categoryTypeId == null) {
				throw new Exception("Invalid Category type");
			}
			List<CostGroupOverHeadDto>  overheadGrs = costGroupDetailService.getCostGroupOverHeadList(costGroupId, eorId, categoryTypeId);
			Map<String, CostGroupOverHeadDto> existingOverheadGrps = this.prepareExistingOverheadGrps(overheadGrs, eorId);
			String key = null;
			String duplicateCheckKey = null;
			List<String> invalidOverheadTypes = new ArrayList<String>();

			for (CostGroupOverHeadDto costGroupOverHeadDto : costGroupOverHeadDtos) {
				key = costGroupOverHeadDto.getOverheadType();
				duplicateCheckKey = costGroupOverHeadDto.getOverheadType();

				if(mapData.containsKey(key) ) {
					if(!existingOverheadGrps.containsKey(duplicateCheckKey)) {
						costGroupOverHeadDto.setOverheadTypeId(mapData.get(key));
						if(!duplicateFilter.contains(costGroupOverHeadDto.getOverheadType().trim())) {
							costGroupOverHeadDto = this.costGroupDetailService.saveOrUpdateCostGroupOverHead(costGroupOverHeadDto);
							duplicateFilter.add(costGroupOverHeadDto.getOverheadType().trim());
						}
					} else {
						CostGroupOverHeadDto updatedCostGroupOverHeadDto = new CostGroupOverHeadDto();
						updatedCostGroupOverHeadDto = existingOverheadGrps.get(duplicateCheckKey);
						updatedCostGroupOverHeadDto.setOverheadTypeId(mapData.get(key));
						updatedCostGroupOverHeadDto.setTk1Value(costGroupOverHeadDto.getTk1Value());
						updatedCostGroupOverHeadDto.setEorId(eorId);
						costGroupOverHeadDto = this.costGroupDetailService.saveOrUpdateCostGroupOverHead(updatedCostGroupOverHeadDto);
					}
				} else {
					invalidOverheadTypes.add(key);
					logger.debug("Bad data");
				}
			}

			if(duplicateCheck) {
				return "duplicatesIgnored";
			} else if(!invalidOverheadTypes.isEmpty()){
				return "invalidData";
			} else {
				return "Success";
			}
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw new Exception("Error occurred while Importing excel file");
		}
	}


	private Map<String, CostGroupOverHeadDto> prepareExistingOverheadGrps(List<CostGroupOverHeadDto> overheadGrs, Integer eorId) {
		String key = null;
		List<String> existingOverheadGrps  = new ArrayList<String>();
		Map<String, CostGroupOverHeadDto> map = new HashMap<>();
		for (CostGroupOverHeadDto costGroupOverHeadDto : overheadGrs) {
			key = costGroupOverHeadDto.getOverheadType() + "#" + costGroupOverHeadDto.getTk1Value();
			map.put(costGroupOverHeadDto.getOverheadType(), costGroupOverHeadDto);
			existingOverheadGrps.add(key);
		}
		return map;
	}

	@RequestMapping(value = "/costGroupDetailController/exportOverheadDetails", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody
	void exportOverheadDetails(@RequestParam(value="costGroupId")Integer  costGroupId, 
			@RequestParam(value="tk1Value", required=false)  String tk1Value, 
			@RequestParam(value="category",  required=false)  Integer categoryTypeId,
			@RequestParam(value="eorId" , required=true) Integer eorId,
			@RequestParam(value="tk1Name" , required=false, defaultValue="") String tk1Name,
			HttpServletResponse response ) throws Exception {
		logger.info("CostGroupDetailController -> saveOrUpdateCostGroupOverheadType");
		List<OverheadExportDataVO> costGroupDetailDtoList = new ArrayList<OverheadExportDataVO>();

		if(costGroupId == null) {
			throw new Exception("Invalid cost group id");
		}
		if(categoryTypeId == null) {
			throw new Exception("Invalid category type id");
		}
		InputStream inputStream = null;
		try {
			String filename = "OverheadDetails"+"_"+DateUtil.getCurrentDateByFormat("yyyy_MM_dd_hh_mm_ss")+".xls" ;

			HSSFWorkbook workbook = new HSSFWorkbook();
			HSSFSheet sheet = workbook.createSheet("Overhead");  
			HSSFRow rowhead = sheet.createRow((short)0);
			rowhead.createCell(0).setCellValue("Cost Group");
			rowhead.createCell(1).setCellValue("Category");
			rowhead.createCell(2).setCellValue("Overhead Type");
			//rowhead.createCell(3).setCellValue("Description");
			rowhead.createCell(3).setCellValue(tk1Name);


			//Create a new font and alter it.
			HSSFFont font = workbook.createFont();
			font.setFontHeightInPoints((short) 30);
			font.setFontName("IMPACT");
			font.setColor(HSSFColor.HSSFColorPredefined.BRIGHT_GREEN.getIndex());

			//Set font into style
			HSSFCellStyle style = workbook.createCellStyle();
			style.setFont(font);
			style.setBorderBottom(BorderStyle.THIN);

			rowhead.setRowStyle(style);


			costGroupDetailDtoList = costGroupDetailService.getOverheadExportData(eorId, costGroupId, tk1Value, categoryTypeId);
			for(int i=0; i < costGroupDetailDtoList.size(); i++) {
				HSSFRow rowObj = sheet.createRow((short)(i+1));
				
				rowObj.createCell(0).setCellValue(costGroupDetailDtoList.get(i).getCostGroup());
				rowObj.createCell(1).setCellValue(costGroupDetailDtoList.get(i).getCategoryType());
				rowObj.createCell(2).setCellValue(costGroupDetailDtoList.get(i).getOverHeadType());
				//rowObj.createCell(3).setCellValue(costGroupDetailDtoList.get(i).getOverHeadDescription());
				rowObj.createCell(3).setCellValue(costGroupDetailDtoList.get(i).getTk1Value());
			}

			String filePath = environment.getProperty("FILESERVER_TMPPATH");
			FileOutputStream fileOut = null;

			File file = new File(filePath, filename);
			try {
				if (!file.isDirectory()) {
					if (!file.exists()) {
						fileOut = new FileOutputStream(file);
						workbook.write(fileOut);

					}
				}
			} catch (Exception e) {
				logger.debug("File does not exist");
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				throw e;
			}finally {
				if(fileOut != null) {
					fileOut.close();
				}
			}
			inputStream = new FileInputStream(file);
			response.setContentType("APPLICATION/OCTET-STREAM");   
			response.setHeader("Content-Disposition", "attachment; filename="+filename); 
			IOUtils.copy(inputStream, response.getOutputStream());
			response.flushBuffer();
			logger.debug("Your excel file has been generated!");
			workbook.close();
		} catch ( Exception ex ) {
			logger.error("Exception in Class : "+ex.getStackTrace()[1].getClassName()+" and Method : "+ex.getStackTrace()[1].getMethodName()+" : "+ex.getMessage());
			throw ex;
		}finally {
			inputStream.close();
		}
	}
	@RequestMapping(value = "/costGroupDetailController/deleteCostGroupDetails", method = RequestMethod.POST, headers = "Accept=application/json")
	public String deleteCostGroupDetails(@RequestBody List<CostGroupDetailDto> costGroupDetailDto)throws Exception{
		logger.info("CostGroupDetailController -> deleteCostGroupDetails");
		costGroupDetailDto = encodeClassList(new TypeReference<List<CostGroupDetailDto>>(){}, costGroupDetailDto);
		String deleteStatus=this.costGroupDetailService.deleteCostGroupDetails(costGroupDetailDto);
		return escapeHtml(deleteStatus);
		
	}
	@RequestMapping(value = "/costGroupDetailController/deleteCostGroupOverheadType", method = RequestMethod.POST, headers = "Accept=application/json")
	public String deleteCostGroupOverheadType(@RequestBody List<CostGroupOverHeadDto> costGroupOverHeadDto)throws Exception{
		logger.info("CostGroupDetailController -> deleteCostGroupOverheadType");
		costGroupOverHeadDto = encodeClassList(new TypeReference<List<CostGroupOverHeadDto>>(){}, costGroupOverHeadDto);
		String deleteStatus=this.costGroupDetailService.deleteCostGroupOverheadType(costGroupOverHeadDto);
		return escapeHtml(deleteStatus);
		
	}
	
	
	public void setCostGroupDetailService(CostGroupDetailService costGroupDetailService) {
		this.costGroupDetailService = costGroupDetailService;
	}

}
