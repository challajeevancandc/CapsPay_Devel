/**
 * 
 */
package com.capspay.quartz.schedule;

import org.quartz.JobExecutionContext;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.quartz.JobExecutionException;
import org.springframework.scheduling.quartz.QuartzJobBean;

/**
 * @author vyella
 *
 */
public class ScheduleCheckStubAutomation extends QuartzJobBean {

	private static final Logger logger = LoggerFactory.getLogger(ScheduleCheckStubAutomation.class);
	
	private AutomateCheckStubService automateCheckStubService;

	@Override
	protected void executeInternal(JobExecutionContext context) throws JobExecutionException {
		try {
			automateCheckStubService.processCheckstubGenerateAutomation();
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


	public void setAutomateCheckStubService(AutomateCheckStubService automateCheckStubService) {
		this.automateCheckStubService = automateCheckStubService;
	}

}
