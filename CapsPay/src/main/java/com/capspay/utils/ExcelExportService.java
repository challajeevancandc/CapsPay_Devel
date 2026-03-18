package com.capspay.utils;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.util.List;

import javax.servlet.http.HttpServletResponse;

import org.apache.commons.lang3.StringUtils;
import org.apache.poi.hssf.usermodel.HSSFWorkbook;
import org.apache.poi.ss.usermodel.BorderStyle;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.CellStyle;
import org.apache.poi.ss.usermodel.CreationHelper;
import org.apache.poi.ss.usermodel.FillPatternType;
import org.apache.poi.ss.usermodel.Font;
import org.apache.poi.ss.usermodel.HorizontalAlignment;
import org.apache.poi.ss.usermodel.IndexedColors;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.PropertySource;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;

import com.capspay.utils.reports.ExcelColumnData;
import com.capspay.utils.reports.ExcelColumnHeader;
import com.capspay.utils.reports.ExcelRowData;
import com.crystaldecisions.sdk.occa.report.definition.Alignment;

@Service(value = "excelExportService")
@PropertySource("file:///var/capspay/login.properties")
public class ExcelExportService {

	private static final Logger logger = LoggerFactory.getLogger(ExcelExportService.class);
	
	@Autowired
	Environment environment;
	
	public File exportToExcel(String fileName, String sheetName, List<ExcelColumnHeader> columnHeaderList,
			List<ExcelRowData> rowList, int freezedColumnCount, HttpServletResponse response) throws IOException {
		
		Workbook wb = new HSSFWorkbook();
		CreationHelper createHelper = wb.getCreationHelper();
		Sheet sheet = wb.createSheet(sheetName);
		
		fileName = fileName + "_" + DateUtil.getCurrentDateByFormat("yyyy_MM_dd_hh_mm_ss") + ".xls";
		logger.info("Generating XLS sheet for file name " + fileName);
		CellStyle columnHeaderStyle = getTitleCellStyle(wb,createHelper);
		CellStyle keyCellStyle = getKeyCellStyle(wb, createHelper);
		CellStyle rateStyle = getRatePt6CellStyle(wb,createHelper);
		CellStyle textStyle = getTextCellStyle(wb,createHelper);
		CellStyle dateStyle = getDateCellStyle(wb,createHelper);
		
		int rowCnt = 0;
		Row csRow = sheet.createRow(rowCnt++);
		int columnCount = 0;
		Cell cell = null;
		for (ExcelColumnHeader columnHeader : columnHeaderList) {
			cell = csRow.createCell(columnCount);
			cell.setCellValue(columnHeader.getHeaderName());
			cell.setCellStyle(columnHeaderStyle);
			sheet.setColumnHidden(columnCount, columnHeader.getIsHidden() == 1);
			sheet.autoSizeColumn(columnCount);
			columnCount++;
		}
		
	
		
		for (ExcelRowData row : rowList) {
			csRow = sheet.createRow(rowCnt++);
			columnCount = 0;
			for (ExcelColumnData cellData : row.getExcelColumnDataList()) {
				 cell = csRow.createCell(columnCount++);
				 
				// Set style
				switch (cellData.getStyleType()) {
					case lOCKED:
						 cell.setCellStyle(keyCellStyle);
						 break;
					case DATE:
						 cell.setCellStyle(dateStyle);
						 break;
					case DECIMAL:
						 cell.setCellStyle(rateStyle);
						 break;
					default:
						 cell.setCellStyle(textStyle);
						 break;
				}
				 
				// set data
				switch (cellData.getDataType()) {
					case INTEGER:
						if (StringUtils.isNotBlank(cellData.getColumnValue())) {
							cell.setCellValue(Integer.valueOf(cellData.getColumnValue()));
						} else {
							cell.setCellValue(cellData.getColumnValue());
						}
						break;
	
					case LONG:
						if (StringUtils.isNotBlank(cellData.getColumnValue())) {
							cell.setCellValue(Long.valueOf(cellData.getColumnValue()));
						} else {
							cell.setCellValue(cellData.getColumnValue());
						}
						break;
					case STRING:
						if (StringUtils.isNotBlank(cellData.getColumnValue())) {
							cell.setCellValue(Long.valueOf(cellData.getColumnValue()));
						} else {
							cell.setCellValue(cellData.getColumnValue());
						}
						break;
					case DATE:
						cell.setCellStyle(dateStyle);
						break;
	
					case DECIMAL:
						if (StringUtils.isNotBlank(cellData.getColumnValue())) {
							cell.setCellValue(Double.valueOf(cellData.getColumnValue()));
						} else {
							cell.setCellValue(cellData.getColumnValue());
						}
						break;
					default:
						cell.setCellValue(cellData.getColumnValue());
						break;
				}
			}
		}
		
		sheet.createFreezePane(freezedColumnCount, 1); // Always header freezed
		
		String filePath = environment.getProperty("FILESERVER_TMPPATH");
		File excelFile = new File(filePath, fileName);
		 //Write the workbook in file system
        FileOutputStream out = new FileOutputStream(excelFile.getCanonicalPath());
        wb.write(out);
        out.close();
        logger.info("File is generating successfully in folder " + filePath);
        
        response.setContentType("application/xls");
		response.setHeader("Content-Disposition",  "attachment; filename=\"" + fileName);
		
		return excelFile;
	}
	
