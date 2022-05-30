package com.capspay.utils;

import java.io.File;
import java.io.FileOutputStream;
import java.io.IOException;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.List;

import javax.servlet.http.HttpServletResponse;

import org.apache.commons.lang.StringUtils;
import org.apache.poi.hssf.usermodel.HSSFWorkbook;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.CellStyle;
import org.apache.poi.ss.usermodel.CreationHelper;
import org.apache.poi.ss.usermodel.Font;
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
							cell.setCellValue(new Integer(cellData.getColumnValue()));
						} else {
							cell.setCellValue(cellData.getColumnValue());
						}
						break;
	
					case LONG:
						if (StringUtils.isNotBlank(cellData.getColumnValue())) {
							cell.setCellValue(new Long(cellData.getColumnValue()));
						} else {
							cell.setCellValue(cellData.getColumnValue());
						}
						break;
					case DATE:
						cell.setCellStyle(dateStyle);
						break;
	
					case DECIMAL:
						if (StringUtils.isNotBlank(cellData.getColumnValue())) {
							cell.setCellValue(new Double(cellData.getColumnValue()));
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
		csDefaultFont.setBoldweight(Font.BOLDWEIGHT_NORMAL);
				
	    textStyle.setFont(csDefaultFont);
	    textStyle.setFillForegroundColor(IndexedColors.WHITE.getIndex());
	    textStyle.setFillPattern(CellStyle.SOLID_FOREGROUND);
	    textStyle.setBorderBottom(CellStyle.BORDER_THIN);
	    textStyle.setBorderLeft(CellStyle.BORDER_THIN);
	    textStyle.setBorderTop(CellStyle.BORDER_THIN);
	    textStyle.setBorderRight(CellStyle.BORDER_THIN);
		
		return textStyle;
	}


	private static CellStyle getDateCellStyle(Workbook wb, CreationHelper createHelper){
		CellStyle dateStyle = wb.createCellStyle();
		Font csDefaultFont = wb.createFont();
		csDefaultFont.setBoldweight(Font.BOLDWEIGHT_NORMAL);
				
	    dateStyle.setFont(csDefaultFont);
		dateStyle.setDataFormat(createHelper.createDataFormat().getFormat("yyyy-mm-dd"));
		dateStyle.setFillForegroundColor(IndexedColors.WHITE.getIndex());
	    dateStyle.setFillPattern(CellStyle.SOLID_FOREGROUND);
	    dateStyle.setBorderBottom(CellStyle.BORDER_THIN);
	    dateStyle.setBorderLeft(CellStyle.BORDER_THIN);
	    dateStyle.setBorderTop(CellStyle.BORDER_THIN);
	    dateStyle.setBorderRight(CellStyle.BORDER_THIN);
	    dateStyle.setAlignment(CellStyle.ALIGN_LEFT);
		
		return dateStyle;
	}

	private static CellStyle getRatePt4CellStyle(Workbook wb, CreationHelper createHelper){
		CellStyle rateStyle = wb.createCellStyle();
		Font csDefaultFont = wb.createFont();
		csDefaultFont.setBoldweight(Font.BOLDWEIGHT_NORMAL);
				
	    rateStyle.setFont(csDefaultFont);
		rateStyle.setDataFormat(createHelper.createDataFormat().getFormat("#0.0000"));
		rateStyle.setFillForegroundColor(IndexedColors.WHITE.getIndex());
	    rateStyle.setFillPattern(CellStyle.SOLID_FOREGROUND);
	    rateStyle.setBorderBottom(CellStyle.BORDER_THIN);
	    rateStyle.setBorderLeft(CellStyle.BORDER_THIN);
	    rateStyle.setBorderTop(CellStyle.BORDER_THIN);
	    rateStyle.setBorderRight(CellStyle.BORDER_THIN);

		return rateStyle;
	}

	private static CellStyle getRatePt6CellStyle(Workbook wb, CreationHelper createHelper){
		CellStyle rateStyle = wb.createCellStyle();
		Font csDefaultFont = wb.createFont();
		csDefaultFont.setBoldweight(Font.BOLDWEIGHT_NORMAL);
				
	    rateStyle.setFont(csDefaultFont);
		rateStyle.setDataFormat(createHelper.createDataFormat().getFormat("#0.000000"));
		rateStyle.setFillForegroundColor(IndexedColors.WHITE.getIndex());
	    rateStyle.setFillPattern(CellStyle.SOLID_FOREGROUND);
	    rateStyle.setBorderBottom(CellStyle.BORDER_THIN);
	    rateStyle.setBorderLeft(CellStyle.BORDER_THIN);
	    rateStyle.setBorderTop(CellStyle.BORDER_THIN);
	    rateStyle.setBorderRight(CellStyle.BORDER_THIN);

		return rateStyle;
	}

	private static CellStyle getIntCellStyle(Workbook wb, CreationHelper createHelper){
		CellStyle intStyle = wb.createCellStyle();
		Font csDefaultFont = wb.createFont();
		csDefaultFont.setBoldweight(Font.BOLDWEIGHT_NORMAL);
				
		intStyle.setDataFormat(createHelper.createDataFormat().getFormat("#0"));
		intStyle.setFont(csDefaultFont);
		intStyle.setFillForegroundColor(IndexedColors.WHITE.getIndex());
		intStyle.setFillPattern(CellStyle.SOLID_FOREGROUND);
		intStyle.setWrapText(true);
		intStyle.setBorderBottom(CellStyle.BORDER_THIN);
		intStyle.setBorderLeft(CellStyle.BORDER_THIN);
		intStyle.setBorderTop(CellStyle.BORDER_THIN);
		intStyle.setBorderRight(CellStyle.BORDER_THIN);
				
		intStyle.setDataFormat(createHelper.createDataFormat().getFormat("#0"));

		return intStyle;
	}

	private static CellStyle getIdCellStyle(Workbook wb, CreationHelper createHelper){
		CellStyle idStyle = wb.createCellStyle();
		Font csIdFont = wb.createFont();
		csIdFont.setBoldweight(Font.BOLDWEIGHT_BOLD);
				
		idStyle.setDataFormat(createHelper.createDataFormat().getFormat("#0"));
		idStyle.setFont(csIdFont);
		idStyle.setFillForegroundColor(IndexedColors.PALE_BLUE.getIndex());
		idStyle.setFillPattern(CellStyle.SOLID_FOREGROUND);
		idStyle.setAlignment(CellStyle.ALIGN_CENTER);
		idStyle.setWrapText(true);
		idStyle.setBorderBottom(CellStyle.BORDER_THIN);
		idStyle.setBorderLeft(CellStyle.BORDER_THIN);
		idStyle.setBorderTop(CellStyle.BORDER_THIN);
		idStyle.setBorderRight(CellStyle.BORDER_THIN);
		
		return idStyle;
	}

	private static CellStyle getTitleCellStyle(Workbook wb, CreationHelper createHelper){
		CellStyle titleStyle = wb.createCellStyle();
		Font csTitleFont = wb.createFont();
		csTitleFont.setBoldweight(Font.BOLDWEIGHT_BOLD);
				
		titleStyle.setFont(csTitleFont);
		titleStyle.setFillForegroundColor(IndexedColors.PALE_BLUE.getIndex());
		titleStyle.setFillPattern(CellStyle.SOLID_FOREGROUND);
		titleStyle.setAlignment(CellStyle.ALIGN_CENTER);
		titleStyle.setWrapText(true);
		titleStyle.setBorderBottom(CellStyle.BORDER_THIN);
		titleStyle.setBorderLeft(CellStyle.BORDER_THIN);
		titleStyle.setBorderTop(CellStyle.BORDER_THIN);
		titleStyle.setBorderRight(CellStyle.BORDER_THIN);
		
		return titleStyle;
	}

	private static CellStyle getKeyCellStyle(Workbook wb, CreationHelper createHelper){
		CellStyle keyStyle = wb.createCellStyle();

		keyStyle.setFillForegroundColor(IndexedColors.LIGHT_TURQUOISE.getIndex());
		keyStyle.setFillPattern(CellStyle.SOLID_FOREGROUND);
		keyStyle.setLocked(true);
		keyStyle.setBorderBottom(CellStyle.BORDER_THIN);
		keyStyle.setBorderLeft(CellStyle.BORDER_THIN);
		keyStyle.setBorderTop(CellStyle.BORDER_THIN);
		keyStyle.setBorderRight(CellStyle.BORDER_THIN);
		
		return keyStyle;
	}
}
