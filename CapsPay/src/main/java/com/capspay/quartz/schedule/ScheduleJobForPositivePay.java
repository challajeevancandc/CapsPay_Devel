package com.capspay.quartz.schedule;

import org.quartz.JobExecutionContext;
import org.quartz.JobExecutionException;
import org.springframework.scheduling.quartz.QuartzJobBean;

public class ScheduleJobForPositivePay extends QuartzJobBean {
	
	private AutomatePositivePayService automatePositivePayService;

	@Override
	protected void executeInternal(JobExecutionContext context) throws JobExecutionException {
		automatePositivePayService.processPositivePayDataAutomation();
	}

	public void setAutomatePositivePayService(AutomatePositivePayService automatePositivePayService) {
		this.automatePositivePayService = automatePositivePayService;
	}

}