	private static CellStyle getTextCellStyle(Workbook wb, CreationHelper createHelper){
		CellStyle textStyle = wb.createCellStyle();
		Font csDefaultFont = wb.createFont();
		csDefaultFont.setBold(false);
				
	    textStyle.setFont(csDefaultFont);
	    textStyle.setFillForegroundColor(IndexedColors.WHITE.getIndex());
	    textStyle.setFillPattern(FillPatternType.SOLID_FOREGROUND);
	    textStyle.setBorderBottom(BorderStyle.THIN);
	    textStyle.setBorderLeft(BorderStyle.THIN);
	    textStyle.setBorderTop(BorderStyle.THIN);
	    textStyle.setBorderRight(BorderStyle.THIN);
		
		return textStyle;
	}


	private static CellStyle getDateCellStyle(Workbook wb, CreationHelper createHelper){
		CellStyle dateStyle = wb.createCellStyle();
		Font csDefaultFont = wb.createFont();
		csDefaultFont.setBold(false);
				
	    dateStyle.setFont(csDefaultFont);
		dateStyle.setDataFormat(createHelper.createDataFormat().getFormat("yyyy-mm-dd"));
		dateStyle.setFillForegroundColor(IndexedColors.WHITE.getIndex());
	    dateStyle.setFillPattern(FillPatternType.SOLID_FOREGROUND);
	    dateStyle.setBorderBottom(BorderStyle.THIN);
	    dateStyle.setBorderLeft(BorderStyle.THIN);
	    dateStyle.setBorderTop(BorderStyle.THIN);
	    dateStyle.setBorderRight(BorderStyle.THIN);
	    dateStyle.setAlignment(HorizontalAlignment.LEFT);
		
		return dateStyle;
	}

	private static CellStyle getRatePt4CellStyle(Workbook wb, CreationHelper createHelper){
		CellStyle rateStyle = wb.createCellStyle();
		Font csDefaultFont = wb.createFont();
		csDefaultFont.setBold(false);
				
	    rateStyle.setFont(csDefaultFont);
		rateStyle.setDataFormat(createHelper.createDataFormat().getFormat("#0.0000"));
		rateStyle.setFillForegroundColor(IndexedColors.WHITE.getIndex());
	    rateStyle.setFillPattern(FillPatternType.SOLID_FOREGROUND);
	    rateStyle.setBorderBottom(BorderStyle.THIN);
	    rateStyle.setBorderLeft(BorderStyle.THIN);
	    rateStyle.setBorderTop(BorderStyle.THIN);
	    rateStyle.setBorderRight(BorderStyle.THIN);

		return rateStyle;
	}

