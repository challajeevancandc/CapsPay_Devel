package com.capspay.controller.rules;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dao.common.CommonDao;
import com.capspay.dto.rules.SickTimeZipCodesDto;
import com.capspay.service.rules.SickTimeZipCodesService;
import com.capspay.utils.ApplicationConstants;
import com.fasterxml.jackson.core.type.TypeReference;
import org.apache.poi.hssf.usermodel.HSSFRow;
import org.apache.poi.hssf.usermodel.HSSFSheet;
import org.apache.poi.hssf.usermodel.HSSFWorkbook;
import org.apache.poi.util.IOUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import javax.servlet.http.HttpServletResponse;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.util.ArrayList;
import java.util.List;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Sick Time Zip Codes Controller
 * @author vyella
 *
 */

@RestController
public class SickTimeZipCodesController  extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(SickTimeZipCodesController.class);

	@Autowired
	SickTimeZipCodesService sickTimeZipCodesService;

	@Autowired
	private CommonDao commonDao;

	/**
	 * get all Sick Time Zip Codes list of Rules section(admin)
	 * 
	 * @return
	 * @throws Exception 
	 */

	@RequestMapping(value = "/sickTimeZipCodesController/getSickTimeZipCodesList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<SickTimeZipCodesDto> getSickTimeAccrualRulesList(@RequestParam(value="sickTimeAccrualRuleId", defaultValue="") Integer sickRuleId) throws Exception {
		logger.info("sickTimeZipCodesController -> getSickTimeZipCodesList");
		return sickTimeZipCodesService.getSickTimeZipCodesList(sickRuleId);
	}

	@RequestMapping(value = "/sickTimeZipCodesController/saveOrUpdateSickTimeZipCodes", method = RequestMethod.POST,headers = "Accept=application/json")
	public @ResponseBody
	SickTimeZipCodesDto saveOrUpdateSicktimeZipCodes(@RequestBody SickTimeZipCodesDto sickTimeZipCodesDto) throws Exception {
		logger.info("sickTimeZipCodesController -> saveOrUpdateSicktimeZipCodes");
		sickTimeZipCodesDto = encodeClass(SickTimeZipCodesDto.class, sickTimeZipCodesDto);
		Pattern pattern = Pattern.compile(ApplicationConstants.US_ZIP_REGEX);
		Matcher matcher = pattern.matcher(sickTimeZipCodesDto.getZipCodeFrom());
		Matcher matcher1 = pattern.matcher(sickTimeZipCodesDto.getZipCodeTo());
		if(!matcher.matches() || !matcher1.matches()) {
			throw new Exception("Invalid Zipcode");
		}
		if(sickTimeZipCodesDto.getSickTimeAccrualRuleId() == null) {
			return new SickTimeZipCodesDto();
		}
		return sickTimeZipCodesService.saveOrUpdateSickTimeZipCodes(sickTimeZipCodesDto);
	}


	@RequestMapping(value = "/sickTimeZipCodesController/downloadSample", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	void downloadSample(HttpServletResponse response) throws Exception {
		logger.info("sickTimeZipCodesController -> downloadSample");
		InputStream inputStream = null;
		try {
			String filename = System.getProperty("java.io.tmpdir") + "SickTimeZipCode.xls" ;
			HSSFWorkbook workbook = new HSSFWorkbook();
			HSSFSheet sheet = workbook.createSheet("ZipCodes");  
			HSSFRow rowhead = sheet.createRow((short)0);
			rowhead.createCell(0).setCellValue("Sick Rule Name");
			rowhead.createCell(1).setCellValue("Zip Code From");
			rowhead.createCell(2).setCellValue("Zip Code To");
			if(filename != null) {
				filename = sanitizePathTraversal(filename);
			}
			File file= new File(filename);
			FileOutputStream fileOut = null;
			try {
				if (!file.isDirectory()) {
					if (!file.exists()) {
						fileOut = new FileOutputStream(file.getCanonicalPath());
						workbook.write(fileOut);

					}
				}
			} catch (Exception e) {
				logger.debug("File does not exist");
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			}finally {
				if(fileOut != null) {
					fileOut.close();
				}
			}
			inputStream = new FileInputStream(file.getCanonicalPath());
			response.setContentType("APPLICATION/OCTET-STREAM");   
			response.setHeader("Content-Disposition", "attachment; filename="+"SickTimeZipCode_Sample.xls" ); 
			IOUtils.copy(inputStream, response.getOutputStream());
			response.flushBuffer();
			commonDao.saveAPILog("downloadSample","Downloaded Sample Excel", "Your excel file has been generated!", null);
			workbook.close();
		} catch ( Exception ex ) {
			logger.error("Exception in Class : "+ex.getStackTrace()[1].getClassName()+" and Method : "+ex.getStackTrace()[1].getMethodName()+" : "+ex.getMessage());
			System.out.println(ex);
			throw ex;
		}finally {
			if(inputStream != null) {
				inputStream.close();
			}
		}
	}

	@RequestMapping(value = "/sickTimeZipCodesController/importSickTimeZipCodes", method = RequestMethod.POST,headers = "Accept=application/json")
	public @ResponseBody
	String readFile(@RequestBody List<SickTimeZipCodesDto> sickTimeZipCodesDtos, @RequestParam(value="sickTimeAccrualRuleId", defaultValue="0") Integer sickRuleId,   HttpServletResponse response) throws Exception {
		logger.info("sickTimeZipCodesController -> readFile : " + sickRuleId);
		try {
			Pattern pattern = Pattern.compile(ApplicationConstants.US_ZIP_REGEX);
			List<SickTimeZipCodesDto> validatedZipCodes = new ArrayList<SickTimeZipCodesDto>();
			sickTimeZipCodesDtos = encodeClassList(new TypeReference<List<SickTimeZipCodesDto>>() {}, sickTimeZipCodesDtos);
			for (SickTimeZipCodesDto dto : sickTimeZipCodesDtos)
			{
				Matcher matcher = pattern.matcher(dto.getZipCodeFrom());
				Matcher matcher1 = pattern.matcher(dto.getZipCodeTo());

				if(matcher.matches() && matcher1.matches()) {
					validatedZipCodes.add(dto);
				}
			}
			sickTimeZipCodesService.bulkInsertZipCodes(validatedZipCodes, sickRuleId);
			return "Success";
		}  catch (Exception e) {
			throw e;
		} 
	}

}
