/**
 * 
 */
package com.capspay.quartz.schedule;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

import java.io.BufferedReader;
import java.io.File;
import java.io.FileNotFoundException;
import java.io.FileOutputStream;
import java.io.FileReader;
import java.io.FileWriter;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.ResourceBundle;

import org.apache.poi.openxml4j.exceptions.InvalidFormatException;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.xssf.usermodel.XSSFSheet;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;

import com.capspay.dao.eor.InvoiceDao;
import com.capspay.dto.eor.FundsReceiveDto;
import com.capspay.dto.gtn.FileAttachmentDto;
import com.capspay.service.eor.InvoiceService;
import com.capspay.utils.DateUtil;
import com.capspay.utils.EmailService;

/**
 * @author ktonduru
 *
 */
@Component("automateFundsReceivedInvoicesService")
public class AutomateFundsReceivedInvoicesService {
	private static final Logger logger = LoggerFactory.getLogger(AutomateFundsReceivedInvoicesService.class);

	@Autowired
	Environment environment;

	@Autowired
	InvoiceDao invoiceDao; 

	@Autowired
	EmailService emailService;

	@Autowired
	InvoiceService invoiceService;


	public String processFundsReceivedInvoicesAutomation() {
		try {
			String scheduleStatus = environment.getProperty("AUTO_FUNDS_REC_INV_JOB");
			logger.info("Entry into processFundsReceivedInvoicesAutomation  scheduleStatus : " + scheduleStatus);
			if(scheduleStatus != null && scheduleStatus.equals("true")) {
				logger.info("Started process for processFundsReceivedInvoicesAutomation " + new Date().toString());
				final File folder = new File("/mnt/capswin/fundsReceivedInvoices");
				List<String> csvFiles = listCSVFilesForFolder(folder);
				List<String> xlsxFiles = listXLSXFilesForFolder(folder);
				for(String file: csvFiles) {
					List<FundsReceiveDto> arInvoiceList = readCSVData(new File("/mnt/capswin/fundsReceivedInvoices"+"/"+file));
					if(!arInvoiceList.isEmpty()) {
						List<FundsReceiveDto> unMatchedList = processData(arInvoiceList);
						if(!unMatchedList.isEmpty()) {
							String filename = "arInvoiceUnmatchedList"+"_"+DateUtil.getCurrentDateByFormat("yyyy_MM_dd_hh_mm_ss")+".csv" ;
							FileWriter csvWriter = new FileWriter("/mnt/capswin/fundsReceivedInvoices/unprocessed"+"/"+filename);
							csvWriter.append("InvoiceNumber");
							csvWriter.append(",");
							csvWriter.append("Amount");
							csvWriter.append("\n");
							for (FundsReceiveDto rowData : unMatchedList) {
								csvWriter.append(rowData.getInvoiceNumber()+","+rowData.getAmount());
								csvWriter.append("\n");
							}
							csvWriter.flush();
							csvWriter.close();
							logger.info("UnProcessedCSVFile : " + filename);
							sendMailUnprocessedFile(filename);
							Files.move(Paths.get("/mnt/capswin/fundsReceivedInvoices"+"/"+file), Paths.get("/mnt/capswin/fundsReceivedInvoices/processed"+"/"+file));
						}
					}
				}
				for(String file: xlsxFiles) {				
					List<FundsReceiveDto> arInvoiceList = readXLSXData(new File("/mnt/capswin/fundsReceivedInvoices"+"/"+file));
					if(!arInvoiceList.isEmpty()) {
						List<FundsReceiveDto> unMatchedList = processData(arInvoiceList);
						if(!unMatchedList.isEmpty()) {
							String filename = "fundsReceiveUnmatchedList"+"_"+DateUtil.getCurrentDateByFormat("yyyy_MM_dd_hh_mm_ss")+".xlsx" ;
							XSSFWorkbook workbook = new XSSFWorkbook();
							XSSFSheet sheet = workbook.createSheet("fundsReceiveUnmatchedList");
							int rowCount = 0;
							Row header = sheet.createRow(0);
							header.createCell(0).setCellValue("InvoiceNumber");
							header.createCell(1).setCellValue("Amount");
							for (FundsReceiveDto rowData : unMatchedList) {
								Row dataRow = sheet.createRow(++rowCount);
								dataRow.createCell(0).setCellValue(rowData.getInvoiceNumber());
								dataRow.createCell(1).setCellValue(rowData.getAmount());
							}
							FileOutputStream out = new FileOutputStream(
									new File("/mnt/capswin/fundsReceivedInvoices/unprocessed"+"/"+filename));
							workbook.write(out);
							workbook.close();
							logger.info("UnProcessedXLSXFile : " + filename);
							sendMailUnprocessedFile(filename);
							Files.move(Paths.get("/mnt/capswin/fundsReceivedInvoices"+"/"+file), Paths.get("/mnt/capswin/fundsReceivedInvoices/processed"+"/"+file));
						}
					}
				}
			}

		} catch (Exception e) {
			logger.error("Error occurred processFundsReceivedInvoicesAutomation");
			e.printStackTrace();
		}
		return null;
	}

