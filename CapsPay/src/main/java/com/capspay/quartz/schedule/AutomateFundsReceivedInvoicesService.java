/**
 * 
 */
package com.capspay.quartz.schedule;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

import java.io.File;
import java.io.FileOutputStream;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Date;
import java.util.List;
import java.util.ResourceBundle;

import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.xssf.usermodel.XSSFSheet;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.annotation.Lazy;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;

import com.capspay.dao.eor.EorDao;
import com.capspay.dao.eor.InvoiceDao;
import com.capspay.dao.eor.PreInvoiceAuditDao;
import com.capspay.dto.eor.FundsReceiveDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.gtn.FileAttachmentDto;
import com.capspay.dto.gtn.PrintJobDto;
import com.capspay.model.system.ScheduleErrorLog;
import com.capspay.queue.CommonProducer;
import com.capspay.queue.Priority;
import com.capspay.service.eor.InvoiceService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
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
	
	@Autowired
	SubmitReportService submitReportService;

	@Autowired
	EorDao eorDao;
	
	@Autowired
	@Lazy
	@Qualifier("snsSendMessage")
	CommonProducer gtnProducer;
	
	@Autowired
	PreInvoiceAuditDao preInvoiceAuditDao;

	public String processFundsReceivedInvoicesAutomation() {
		XSSFWorkbook workbook = null;
		try {
			int isCheckIntervalEnabled = 0;
			String scheduleStatus = environment.getProperty("AUTO_FUNDS_REC_INV_JOB");
			String capsPayScheduler = environment.getProperty("CAPSPAY_SCHEDULER");
			String interval = new SimpleDateFormat("HH:mm").format(Calendar.getInstance().getTime());
			logger.info("Entry into Automate Funds Receive Invoices process  scheduleStatus : " + scheduleStatus);
			if(scheduleStatus != null && scheduleStatus.equals("true")) {
				String scheduleJob = ScheduleErrorLog.AUTO_FUNDS_REC_INV_SCHEDULE_JOB;
				isCheckIntervalEnabled = eorDao.fetchScheduleJobIntervalDetails(interval,scheduleJob);
				if (isCheckIntervalEnabled == 0) {
					logger.info("Auto Funds Receive Job Schedule is not enabled for the Interval : " + interval);
				}
			}
			if(isCheckIntervalEnabled == 1) {
				SimpleDateFormat format = new SimpleDateFormat("yyyy-MM-dd hh:mm:ss aa");
				Date date = new Date();
				logger.info("Started process for Automate Funds Receive Invoices " + format.format(date));
				logger.info("Started Fetching Matched/UnMatched List from the Database " + format.format(date));
				List<FundsReceiveDto> invoiceList = invoiceDao.processFundsReceiveInvoiceList(new Date(),Long.valueOf(capsPayScheduler));
				logger.info("Completed Fetching Matched/UnMatched List from the Database " + format.format(date));
				List<FundsReceiveDto> matchedList = new ArrayList<FundsReceiveDto>();
				List<FundsReceiveDto> unMatchedList = new ArrayList<FundsReceiveDto>();
				for (FundsReceiveDto invoiceData : invoiceList) {
					if (invoiceData.getAmtMatched() != null && invoiceData.getAmtMatched() == 1)
					{
						matchedList.add(invoiceData);
					}else {
						unMatchedList.add(invoiceData);
					}
				}
				if(!matchedList.isEmpty()) {
					logger.info("Started Sending email to the respective co ordinator for Matched Invoice List " + format.format(date));
					for (FundsReceiveDto frd : matchedList) {
						invoiceService.sendFundRecMail(frd.getInvoiceGroupId());
						invoiceService.sendInvoiceToQueue(frd.getInvoiceGroupId(),frd.getEorId(), frd.getIsFinalized(), Integer.parseInt(capsPayScheduler));
					}
					logger.info("Completed Sending email to the respective co ordinator for Matched Invoice List " + format.format(date));
				}
				if(!unMatchedList.isEmpty()) {
					logger.info("Started Generating file for unmatched invoice List data " + format.format(date));
					String filename = "fundsReceivedUnmatchedList"+"_"+DateUtil.getCurrentDateByFormat("yyyy_MM_dd_hh_mm_ss")+".xlsx" ;
					workbook = new XSSFWorkbook();
					XSSFSheet sheet = workbook.createSheet("fundsReceivedUnmatchedList");
					int rowCount = 0;
					Row header = sheet.createRow(0);
					header.createCell(0).setCellValue("InvoiceNumber");
					header.createCell(1).setCellValue("AR uploaded InvoiceAmount");
					header.createCell(2).setCellValue("InvoiceAmount in CapsPay");
					for (FundsReceiveDto rowData : unMatchedList) {
						Row dataRow = sheet.createRow(++rowCount);
						dataRow.createCell(0).setCellValue(rowData.getInvoiceNum());
						dataRow.createCell(1).setCellValue(rowData.getAmount().doubleValue());
						dataRow.createCell(2).setCellValue(rowData.getInvoiceAmount().doubleValue());
					}
					FileOutputStream out = new FileOutputStream(
							new File(environment.getProperty("FILESERVER_OUTPATH")+File.separator+filename));
					workbook.write(out);
					logger.info("Completed Generating file for unmatched invoice List data " + format.format(date));
					sendMailUnprocessedFile(filename);
				}
			}

		} catch (Exception e) {
			if (e.getMessage() != null && !e.getMessage().isEmpty()) {
				ScheduleErrorLog autoFundsErrorLog = new ScheduleErrorLog();
				autoFundsErrorLog.setKeyValue("Auto Funds Receive");
				autoFundsErrorLog.setErrorMessage(e.getMessage());
				autoFundsErrorLog.setDeleted(0);
				autoFundsErrorLog.setUpdateDatetime(new Date());
				submitReportService.saveErrorLogData(autoFundsErrorLog, ScheduleErrorLog.AUTO_FUNDS_REC_INV_SCHEDULE_JOB);
			}
			logger.error("Error occurred in Automate Funds Receive Invoices process");
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			SimpleDateFormat format = new SimpleDateFormat("yyyy-MM-dd hh:mm:ss aa");
			Date date = new Date();
			ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
			String serverEnvironment = resource.getString("serverEnvironment");
			String environmentName = "";
			String toAddresses = EMPTY_STRING;
			if (!"PROD".equals(serverEnvironment)) {
				environmentName = serverEnvironment;
				toAddresses = environment.getProperty("NON_PROD_EMAILS");
			}
			else {
				toAddresses = environment.getProperty("AUTO_FUNDS_REC_INV_EMAIL");
			}
			String subject = "Errored: Automate Funds Receive invoices - " + environmentName + "" + format.format(date);
			emailService.sendEmail(toAddresses, null, subject,
					"Schedule job failed due to Error : " + e.getLocalizedMessage());

		}finally {
			if(workbook != null) {
				try {
					workbook.close();
				} catch (Exception e) {
					logger.error("Error occurred in closing the workbook");
					logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				}
			}
		}
		return null;
	}

	private void sendMailUnprocessedFile(String filename) {
		FileAttachmentDto fileAttachDto = new FileAttachmentDto();
		fileAttachDto.setFileName(filename);
		fileAttachDto.setFile(new File(environment.getProperty("FILESERVER_OUTPATH")+File.separator+filename));
		List<FileAttachmentDto> fileAttachList = new ArrayList<FileAttachmentDto>();
		fileAttachList.add(fileAttachDto);
		String subject = EMPTY_STRING;
		String toAddresses = EMPTY_STRING;
		SimpleDateFormat format = new SimpleDateFormat("yyyy-MM-dd hh:mm:ss aa");
		Date date = new Date();
		StringBuilder message = new StringBuilder();
		message.append("Hi,\n\n"
				).append("Please find attached unprocessed invoice list as of ").append(format.format(date)).append(".\n\n");
		ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
		String environmentName = resource.getString("serverEnvironment");
		if(environmentName != null && (!"PROD".equals(environmentName))){
			subject = "Auto Funds Received: Unprocessed Invoices in "+environmentName;
			toAddresses = environment.getProperty("NON_PROD_EMAILS");
		}
		else {
			subject = "Auto Funds Received: Unprocessed Invoices ";
			toAddresses = environment.getProperty("AUTO_FUNDS_REC_INV_EMAIL");
		}

		message.append( "Thank You \n"
				).append( "Your CAPS Team  " );
		logger.info("Started Sending email with Unprocessed invoie list file attachment " + format.format(date));
		emailService.sendEmailWithAttachments(toAddresses, null, subject, message.toString(), fileAttachList);
		logger.info("Completed Sending email with Unprocessed invoie list file attachment " + format.format(date));
	}

}
