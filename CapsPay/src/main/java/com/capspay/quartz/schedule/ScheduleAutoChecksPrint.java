package com.capspay.quartz.schedule;

import org.quartz.JobExecutionContext;
import org.quartz.JobExecutionException;
import org.springframework.scheduling.quartz.QuartzJobBean;

public class ScheduleAutoChecksPrint extends QuartzJobBean{
	
	private AutomateChecksPrintService automateChecksPrintService;

	@Override
	protected void executeInternal(JobExecutionContext context) throws JobExecutionException {
		try {
			automateChecksPrintService.processAutoChecksPrint();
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

	public void setAutomateChecksPrintService(AutomateChecksPrintService automateChecksPrintService) {
		this.automateChecksPrintService = automateChecksPrintService;
	}

}