	private void sendMailUnprocessedFile(String filename) {
		FileAttachmentDto fileAttachDto = new FileAttachmentDto();
		fileAttachDto.setFileName(filename);
		fileAttachDto.setFile(new File("/mnt/capswin/fundsReceivedInvoices/unprocessed"+"/"+filename));
		List<FileAttachmentDto> fileAttachList = new ArrayList<FileAttachmentDto>();
		fileAttachList.add(fileAttachDto);
		String subject = EMPTY_STRING;
		String toAddresses = EMPTY_STRING;
		StringBuilder message = new StringBuilder();
		message.append("Hi,\n\n"
				).append("Please Find the Unprocessed invoice List.\n\n");
		ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
		String environmentName = resource.getString("serverEnvironment");
		if(environmentName != null && (!"PROD".equals(environmentName))){
			subject = "Auto Funds Receive: Unprocessed Invoices  in "+environmentName;
			toAddresses = environment.getProperty("NON_PROD_EMAILS");
		}
		else {
			subject = "Auto Funds Receive: Unprocessed Invoices ";
			toAddresses = environment.getProperty("AUTO_FUNDS_REC_INV_EMAIL");
		}

		message.append( "Thank You \n"
				).append( "Your CAPS Team  " );
		emailService.sendEmailWithAttachments(toAddresses, null, subject, message.toString(), fileAttachList);
	}

	private List<FundsReceiveDto> processData(List<FundsReceiveDto> arInvoiceList) {
		List<Long> achInvoiceList = new ArrayList<Long>();
		List<FundsReceiveDto> unMatchedList = new ArrayList<FundsReceiveDto>();
		for (FundsReceiveDto l : arInvoiceList) {
			achInvoiceList.add(Long.parseLong(l.getInvoiceNumber()));
		}
		if(!achInvoiceList.isEmpty()) {
			List<FundsReceiveDto> invoiceAmounts = invoiceDao.getInvoiceAmounts(achInvoiceList);

			List<FundsReceiveDto> matchedList = new ArrayList<FundsReceiveDto>();
			for (FundsReceiveDto invoiceAmountsdata : invoiceAmounts) {
				for (FundsReceiveDto arInvoiceListdata : arInvoiceList) {
					if (arInvoiceListdata.getInvoiceNumber().equals(invoiceAmountsdata.getInvoiceNumber())
							&& arInvoiceListdata.getAmount().equals(invoiceAmountsdata.getAmount())) {
						matchedList.add(invoiceAmountsdata);
					}else {
						unMatchedList.add(arInvoiceListdata);
					}
				}
			}
			logger.info("matchedList : " + matchedList);
			List<Long> achMatchedInvoiceList = new ArrayList<Long>();
			if(!matchedList.isEmpty()) {
				for (FundsReceiveDto l : matchedList) {
					achMatchedInvoiceList.add(Long.parseLong(l.getInvoiceNumber()));
				}	
				invoiceDao.updateFundsReceivedInvoices(achMatchedInvoiceList);
				for (FundsReceiveDto frd : matchedList) {
					invoiceService.sendFundRecMail(frd.getInvoiceGroupId());
				}	
			}
			logger.info("unMatchedList : " + unMatchedList);
		}
		return unMatchedList;
	}

	private static List<FundsReceiveDto> readCSVData(File file) throws IOException { 
		List<FundsReceiveDto> list = new ArrayList<FundsReceiveDto>();
		try(BufferedReader br = new BufferedReader(new FileReader(file))) {
			String line = "";
			int count = 0;
			while ((line = br.readLine()) != null) {
				if(count !=0) {
					String[] data = line.split(",");
					FundsReceiveDto invoiceNumberCsvDto = new FundsReceiveDto();
					invoiceNumberCsvDto.setInvoiceNumber(data[0]);
					invoiceNumberCsvDto.setAmount(data[1]);
					list.add(invoiceNumberCsvDto);
				}
				count++;
			}
		} catch (FileNotFoundException e) {
			e.printStackTrace();
		}
		return list;
	}

	private static List<FundsReceiveDto> readXLSXData(File file) throws IOException { 
		List<FundsReceiveDto> list = new ArrayList<FundsReceiveDto>();
		try {
			XSSFWorkbook workbook = new XSSFWorkbook(file);
			XSSFSheet sheet = workbook.getSheetAt(1);
			for(int i=sheet.getFirstRowNum()+3;i<=sheet.getLastRowNum();i++){
				FundsReceiveDto frd = new FundsReceiveDto();
				Row row=sheet.getRow(i);
				if(row != null) {
					if(row.getCell(2) != null && row.getCell(2).getNumericCellValue() > 0 && row.getCell(3) != null && row.getCell(3).getNumericCellValue() > 0) {
						int invNumber = (int)row.getCell(3).getNumericCellValue();
						frd.setInvoiceNumber(String.valueOf(invNumber));
						frd.setAmount(Double.toString(row.getCell(2).getNumericCellValue()));
						list.add(frd);
					}
				}
			}
			workbook.close();
		} catch (InvalidFormatException e) {
			e.printStackTrace();
		}

		return list;
	}

	public static List<String> listCSVFilesForFolder(final File folder) {
		List<String> fileList = new ArrayList<String>();
		logger.info("Entry into CSVFilesRead block  : " + folder);
		for (final File fileEntry : folder.listFiles()) {
			if(fileEntry.getName().endsWith("csv")){
				fileList.add(fileEntry.getName());
			}
		}
		logger.info("CSV Files List  : " + fileList);
		return fileList;
	}
	public static List<String> listXLSXFilesForFolder(final File folder) {
		List<String> fileList = new ArrayList<String>();
		logger.info("Entry into XLSXFilesRead block  : " + folder);
		for (final File fileEntry : folder.listFiles()) {
			if(fileEntry.getName().endsWith("xlsx")){
				fileList.add(fileEntry.getName());
			}
		}
		logger.info("XLSX Files List  : " + fileList);
		return fileList;
	}

}