	private static CellStyle getRatePt6CellStyle(Workbook wb, CreationHelper createHelper){
		CellStyle rateStyle = wb.createCellStyle();
		Font csDefaultFont = wb.createFont();
		csDefaultFont.setBold(false);
				
	    rateStyle.setFont(csDefaultFont);
		rateStyle.setDataFormat(createHelper.createDataFormat().getFormat("#0.000000"));
		rateStyle.setFillForegroundColor(IndexedColors.WHITE.getIndex());
	    rateStyle.setFillPattern(FillPatternType.SOLID_FOREGROUND);
	    rateStyle.setBorderBottom(BorderStyle.THIN);
	    rateStyle.setBorderLeft(BorderStyle.THIN);
	    rateStyle.setBorderTop(BorderStyle.THIN);
	    rateStyle.setBorderRight(BorderStyle.THIN);

		return rateStyle;
	}

	private static CellStyle getIntCellStyle(Workbook wb, CreationHelper createHelper){
		CellStyle intStyle = wb.createCellStyle();
		Font csDefaultFont = wb.createFont();
		csDefaultFont.setBold(false);
				
		intStyle.setDataFormat(createHelper.createDataFormat().getFormat("#0"));
		intStyle.setFont(csDefaultFont);
		intStyle.setFillForegroundColor(IndexedColors.WHITE.getIndex());
		intStyle.setFillPattern(FillPatternType.SOLID_FOREGROUND);
		intStyle.setWrapText(true);
		intStyle.setBorderBottom(BorderStyle.THIN);
		intStyle.setBorderLeft(BorderStyle.THIN);
		intStyle.setBorderTop(BorderStyle.THIN);
		intStyle.setBorderRight(BorderStyle.THIN);
				
		intStyle.setDataFormat(createHelper.createDataFormat().getFormat("#0"));

		return intStyle;
	}

	private static CellStyle getIdCellStyle(Workbook wb, CreationHelper createHelper){
		CellStyle idStyle = wb.createCellStyle();
		Font csIdFont = wb.createFont();
		csIdFont.setBold(true);
				
		idStyle.setDataFormat(createHelper.createDataFormat().getFormat("#0"));
		idStyle.setFont(csIdFont);
		idStyle.setFillForegroundColor(IndexedColors.PALE_BLUE.getIndex());
		idStyle.setFillPattern(FillPatternType.SOLID_FOREGROUND);
		idStyle.setAlignment(HorizontalAlignment.CENTER);
		idStyle.setWrapText(true);
		idStyle.setBorderBottom(BorderStyle.THIN);
		idStyle.setBorderLeft(BorderStyle.THIN);
		idStyle.setBorderTop(BorderStyle.THIN);
		idStyle.setBorderRight(BorderStyle.THIN);
		
		return idStyle;
	}

	private static CellStyle getTitleCellStyle(Workbook wb, CreationHelper createHelper){
		CellStyle titleStyle = wb.createCellStyle();
		Font csTitleFont = wb.createFont();
		csTitleFont.setBold(true);;
				
		titleStyle.setFont(csTitleFont);
		titleStyle.setFillForegroundColor(IndexedColors.PALE_BLUE.getIndex());
		titleStyle.setFillPattern(FillPatternType.SOLID_FOREGROUND);
		titleStyle.setAlignment(HorizontalAlignment.CENTER);
		titleStyle.setWrapText(true);
		titleStyle.setBorderBottom(BorderStyle.THIN);
		titleStyle.setBorderLeft(BorderStyle.THIN);
		titleStyle.setBorderTop(BorderStyle.THIN);
		titleStyle.setBorderRight(BorderStyle.THIN);
		
		return titleStyle;
	}

	private static CellStyle getKeyCellStyle(Workbook wb, CreationHelper createHelper){
		CellStyle keyStyle = wb.createCellStyle();

		keyStyle.setFillForegroundColor(IndexedColors.LIGHT_TURQUOISE.getIndex());
		keyStyle.setFillPattern(FillPatternType.SOLID_FOREGROUND);
		keyStyle.setLocked(true);
		keyStyle.setBorderBottom(BorderStyle.THIN);
		keyStyle.setBorderLeft(BorderStyle.THIN);
		keyStyle.setBorderTop(BorderStyle.THIN);
		keyStyle.setBorderRight(BorderStyle.THIN);
		
		return keyStyle;
	}
}
