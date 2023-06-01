package com.capspay.quartz.schedule;

import static com.capspay.utils.GtnConstants.PROCESSED;

import java.io.File;
import java.text.SimpleDateFormat;
import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Deque;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.ResourceBundle;

import org.apache.commons.lang.StringEscapeUtils;
import org.apache.commons.lang.StringUtils;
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
	
	public void sendInvoicePacketEmails() {		
		String methodName = new Throwable().getStackTrace()[0].getMethodName();	
		int isCheckIntervalEnabled = 0;
		String scheduleStatus = environment.getProperty("AUTO_SEND_INVOICE_REPORTS_MAIL");
		Integer updateUser = Integer.parseInt(environment.getProperty("CAPSPAY_SCHEDULER").trim());
		String interval = new SimpleDateFormat("HH:mm").format(Calendar.getInstance().getTime());

		commonDao.saveAPILog(methodName, "SendInvoicePacketEmail", "Entry into Auto Send Invoice reports scheduleStatus : " + scheduleStatus, updateUser.toString());	

		if(scheduleStatus != null && scheduleStatus.equals("true")) {
			String scheduleJob = ScheduleErrorLog.AUTO_SEND_INVOICE_REPORTS_MAIL_JOB;
			isCheckIntervalEnabled = eorDao.fetchScheduleJobIntervalDetails(interval,scheduleJob);
			if (isCheckIntervalEnabled == 0) {

				commonDao.saveAPILog(methodName, "SendInvoicePacketEmail", "Auto Invoice reports Job Schedule is not enabled for the Interval: "+interval, updateUser.toString());

			}
		}
		if(isCheckIntervalEnabled == 1) {
			List<AutoInvoiceReportDto> invoiceReports = invoiceDao.getInvoiceReportDto();
			if(invoiceReports.isEmpty()) {
				commonDao.saveAPILog(methodName,"InvoiceReportsList","Invoice Reports List is empty", updateUser.toString());
			}
			for(AutoInvoiceReportDto reportDto : invoiceReports) {
				commonDao.saveAPILog(methodName,"CheckOtherInvoiceDelivery","OtherInvoiceDelivery for client is- "+reportDto.getOtherInvoiceDelivery()+"for inv grp:"+reportDto.getInvoiceGroupId(), updateUser.toString());
				File resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"), reportDto.getReportName());

				if(StringUtils.isNotEmpty(reportDto.getOtherInvoiceDelivery())) {
					commonDao.saveAPILog(methodName,"OtherInvoiceDeliveryIsEmpty","OtherInvoiceDelivery for client - "+reportDto.getAmCustNum()+" is not empty", updateUser.toString());
					String reportName ="Invoice Report";
					Map<String, Object> result = null;
					File resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"), reportDto.getReportName());
					if (resultFile.exists() && resultFile.canRead() && resultFile.length() != 0) {
						result = new HashMap<String, Object>();
						result.put("REPORT_NAME", reportDto.getReportName());
					}
					
					PreInvoiceAuditDto preInvoiceAudit = new PreInvoiceAuditDto();
					preInvoiceAudit.setInvoiceGroupId(reportDto.getInvoiceGroupId().longValue());
					preInvoiceAudit.setClientId(reportDto.getClientId());
					preInvoiceAudit.setUserId(reportDto.getUpdatedBy()+"");
					preInvoiceAudit.setEorId(reportDto.getEorId());
					preInvoiceAudit.setReportGroupId(reportDto.getAutoInvoiceReportGroupId());
					preInvoiceAudit.setInvoiceGroupStatus(PROCESSED);
					preInvoiceAudit.setStatus(PROCESSED);
					
					try {
						preInvoiceAudit = submitReportService.generateInvoicePacketReports(preInvoiceAudit, true);	
						
						if(result == null) {
							result = new HashMap<String, Object>();
							result.put("REPORT_NAME", preInvoiceAudit.getInvoiceRpName());
						}
						
						File report = null;
						reportName = result.get("REPORT_NAME").toString();
						report = displayReportNew(null, updateUser, reportName);
						//File finalRep = new File(environment.getProperty("FILESERVER_OUTPATH"), "Auto_"+reportName);
						sendMail(report, reportDto);
						invoiceDao.updateAutoInvoiceReportSent(reportDto.getInvoiceGroupId(), 1);
						commonDao.saveAPILog(methodName, "UpdatedAutoInvoiceReportSent", "Auto Invoice Report Sent Flag updated"+reportDto.getInvoiceGroupId(), updateUser.toString());
					} catch (Exception e) {
						commonDao.saveAPILog(methodName,"SendInvoicePacketEmail","sendInvoicePacketEmails Failed for Inv Grp:"+reportDto.getInvoiceGroupId()+"|Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage(), updateUser.toString());
					}
				}else {
					commonDao.saveAPILog(methodName,"OtherInvoiceDeliveryIsEmpty","OtherInvoiceDelivery for client - "+reportDto.getAmCustNum()+" is empty", updateUser.toString());
					invoiceDao.updateAutoInvoiceReportSent(reportDto.getInvoiceGroupId(), 1);
					commonDao.saveAPILog(methodName, "UpdatedAutoInvoiceReportSent", "Auto Invoice Report Sent Flag has been updated"+reportDto.getInvoiceGroupId(), updateUser.toString());
				}
			}
		}	
	}
	
	
	public File displayReportNew(String tcReportName, Integer userId, String reportName) {

		reportName = StringEscapeUtils.escapeHtml(reportName);
		logger.info("Entry into displayReportNew " , reportName);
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
			logger.info("inputFilename ::  " + inputFilename);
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
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			logger.debug(e.toString(), e);
			ReportEvent reportError = new ReportEvent("'" + inputFilename + "' CLIENT OUTPUT ERROR", new DateTime(), new DateTime());
			reportEvents.add(reportError);
			try {
				resultFile = new File(environment.getProperty("FILESERVER_RPTPATH"), environment.getProperty("FILESERVER_ERRORFILE"));
			} catch (Exception ex) {
				logger.error(ex.toString(), ex);
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+ex.getStackTrace()[1].getMethodName()+" : "+ex.getMessage());
			}
		} finally {
			if (logger.isDebugEnabled()) {
				logger.debug("******************* ReportControllerService EVENTS");
				for (ReportEvent event : reportEvents) {
					logger.debug(event.getEventDescription() + " elapsed time = " + event.elapsed());
				}
				logger.debug("******************* END ReportControllerService EVENTS");
			}
		}
		return resultFile;
	
	}
	
	public void sendMail (File report, AutoInvoiceReportDto reportDto) {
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
	}

}
