package com.capspay.quartz.schedule;

import static com.capspay.utils.GtnConstants.PROCESSED;

import java.io.File;
import java.nio.file.Files;
import java.nio.file.StandardCopyOption;
import java.text.SimpleDateFormat;
import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Deque;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.ResourceBundle;

import org.apache.commons.lang3.StringEscapeUtils;
import org.apache.commons.lang3.StringUtils;
import org.joda.time.DateTime;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.EorDao;
import com.capspay.dao.eor.InvoiceDao;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.gtn.AutoInvoiceReportDto;
import com.capspay.dto.gtn.FileAttachmentDto;
import com.capspay.dto.reports.SubmitReportAuditDto;
import com.capspay.model.system.ScheduleErrorLog;
import com.capspay.service.eor.PreInvoiceAuditService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.utils.EmailService;
import com.capspay.utils.URLConstants;
import com.capspay.utils.reports.ReportEvent;

import net.sf.jasperreports.engine.JasperExportManager;

@Component("automateSendInvoicePacketEmailService")
public class AutomateSendInvoicePacketEmailService {
	
	private static final Logger logger = LoggerFactory.getLogger(AutomateSendInvoicePacketEmailService.class);

	
	
	@Autowired
	Environment environment;
	
	@Autowired
	InvoiceDao invoiceDao;
	
	@Autowired
	SubmitReportService submitReportService;
	
	@Autowired
	EmailService emailService;
	
	@Autowired
	PreInvoiceAuditService preInvoiceAuditService;
	
	@Autowired
	EorDao eorDao;
	
	@Autowired
	CommonDao commonDao;
	
	String jobType = "invpEmail";
	
