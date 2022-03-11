package com.capspay.quartz.schedule;

import org.quartz.JobExecutionContext;
import org.quartz.JobExecutionException;
import org.springframework.scheduling.quartz.QuartzJobBean;

public class ScheduleAutoTimecardCreation extends QuartzJobBean{
	
	private AutomateTimecardCreationService automateTimecardCreationService;
	
	@Override
	protected void executeInternal(JobExecutionContext context) throws JobExecutionException {
		try {
			automateTimecardCreationService.createTimecards();
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			System.gc();
			Runtime.getRuntime().gc();
			 try {
				Thread.sleep(10000);
			} catch (InterruptedException e) {
				e.printStackTrace();
			}
		}
	}

	public void setAutomateTimecardCreationService(AutomateTimecardCreationService automateTimecardCreationService) {
		this.automateTimecardCreationService = automateTimecardCreationService ;
	}

}
