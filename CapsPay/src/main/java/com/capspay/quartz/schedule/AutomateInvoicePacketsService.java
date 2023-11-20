/**
 * 
 */
package com.capspay.quartz.schedule;

import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.ResourceBundle;

import org.apache.http.HttpEntity;
import org.apache.http.HttpResponse;
import org.apache.http.auth.AuthenticationException;
import org.apache.http.entity.StringEntity;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;

import com.capspay.controller.common.CommonController;
import com.capspay.dao.common.CommonDao;	
import com.capspay.dao.eor.EorDao;
import com.capspay.dao.eor.InvoiceDao;
import com.capspay.dto.eor.BatchAuditEntryDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.model.system.ScheduleErrorLog;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.quartz.schedule.vo.FMSDataVO;
import com.capspay.quartz.schedule.vo.ResponseVO;
import com.capspay.service.eor.InvoicePacketService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.utils.DateUtil;
import com.capspay.utils.EmailService;
import com.capspay.utils.HttpClientUtil;
import com.capspay.utils.URLConstants;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;

/**
 * @author vyella
 *
 */
@Component("automateInvoicePacketsService")
public class AutomateInvoicePacketsService {
	//private static final Logger logger = LoggerFactory.getLogger(AutomateInvoicePacketsService.class);

	
	@Autowired
	Environment environment;

	@Autowired
	InvoiceDao invoiceDao;

	@Autowired
	EmailService emailService;
	
	@Autowired
	InvoicePacketService invoicePacketService;
	
	@Autowired
	EorDao eorDao;
	
	@Autowired
	CommonDao commonDao;
	
	@Autowired
	SubmitReportService submitReportService;
	
	@Autowired
	CommonController commonController;
	
	

