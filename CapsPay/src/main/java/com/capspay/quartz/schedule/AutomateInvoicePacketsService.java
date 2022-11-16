/**
 * 
 */
package com.capspay.quartz.schedule;

import java.io.File;
import java.sql.Timestamp;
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
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.EorDao;
import com.capspay.dao.eor.InvoiceDao;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.model.system.ScheduleErrorLog;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.quartz.schedule.vo.FMSDataVO;
import com.capspay.quartz.schedule.vo.ResponseVO;
import com.capspay.service.eor.InvoicePacketService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.EmailService;
import com.capspay.utils.HttpClientUtil;
import com.capspay.utils.URLConstants;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.jcraft.jsch.ChannelSftp;
import com.jcraft.jsch.Session;

/**
 * @author vyella
 *
 */
@Component("automateInvoicePacketsService")
public class AutomateInvoicePacketsService {
	private static final Logger logger = LoggerFactory.getLogger(AutomateInvoicePacketsService.class);

	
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
	
	

	public String processInvoiceReporstsAutomation() {
		logger.info("Entry into processInvoiceReporstsAutomation , Process Started At : " + new Date().toString());

		StringBuilder errorMessagesList = new StringBuilder();
		ChannelSftp sftpChannel = null;
		Session session = null;
		String prodJobServer = environment.getProperty("PROD_JOB_SERVER");
		String hostName = environment.getProperty("SSH_HOST_NAME"),
				sshPort = environment.getProperty("SSH_PORT"),
				sshUserName = environment.getProperty("SSH_USER_NAME"),
				sshPassword = environment.getProperty("SSH_PASSWORD");
		try {
			int isCheckIntervalEnabled = 0;
			ArrayList<Integer> duplicateInvoices = new ArrayList<Integer>();
			String scheduleJob = ScheduleErrorLog.INVOICE_REPORTS_CATEGORY_TYPE;
			String interval = new SimpleDateFormat("HH:mm").format(Calendar.getInstance().getTime());
			String scheduleStatus = environment.getProperty("INVOICE_SCHEDULE_JOB");
			if (scheduleStatus != null && scheduleStatus.equals("true")) {
				
			isCheckIntervalEnabled = eorDao.fetchScheduleJobIntervalDetails(interval,scheduleJob);
			} 
			String environmentName = "";
			if (isCheckIntervalEnabled == 0) {
				return null;
			}
			commonDao.saveScheduleJobLog("", "invoicePacketJobDetails", "Job is enabled for - "+interval);
			//this token is generated once per invocation. valid for 24 hrs.
			AuthResponse authResponse = authenticate();
			commonDao.saveScheduleJobLog("", "invoicePacketJobDetails", "Token initially generated for interval - "+interval);
			//logger.info("Token initially generated for interval - "+interval+" - "+new Timestamp(System.currentTimeMillis()));
			if(authResponse == null || authResponse.getAccessToken() == null) {
				commonDao.saveScheduleJobLog("", "invoicePacketJobDetails", "Token is null - "+interval);
				throw new AuthenticationException();
			}
			Map<String, FMSDataVO> map = new HashMap<String, FMSDataVO>();
			List<PreInvoiceAuditDto> preInvoiceAuditDtos = invoiceDao.getInvoiceList(null, null, null, null,
					null, null, null, null, null, 0,0, null, null, null, 0, 200, 1);
			
			//Create SSH Host Connection
			/*
			 * if (prodJobServer != null && prodJobServer.equals("Y") && hostName != null &&
			 * sshUserName != null & sshPassword != null && sshPort != null) { try { session
			 * = CommonUtil.createSSHSession(hostName, Integer.parseInt(sshPort),
			 * sshUserName, sshPassword, 0); if (session != null && session.isConnected()) {
			 * sftpChannel = CommonUtil.createSFTPChannel(session); String outPath =
			 * environment.getProperty("FILESERVER_OUTPATH"); if (sftpChannel != null &&
			 * outPath != null) { sftpChannel.cd(outPath); } } } catch(Exception e) {
			 * logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()
			 * +" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			 * logger.error("Error occurred in processInvoiceReporstsAutomation  ",
			 * e.getMessage()); } }
			 */
	    	
			for (PreInvoiceAuditDto preInvoiceAuditDto : preInvoiceAuditDtos) {
				try {
					if(preInvoiceAuditDto.getInvoiceGroupId() != null) {
						if(duplicateInvoices.contains(preInvoiceAuditDto.getInvoiceGroupId().intValue())) {
							continue;
						} else {
							duplicateInvoices.add(preInvoiceAuditDto.getInvoiceGroupId().intValue());
						}
					}
					commonDao.saveScheduleJobLog(preInvoiceAuditDto.getInvoiceGroupId()+"", "invoicePacketJobDetails", "INVP Started");
					map = invoicePacketService.processInvoicePacket(preInvoiceAuditDto, authResponse, map, sftpChannel);
					commonDao.saveScheduleJobLog(preInvoiceAuditDto.getInvoiceGroupId()+"", "invoicePacketJobDetails", "INVP Completed");
				} catch (Exception e) {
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
			
			//Closing SSH Host Connection
			/*
			 * if ((prodJobServer != null && prodJobServer.equals("Y")) && sftpChannel !=
			 * null && session != null & session.isConnected()) {
			 * CommonUtil.closeSSHConnection(session, sftpChannel); }
			 */
			sshPassword = null;
			
			logger.debug("FMS Invoice Schedule Ended  at "+new Date()+" interval: "+interval);
			if (errorMessagesList.length() > 0) {
				ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
				environmentName = resource.getString("serverEnvironment");
				SimpleDateFormat format = new SimpleDateFormat("yyyy-MM-dd hh:mm:ss aa");
				Date date = new Date();
				logger.debug("environmentName : " + environmentName);
				String subject = "Errored: Upload Invoice to FMS - " + environmentName + " "
						+ format.format(date);
				emailService.sendEmail(environment.getProperty("FMS_UPLOAD_SCHEDULE_NOTIFICATION_EMAIL"), null,
						subject, "Schedule job failed due to Error : " + errorMessagesList.toString());
			}
			try {
				String status = environment.getProperty("PROD_JOB_SERVER");
				logger.debug("Status " + status);
				if(status != null && status.equals("Y")) {
					logger.debug("before deleting all files");
					this.purgeDirectoryFiles();
				}
			} catch (Exception e) {
				logger.error("Error while delete files");
			}

		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			sshPassword = null;
			SimpleDateFormat format = new SimpleDateFormat("yyyy-MM-dd hh:mm:ss aa");
			Date date = new Date();
			ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
			String serverEnvironment = resource.getString("serverEnvironment");
			String environmentName = "";
			if (!"PROD".equals(serverEnvironment)) {
				environmentName = serverEnvironment;
			}
			logger.debug("environmentName : " + environmentName);
			String subject = "Errored: Upload Invoice to FMS - " + environmentName + "" + format.format(date);
			emailService.sendEmail(environment.getProperty("FMS_UPLOAD_SCHEDULE_NOTIFICATION_EMAIL"), null, subject,
					"Schedule job failed due to Error : " + e.getLocalizedMessage());
		}
		return null;
	}
	
	/**
	 * Deleting all files after invoice schedule completed
	 */
	private void purgeDirectoryFiles() {
		File dir = new File(environment.getProperty("FILESERVER_OUTPATH"));
		if (dir.listFiles() != null) {
			logger.debug("Number of files to delete: " + dir.listFiles().length);
		    for (File file: dir.listFiles()) {
		        if (!file.isDirectory()) {
		            file.delete();
		        }
		    }
	    } else {
	    	logger.debug("Number of files to delete: 0");
	    }
	}

	/**
	 * 
	 * @return
	 * @throws Exception
	 */
	private  AuthResponse authenticate() throws Exception {
		Map<String, String> headers = new HashMap<String,String>();
		ResponseVO responseVO = null;
		AuthResponse authResponse = null;
		try {
			StringEntity input = new StringEntity("{\'userNameOrEmailAddress\':\'" + environment.getProperty("FMS_USER_NAME") + "\', \'password\':\'" + environment.getProperty("FMS_USER_PWD") + "\'}"); 
			input.setContentType("application/json");
			headers.put("Content-Type", "application/json");
			headers.put("Abp.TenantId", environment.getProperty("TENANT_ID"));
			HttpResponse httpResponse = HttpClientUtil.postAPI(environment.getProperty("FMS_BASE_URL") + URLConstants.AUTHENTICATE_URL, input, headers);
			HttpEntity responseEntity  = httpResponse.getEntity();
			ObjectMapper objectMapper = new ObjectMapper(); 
			objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
			responseVO = objectMapper.readValue(responseEntity.getContent(), ResponseVO.class);
			authResponse = objectMapper.convertValue(responseVO.getResult(), AuthResponse.class);
		} catch (Exception e) {
			System.err.println("Error occurred in API : " + e.getMessage());
			throw e;
		}
		return authResponse;
	}

}
