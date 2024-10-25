package com.capspay.controller.projects;

import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.util.ArrayList;
import java.util.List;

import javax.servlet.http.HttpServletResponse;

import org.apache.commons.io.IOUtils;
import org.apache.poi.hssf.usermodel.HSSFCell;
import org.apache.poi.hssf.usermodel.HSSFCellStyle;
import org.apache.poi.hssf.usermodel.HSSFFont;
import org.apache.poi.hssf.usermodel.HSSFRow;
import org.apache.poi.hssf.usermodel.HSSFSheet;
import org.apache.poi.hssf.usermodel.HSSFWorkbook;
import org.apache.poi.hssf.util.HSSFColor;
import org.apache.poi.ss.usermodel.CellStyle;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.projects.ProjectAccruedDto;
import com.capspay.service.projects.ProjectAccruedService;
import com.capspay.utils.DateUtil;
import com.capspay.utils.ResponseList;

@RestController
public class ProjectAccruedController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(ProjectAccruedController.class);

	@Autowired
	ProjectAccruedService projectAccruedService;
	
	@Autowired
	Environment environment;

	@RequestMapping(value = "/projectAccruedController/getProjectAccruedList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	ResponseList<ProjectAccruedDto> getProjectProjectAccruedList(Integer projectId, String startOfWeekFrom, String startOfWeekTo, Integer fringeTypeId, String showPendingBatches, String filter, String sortColumn, String sortDirection, Integer startIndex, Integer pageSize) throws Exception {
		logger.info("ProjectAccruedController -> getProjectProjectAccruedList");
		startOfWeekFrom = escapeHtml(startOfWeekFrom);
		startOfWeekTo = escapeHtml(startOfWeekTo);
		showPendingBatches = escapeHtml(showPendingBatches);
		filter = escapeHtml(filter);
		sortColumn = escapeHtml(sortColumn);
		sortDirection = escapeHtml(sortDirection);
		List<ProjectAccruedDto> ProjectAccruedDtoList = new ArrayList<ProjectAccruedDto>();
		ProjectAccruedDtoList = projectAccruedService.getProjectProjectAccruedList(projectId, startOfWeekFrom, startOfWeekTo, fringeTypeId, showPendingBatches, filter, sortColumn, sortDirection, startIndex, pageSize);
		ProjectAccruedDto ProjectAccruedDto = new ProjectAccruedDto();
		ProjectAccruedDto = ProjectAccruedDtoList.get(ProjectAccruedDtoList.size() - 1);
		ProjectAccruedDtoList.remove(ProjectAccruedDtoList.size() - 1);
		ResponseList<ProjectAccruedDto> response = new ResponseList<ProjectAccruedDto>(ProjectAccruedDtoList, ProjectAccruedDto.getTotal(), ProjectAccruedDto, true);
		return response;
	}
 
	@RequestMapping(value = "/projectAccruedController/payoutBatch", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Integer payOutBatch(Integer batchId, Integer userId, Integer projectId, String fromDate, String toDate, Integer fringeTypeId) throws Exception {
		logger.info("ProjectAccruedController -> payOutBatch");
		fromDate = escapeHtml(fromDate);
		toDate = escapeHtml(toDate);
		return projectAccruedService.payOutBatch(batchId, userId, projectId, fromDate, toDate, fringeTypeId);
	}
	
	
	@RequestMapping(value = "/projectAccruedController/exportProjectAccruedData", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody
	void exportCostCodeDetails(Integer projectId,
			String startOfWeekFrom, 
			String startOfWeekTo,
			Integer fringeTypeId, 
			String showPendingBatches,
			HttpServletResponse response ) throws Exception {
		logger.info("ProjectAccruedController -> exportCostCodeDetails");
		List<ProjectAccruedDto> ProjectAccruedDtoList = new ArrayList<ProjectAccruedDto>();
		InputStream inputStream = null;
		try {
			String filename = "ProjectAccruedDetails"+"_"+DateUtil.getCurrentDateByFormat("yyyy_MM_dd_hh_mm_ss")+".xls" ;

			HSSFWorkbook workbook = new HSSFWorkbook();
			HSSFSheet sheet = workbook.createSheet("ProjectAccrued");  
			HSSFRow rowhead = sheet.createRow((short)0);
			rowhead.createCell(0).setCellValue("ProjectId");
			rowhead.createCell(1).setCellValue("Pay Type Code");
			rowhead.createCell(2).setCellValue("Name");
			rowhead.createCell(3).setCellValue("SSN");
			rowhead.createCell(4).setCellValue("Fringe Type");
			rowhead.createCell(5).setCellValue("Batch");
			rowhead.createCell(6).setCellValue("From");
			rowhead.createCell(7).setCellValue("To");
			rowhead.createCell(8).setCellValue("Amount");
			rowhead.createCell(9).setCellValue("HNW");
			rowhead.createCell(10).setCellValue("Payout Balance");

			//Create a new font and alter it.
			HSSFFont font = workbook.createFont();
			font.setFontHeightInPoints((short) 30);
			font.setFontName("IMPACT");
			font.setColor(HSSFColor.HSSFColorPredefined.BRIGHT_GREEN.getIndex());

			//Set font into style
			HSSFCellStyle style = workbook.createCellStyle();
			//style.setFont(font);style.setBorderBottom((short)5);

			rowhead.setRowStyle(style);
			Integer startIndex=0;
			Integer pageSize=100;
			String sortColumn="employeeName";
			String sortDirection="asc";
			String filter = null;



			ProjectAccruedDtoList = projectAccruedService.getProjectProjectAccruedList(projectId, startOfWeekFrom, startOfWeekTo, fringeTypeId, showPendingBatches, filter, sortColumn, sortDirection, startIndex, pageSize);


			CellStyle cellstyle = workbook.createCellStyle();
			cellstyle.setDataFormat(workbook.createDataFormat().getFormat("0.00"));
			logger.info("ProjectAccruedDtoList    :    " + ProjectAccruedDtoList.size());
			for(int i=0; i < ProjectAccruedDtoList.size() - 1; i++) {
				HSSFRow rowObj = sheet.createRow((short)(i+1));
				rowObj.createCell(0).setCellValue(ProjectAccruedDtoList.get(i).getProjectId());
				rowObj.createCell(1).setCellValue(ProjectAccruedDtoList.get(i).getPayTypeCode());
				rowObj.createCell(2).setCellValue(ProjectAccruedDtoList.get(i).getEmployeeName());
				rowObj.createCell(3).setCellValue(ProjectAccruedDtoList.get(i).getSsn());
				rowObj.createCell(4).setCellValue(ProjectAccruedDtoList.get(i).getFringeType());
				rowObj.createCell(5).setCellValue(ProjectAccruedDtoList.get(i).getBatchNumber());
				rowObj.createCell(6).setCellValue(ProjectAccruedDtoList.get(i).getFromDate());
				rowObj.createCell(7).setCellValue(ProjectAccruedDtoList.get(i).getToDate());
				HSSFCell  cellAccount = rowObj.createCell(8);
				if(ProjectAccruedDtoList.get(i).getAmount() != null 
						&& !ProjectAccruedDtoList.get(i).getAmount().isEmpty()) {
					cellAccount.setCellValue(Double.parseDouble(ProjectAccruedDtoList.get(i).getAmount()));
				} else {
					cellAccount.setCellValue(0.0F);
				}
				cellAccount.setCellStyle(cellstyle);

				HSSFCell  cellHnw = rowObj.createCell(9);
				if(ProjectAccruedDtoList.get(i).getPaidHnw() != null 
						&& !ProjectAccruedDtoList.get(i).getPaidHnw().isEmpty() ) {
					cellHnw.setCellValue(Double.parseDouble(ProjectAccruedDtoList.get(i).getPaidHnw()));
				} else {
					cellHnw.setCellValue(0.0F);
				}
				cellHnw.setCellStyle(cellstyle);

				HSSFCell  cellPayoutBalance = rowObj.createCell(10);
				if(ProjectAccruedDtoList.get(i).getPayoutBalance() != null 
						&& !ProjectAccruedDtoList.get(i).getPayoutBalance().isEmpty()) {
					cellPayoutBalance.setCellValue(Double.parseDouble(ProjectAccruedDtoList.get(i).getPayoutBalance()));
				} else {
					cellPayoutBalance.setCellValue(0.0F);
				}
				cellPayoutBalance.setCellStyle(cellstyle);
			}

			String filePath = environment.getProperty("FILESERVER_TMPPATH");

			File excelFile = new File(filePath, filename);
			FileOutputStream out=null;
			//Write the workbook in file system
			try {
				if (!excelFile.isDirectory()) {
					if (!excelFile.exists()) {
						out = new FileOutputStream(excelFile);
						workbook.write(out);
					}
				}
			} catch (Exception e) {
				logger.debug("File does not exist");
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			}
			finally {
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
			workbook.close();
		} catch ( Exception ex ) {
			logger.error("Exception in Class : "+ex.getStackTrace()[1].getClassName()+" and Method : "+ex.getStackTrace()[1].getMethodName()+" : "+ex.getMessage());
			throw ex;
		}finally {
			if(inputStream != null) {
				inputStream.close();
			}
		}
	}

 
	public void setProjectAccruedService(ProjectAccruedService projectAccruedService) {
		this.projectAccruedService = projectAccruedService;
	}


}
