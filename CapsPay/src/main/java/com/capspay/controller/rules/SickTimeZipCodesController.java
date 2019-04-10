package com.capspay.controller.rules;

import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

import javax.servlet.http.HttpServletResponse;

import org.apache.poi.hssf.usermodel.HSSFRow;
import org.apache.poi.hssf.usermodel.HSSFSheet;
import org.apache.poi.hssf.usermodel.HSSFWorkbook;
import org.apache.poi.poifs.filesystem.POIFSFileSystem;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.util.IOUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.rules.SickTimeZipCodesDto;
import com.capspay.service.rules.SickTimeZipCodesService;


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

	/**
	 * get all Sick Time Zip Codes list of Rules section(admin)
	 * 
	 * @return
	 * @throws Exception 
	 */

	@RequestMapping(value = "/sickTimeZipCodesController/getSickTimeZipCodesList", method = RequestMethod.GET)
	public @ResponseBody
	List<SickTimeZipCodesDto> getSickTimeAccrualRulesList(@RequestParam(value="sickRuleId", defaultValue="") Integer sickRuleId) throws Exception {
		logger.info("sickTimeZipCodesController -> getSickTimeZipCodesList");
		return sickTimeZipCodesService.getSickTimeZipCodesList(sickRuleId);
	}

	@RequestMapping(value = "/sicktimeZipcodesController/saveOrUpdateSicktimeZipCodes", method = RequestMethod.POST)
	public @ResponseBody
	SickTimeZipCodesDto saveOrUpdateSicktimeZipCodes(@RequestBody SickTimeZipCodesDto sickTimeZipCodesDto) throws Exception {
		logger.info("sickTimeZipCodesController -> saveOrUpdateSicktimeZipCodes");
		if(sickTimeZipCodesDto.getSickRuleId() == null) {
			return new SickTimeZipCodesDto();
		}
		return sickTimeZipCodesService.saveOrUpdateSickTimeZipCodes(sickTimeZipCodesDto);
	}


	@RequestMapping(value = "/sicktimeZipcodesController/downloadSample", method = RequestMethod.GET)
	public @ResponseBody
	void downloadSample(HttpServletResponse response) throws Exception {
		logger.info("sickTimeZipCodesController -> downloadSample");

		try {

			String filename = System.getProperty("java.io.tmpdir") + "SickTimeZipCode_Sample.xls" ;
			HSSFWorkbook workbook = new HSSFWorkbook();
			HSSFSheet sheet = workbook.createSheet("FirstSheet");  

			HSSFRow rowhead = sheet.createRow((short)0);
			rowhead.createCell(0).setCellValue("No.");
			rowhead.createCell(1).setCellValue("Zip_Code_From");
			rowhead.createCell(2).setCellValue("Zip_Code_To");


			File file= new File(filename);
			try {
				if(!file.exists() && !file.isDirectory()) {
					FileOutputStream fileOut = new FileOutputStream(file);
					workbook.write(fileOut);
					fileOut.close();
				} 

			} catch (Exception e) {
				logger.info("File does not exist");
				e.printStackTrace();
			}

			InputStream inputStream = new FileInputStream(file);
			response.setContentType("APPLICATION/OCTET-STREAM");   
			response.setHeader("Content-Disposition", "attachment; filename="+filename); 
			IOUtils.copy(inputStream, response.getOutputStream());
			response.flushBuffer();
			inputStream.close();
			System.out.println("Your excel file has been generated!");

			workbook.close();

		} catch ( Exception ex ) {
			ex.printStackTrace();
			System.out.println(ex);
		}
	}


	@RequestMapping(value = "/sicktimeZipcodesController/readFile", method = RequestMethod.POST)
	public @ResponseBody
	void readFile(@RequestParam("file") MultipartFile multipartFile, @RequestParam(value="sickRuleId", defaultValue="") Integer sickRuleId,   HttpServletResponse response) throws Exception {
		logger.info("sickTimeZipCodesController -> readFile");
		List<SickTimeZipCodesDto> sickTimeZipCodesDtos = new ArrayList<SickTimeZipCodesDto>();
		FileInputStream fis = null;
		SickTimeZipCodesDto dto = null;
		try {
			File file = multipartToFile(multipartFile, "SickTimeZipCode_Sample.xls");
			FileInputStream excelFile = new FileInputStream(file);
			HSSFWorkbook myWorkBook = new HSSFWorkbook(new POIFSFileSystem(new FileInputStream(file)));
			HSSFSheet mySheet = myWorkBook.getSheetAt(0);
			Iterator<Row> iterator = mySheet.rowIterator();
			System.out.println(mySheet.getRow(1).getCell(0));
			while (iterator.hasNext()) {
				Row currentRow = (HSSFRow) iterator.next();
				if(currentRow.getRowNum() > 0) {
					Iterator<Cell> cellIterator = currentRow.iterator();
					dto = new SickTimeZipCodesDto();
					dto.setSickRuleId(sickRuleId);
					while (cellIterator.hasNext()) {
						Cell currentCell = cellIterator.next();
						if (currentCell.getCellType() == Cell.CELL_TYPE_NUMERIC) {
							System.out.println(currentCell.getNumericCellValue());
							if(currentCell.getColumnIndex() == 1) {
								dto.setZipCodeFrom(String.valueOf(currentCell.getNumericCellValue()));
							} else if(currentCell.getColumnIndex() == 2) {
								dto.setZipCodeTo(String.valueOf(currentCell.getNumericCellValue()));
							}
						} else if (currentCell.getCellType() == Cell.CELL_TYPE_STRING) {
							System.out.println(currentCell.getStringCellValue() );
						}
					}
					sickTimeZipCodesDtos.add(dto);
				}
			}
			sickTimeZipCodesService.bulkInsertZipCodes(sickTimeZipCodesDtos, sickRuleId);
		}  catch (Exception e) {
			e.printStackTrace();
		} 
	}
	public  static File multipartToFile(MultipartFile multipart, String fileName) throws IllegalStateException, IOException {
		System.out.println(System.getProperty("java.io.tmpdir"));
	    File convFile = File.createTempFile(System.getProperty("java.io.tmpdir")+"/"+fileName, "xls");
	    multipart.transferTo(convFile);
	    return convFile;
	}
	public File convert(MultipartFile file) throws IOException
	{    
		File convFile = new File(file.getOriginalFilename());
		convFile.createNewFile(); 
		FileOutputStream fos = new FileOutputStream(convFile); 
		fos.write(file.getBytes());
		fos.close(); 
		return convFile;
	}
}
