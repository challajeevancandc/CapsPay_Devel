/**
 * 
 */
package com.capspay.quartz.schedule;

import org.quartz.JobExecutionContext;
import org.quartz.JobExecutionException;
import org.springframework.scheduling.quartz.QuartzJobBean;

/**
 * @author vyella
 *
 */
public class ScheduleCheckStubAutomation extends QuartzJobBean {
	
	private AutomateCheckStubService automateCheckStubService;

	@Override
	protected void executeInternal(JobExecutionContext context) throws JobExecutionException {
		automateCheckStubService.processCheckstubGenerateAutomation(null);
	}

	
	public void setAutomateCheckStubService(AutomateCheckStubService automateCheckStubService) {
		this.automateCheckStubService = automateCheckStubService;
	}
}
