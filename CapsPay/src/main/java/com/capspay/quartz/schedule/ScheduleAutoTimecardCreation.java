package com.capspay.quartz.schedule;

import org.quartz.JobExecutionContext;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.quartz.JobExecutionException;
import org.springframework.scheduling.quartz.QuartzJobBean;

public class ScheduleAutoTimecardCreation extends QuartzJobBean{
	
	private AutomateTimecardCreationService automateTimecardCreationService;
	
	private static final Logger logger = LoggerFactory.getLogger(ScheduleAutoTimecardCreation.class);
	
	@Override
	protected void executeInternal(JobExecutionContext context) throws JobExecutionException {
		try {
			automateTimecardCreationService.createTimecards();
		} catch (Exception e) {
			logger.error("Error message : " + e.getStackTrace());
		} finally {
			System.gc();
			Runtime.getRuntime().gc();
			 try {
				Thread.sleep(10000);
			} catch (InterruptedException e) {
				logger.error("Error message : " + e.getStackTrace());
			}
		}
	}

	public void setAutomateTimecardCreationService(AutomateTimecardCreationService automateTimecardCreationService) {
		this.automateTimecardCreationService = automateTimecardCreationService ;
	}

}