	public void sendInvoicePacketEmails() {	
		int isCheckIntervalEnabled = 0;
		String scheduleStatus = environment.getProperty("AUTO_SEND_INVOICE_REPORTS_MAIL");
		Integer updateUser = Integer.parseInt(environment.getProperty("CAPSPAY_SCHEDULER").trim());

		String interval = new SimpleDateFormat("HH:mm").format(Calendar.getInstance().getTime());		
		commonDao.saveScheduleJobLog("", jobType, "Entry into Auto Send Invoice reports scheduleStatus : "+scheduleStatus);
		if(scheduleStatus != null && scheduleStatus.equals("true")) {
			String scheduleJob = ScheduleErrorLog.AUTO_SEND_INVOICE_REPORTS_MAIL_JOB;
			isCheckIntervalEnabled = eorDao.fetchScheduleJobIntervalDetails(interval,scheduleJob);
			if (isCheckIntervalEnabled == 0) {				
				commonDao.saveScheduleJobLog("", jobType, "Auto Invoice reports Job Schedule is not enabled for the Interval: "+interval);
			}
		}
		if(isCheckIntervalEnabled == 1) {
			List<AutoInvoiceReportDto> invoiceReports = invoiceDao.getInvoiceReportDto();
			if(invoiceReports.isEmpty()) {
				commonDao.saveScheduleJobLog("", jobType, "Invoice Reports List is empty");	
			}
			for(AutoInvoiceReportDto reportDto : invoiceReports) {
				try {
					File resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"), reportDto.getReportName());
					if(StringUtils.isNotEmpty(reportDto.getOtherInvoiceDelivery())) {
						commonDao.saveScheduleJobLog(reportDto.getInvoiceNumber(), jobType, "OtherInvoiceDelivery for client is - "+reportDto.getOtherInvoiceDelivery());
						String reportName ="Invoice Report";
						Map<String, Object> result = null;

						if (resultFile.exists() && resultFile.canRead() && resultFile.length() != 0) {
							result = new HashMap<String, Object>();
							result.put("REPORT_NAME", reportDto.getReportName());
							resultFile.delete();
						}

						PreInvoiceAuditDto preInvoiceAudit = new PreInvoiceAuditDto();
						preInvoiceAudit.setInvoiceGroupId(reportDto.getInvoiceGroupId().longValue());
						preInvoiceAudit.setClientId(reportDto.getClientId());
						preInvoiceAudit.setUserId(reportDto.getUpdatedBy()+"");
						preInvoiceAudit.setEorId(reportDto.getEorId());
						preInvoiceAudit.setReportGroupId(reportDto.getAutoInvoiceReportGroupId());
						preInvoiceAudit.setInvoiceGroupStatus(PROCESSED);
						preInvoiceAudit.setStatus(PROCESSED);


						preInvoiceAudit = submitReportService.generateInvoicePacketReports(preInvoiceAudit, true);	

						if(result == null) {
							result = new HashMap<String, Object>();
							result.put("REPORT_NAME", preInvoiceAudit.getInvoiceRpName());
						}

						File report = null;
						reportName = result.get("REPORT_NAME").toString();
						report = displayReportNew(null, updateUser, reportName);
						if (report.exists() && report.canRead() && report.length() != 0) {
							commonDao.saveScheduleJobLog(reportDto.getInvoiceNumber(), jobType, "Ready to copy file");
							File copyFile = new File(URLConstants.INVOICE_PACKET_EMAIL_PATH,reportName+".pdf");
							Files.copy(report.toPath(), copyFile.toPath(),StandardCopyOption.REPLACE_EXISTING);
							if(report.exists() && report.canRead()) {
								commonDao.saveScheduleJobLog(reportDto.getInvoiceNumber(), jobType, "File Copied to destination path");
							}else {
								commonDao.saveScheduleJobLog(reportDto.getInvoiceNumber(), jobType, "Unable to Copy file to destination path");
							}
							sendMail(report, reportDto);

							invoiceDao.updateAutoInvoiceReportSent(reportDto.getInvoiceGroupId(), 1);
							commonDao.saveScheduleJobLog(reportDto.getInvoiceNumber(), jobType, "Auto Invoice Report Sent Flag updated");
						}	

					}else {
						commonDao.saveScheduleJobLog(reportDto.getInvoiceNumber(), jobType, "OtherInvoiceDelivery for client - "+reportDto.getAmCustNum()+" is empty");	

						invoiceDao.updateAutoInvoiceReportSent(reportDto.getInvoiceGroupId(), 0);
						commonDao.saveScheduleJobLog(reportDto.getInvoiceNumber(), jobType, "Auto Invoice Report Sent Flag updated but mail is not sent");	
					}
					resultFile.delete();

				} catch (Exception e) {
					commonDao.saveScheduleJobLog(reportDto.getInvoiceNumber(), jobType, "sendInvoicePacketEmails Failed"+e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage());						
				}
			}
		}	
	}
	
	
	public File displayReportNew(String tcReportName, Integer userId, String reportName) {

		reportName = StringEscapeUtils.escapeHtml4(reportName);
		commonDao.saveScheduleJobLog("", jobType, "Entry into displayReportNew"+reportName);		
		Deque<ReportEvent> reportEvents = new ArrayDeque<ReportEvent>();
		SubmitReportAuditDto auditRow = new SubmitReportAuditDto();
		File resultFile = null;
		String inputFilename = null;
		try {
			if (tcReportName != null) {
				inputFilename = tcReportName;
				auditRow.setFileExt("jprint");
			} else {
				inputFilename = reportName;
				auditRow.setFileExt("pdf");
			}	
			commonDao.saveScheduleJobLog("", jobType, "inputFilename ::  " + inputFilename);			
			// Export all .jprint files to PDF if they don't already exist
			if (auditRow.getFileExt().equals("jprint")) {
				File jprintFile = new File(environment.getProperty("FILESERVER_TMPPATH"), inputFilename);
				if (jprintFile.exists() && jprintFile.canRead() && jprintFile.length() != 0) {
					resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"), auditRow.getFileName() + ".pdf");
					JasperExportManager.exportReportToPdfFile(jprintFile.getAbsolutePath(), resultFile.getAbsolutePath());
				} else {
					// Jprint file not found
					resultFile = new File(environment.getProperty("FILESERVER_RPTPATH"), environment.getProperty("FILESERVER_ERRORFILE"));
				}
			} else {
				String contentDisposition = "attachment";
				resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"), inputFilename);
				if(!resultFile.exists()) {
					resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"), reportName+".pdf");
				}
				if (resultFile.exists() && resultFile.canRead() && resultFile.length() != 0) {

					// Set the ContentType
					String fileExt = auditRow.getFileExt();
					if (fileExt.equalsIgnoreCase("PDF")) {
						contentDisposition = "inline";
					} else if (fileExt.equalsIgnoreCase("CSV") || fileExt.equalsIgnoreCase("XLS")) {
						
					} else if (fileExt.equalsIgnoreCase("TXT")) {
						contentDisposition = "attachment";
					}
				} else {
					// File not found
					resultFile = new File(environment.getProperty("FILESERVER_RPTPATH"), environment.getProperty("FILESERVER_ERRORFILE"));
				}
			}
		} catch (Exception e) {
			commonDao.saveScheduleJobLog("", jobType, "Exception Message ::  " + e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage());				
			ReportEvent reportError = new ReportEvent("'" + inputFilename + "' CLIENT OUTPUT ERROR", new DateTime(), new DateTime());
			reportEvents.add(reportError);
			try {
				resultFile = new File(environment.getProperty("FILESERVER_RPTPATH"), environment.getProperty("FILESERVER_ERRORFILE"));
			} catch (Exception ex) {
				commonDao.saveScheduleJobLog("", jobType, "Exception Message for errorfile::  " + ex.getStackTrace()[1].getClassName()+" and Method :"+ex.getStackTrace()[1].getMethodName()+":"+ex.getMessage());					
			}
		} finally {
			if (logger.isDebugEnabled()) {				
				for (ReportEvent event : reportEvents) {
					commonDao.saveScheduleJobLog("", jobType, event.getEventDescription() + " elapsed time = " + event.elapsed());
					//logger.debug(event.getEventDescription() + " elapsed time = " + event.elapsed());
				}				
			}
		}
		return resultFile;
	
	}
	
	public void sendMail (File report, AutoInvoiceReportDto reportDto) {
		commonDao.saveScheduleJobLog(reportDto.getInvoiceNumber(), jobType, "Mail sending process **STARTS**");
		String subject = reportDto.getAmCustNum()+" - "+reportDto.getInvoiceNumber(); 
		String message = "If there is an issue opening or reading the attachment or if this invoice has been routed in error and should be sent to another address please reach out to LiveEvents@capspayroll.com for assistance";
		String toAddresses = reportDto.getOtherInvoiceDelivery();
		String ccAddresses = environment.getProperty("CAPSPAY_INVOICE_PACKET_EMAIL");
		List<FileAttachmentDto> fileList = new ArrayList<FileAttachmentDto>();
		FileAttachmentDto file = new FileAttachmentDto();
		file.setFile(report);
		file.setFileName(report.getName());
		fileList.add(file);
		ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
		String serverEnvironment = resource.getString("serverEnvironment");
		String environmentName = "";
		if (!"PROD".equals(serverEnvironment)) {
			environmentName = " in "+serverEnvironment;
		}
		subject = subject+environmentName;
		emailService.sendEmailWithAttachments(toAddresses, ccAddresses, subject, message, fileList);
		commonDao.saveScheduleJobLog(reportDto.getInvoiceNumber(), jobType, "Mail sent sucessfully and mail sending process **ENDS**");
	}

}
