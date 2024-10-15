package com.capspay.quartz.schedule;

import org.quartz.JobExecutionContext;
import org.quartz.JobExecutionException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.quartz.QuartzJobBean;

public class ScheduleAutoSendEmailToCODClient extends QuartzJobBean{
	private static final Logger logger = LoggerFactory.getLogger(ScheduleAutoSendEmailToCODClient.class);
	
	private AutomateSendCODClientEmailService automateSendCODClientEmailService;
	
	@Override
	protected void executeInternal(JobExecutionContext context) throws JobExecutionException {
		try {
			automateSendCODClientEmailService.sendCODClientEmails();
		} catch (Exception e) {
			logger.error("Error message : " + e.getStackTrace());
		} finally {
			System.gc();
			Runtime.getRuntime().gc();
			 try {
				Thread.sleep(10000);
			} catch (InterruptedException e) {
				 Thread.currentThread().interrupt();
				logger.error("Error message : " + e.getStackTrace());
			}
		}
	}
	
	
	public void setAutomateSendCODClientEmailService(
			AutomateSendCODClientEmailService automateSendCODClientEmailService) {
		this.automateSendCODClientEmailService = automateSendCODClientEmailService;
	}

}