	public String processInvoiceReporstsAutomation() {
		//logger.info("Entry into processInvoiceReporstsAutomation , Process Started At : " + new Date().toString());

		StringBuilder errorMessagesList = new StringBuilder();
		try {
			int isCheckIntervalEnabled = 0;
			Integer limit=50;
			ArrayList<Integer> duplicateInvoices = new ArrayList<Integer>();
			String scheduleJob = ScheduleErrorLog.INVOICE_REPORTS_CATEGORY_TYPE;
			String interval = new SimpleDateFormat("HH:mm").format(Calendar.getInstance().getTime());
			String scheduleStatus = environment.getProperty("INVOICE_SCHEDULE_JOB");
			int iterationCount =1;
			int bAEiterationCount =1;
			
			if (scheduleStatus != null && scheduleStatus.equals("true")) {
				
			isCheckIntervalEnabled = eorDao.fetchScheduleJobIntervalDetails(interval,scheduleJob);
			} 
			String environmentName = "";
			if (isCheckIntervalEnabled == 0) {
				return null;
			}
			commonDao.saveScheduleJobLog("", "invp", "Job is enabled for - "+interval);
			//Dao call to re-initiate interrupted invoice.
			invoiceDao.updateFmsFlagForInterruptedInvoice();
			commonDao.saveScheduleJobLog("", "invp", "updating FMS flag for Intrupted invoice"+interval);
			//this token is generated once per invocation. valid for 24 hrs.
			AuthResponse authResponse=commonController.fmsAuthentication("InvoicePackets", "");
			
			commonDao.saveScheduleJobLog("", "invp", "Token initially generated for interval - "+interval);
			//logger.info("Token initially generated for interval - "+interval+" - "+new Timestamp(System.currentTimeMillis()));
			if(authResponse == null || authResponse.getAccessToken() == null) {
				commonDao.saveScheduleJobLog("", "invp", "Token is null - "+interval);
				throw new AuthenticationException();
			}
			Map<String, FMSDataVO> map = new HashMap<String, FMSDataVO>();
			/*List<PreInvoiceAuditDto> preInvoiceAuditDtos = invoiceDao.getInvoiceList(null, null, null, null,
					null, null, null, null, null, 0,0, null, null, null, 0, 50, 1);*/
			List<PreInvoiceAuditDto> preInvoiceAuditDtos=invoiceDao.getInvoiceDetails(limit);			

				for (PreInvoiceAuditDto preInvoiceAuditDto : preInvoiceAuditDtos) {
				try {
					if(preInvoiceAuditDto.getInvoiceGroupId() != null) {
						if(duplicateInvoices.contains(preInvoiceAuditDto.getInvoiceGroupId().intValue())) {
							continue;
						} else {
							duplicateInvoices.add(preInvoiceAuditDto.getInvoiceGroupId().intValue());
							commonDao.saveScheduleJobLog(preInvoiceAuditDto.getInvoiceGroupId()+"", "invp", "INVP Started, Interval "+interval+"Iteration :"+iterationCount);
							map = invoicePacketService.processInvoicePacket(preInvoiceAuditDto, authResponse, map);
							commonDao.saveScheduleJobLog(preInvoiceAuditDto.getInvoiceGroupId()+"", "invp", "INVP Completed, Interval "+interval+"Iteration :"+iterationCount);
						}
						iterationCount++;
					}

				} catch (Exception e) {
					commonDao.saveScheduleJobLog(preInvoiceAuditDto.getInvoiceGroupId()+"", "invp", "Exception Occured for "+preInvoiceAuditDto.getInvoiceGroupId()+", Exception Message :"+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
					if (e.getMessage() != null && !e.getMessage().isEmpty()) {
						errorMessagesList.append(e.getMessage()).append(" \n");
						ScheduleErrorLog fmsErrorLog = new ScheduleErrorLog();
						if (preInvoiceAuditDto.getInvoiceGroupId() != null) {
							fmsErrorLog.setKeyValue(String.valueOf(preInvoiceAuditDto.getInvoiceGroupId()));
						}
						fmsErrorLog.setErrorMessage(e.getMessage());
						fmsErrorLog.setDeleted(0);
						fmsErrorLog.setUpdateDatetime(new Date());
						submitReportService.saveErrorLogData(fmsErrorLog, scheduleJob);
					}
				}
			}
				ArrayList<Integer> duplicateBae = new ArrayList<Integer>();
				List<BatchAuditEntryDto> batchAuditEntryDto=invoiceDao.getBatchAuditEntryDetails(limit);			

				for(BatchAuditEntryDto bae:batchAuditEntryDto) {

					try {
						if(bae.getInvoiceGroupId() != null) {
							if(duplicateBae.contains(bae.getInvoiceGroupId().intValue())) {
								continue;
							} else {
								duplicateBae.add(bae.getInvoiceGroupId().intValue());
								commonDao.saveScheduleJobLog(bae.getInvoiceGroupId()+"", "BAE", "INVP-BAE Started, Interval "+interval+"Iteration :"+bAEiterationCount);
								map = invoicePacketService.processBatchEntryAudit(bae, authResponse, map);
								commonDao.saveScheduleJobLog(bae.getInvoiceGroupId()+"", "BAE", "INVP-BAE Completed, Interval "+interval+"Iteration :"+bAEiterationCount);
							}
							bAEiterationCount++;
						}

					} catch (Exception e) {
						commonDao.saveScheduleJobLog(bae.getInvoiceGroupId()+"", "BAE", "Exception Occured for "+bae.getInvoiceGroupId()+", Exception Message :"+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
						if (e.getMessage() != null && !e.getMessage().isEmpty()) {
							errorMessagesList.append(e.getMessage()).append(" \n");
							ScheduleErrorLog fmsErrorLog = new ScheduleErrorLog();
							if (bae.getInvoiceGroupId() != null) {
								fmsErrorLog.setKeyValue(String.valueOf(bae.getInvoiceGroupId()));
							}
							fmsErrorLog.setErrorMessage(e.getMessage());
							fmsErrorLog.setDeleted(0);
							fmsErrorLog.setUpdateDatetime(new Date());
							submitReportService.saveErrorLogData(fmsErrorLog, scheduleJob);
						}
					}
				
				}
			
			if (errorMessagesList.length() > 0) {
				ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
				environmentName = resource.getString("serverEnvironment");
				SimpleDateFormat format = new SimpleDateFormat("yyyy-MM-dd hh:mm:ss aa");
				Date date = new Date();
				String subject = "Errored: Upload Invoice to FMS - " + environmentName + " "
						+ format.format(date);
				emailService.sendEmail(environment.getProperty("FMS_UPLOAD_SCHEDULE_NOTIFICATION_EMAIL"), null,
						subject, "Schedule job failed due to Error : " + errorMessagesList.toString());
			}

		} catch (Exception e) {
			commonDao.saveScheduleJobLog(""+"invp", "invp", "Exception Occured , Exception Message :"+e.getMessage());
			SimpleDateFormat format = new SimpleDateFormat("yyyy-MM-dd hh:mm:ss aa");
			Date date = new Date();
			ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
			String serverEnvironment = resource.getString("serverEnvironment");
			String environmentName = "";
			if (!"PROD".equals(serverEnvironment)) {
				environmentName = serverEnvironment;
			}
			String subject = "Errored: Upload Invoice to FMS - " + environmentName + "" + format.format(date);
			emailService.sendEmail(environment.getProperty("FMS_UPLOAD_SCHEDULE_NOTIFICATION_EMAIL"), null, subject,
					"Schedule job failed due to Error : " + e.getLocalizedMessage()+e.getMessage());
		}
		return null;
	}
	

}
