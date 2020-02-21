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
		try {
			automateCheckStubService.processCheckstubGenerateAutomation();
		} catch (Exception e) {
			e.printStackTrace();
		} finally {
			System.out.println("Inside finally block");
			System.gc();
			Runtime.getRuntime().gc();
			 try {
				Thread.sleep(10000);
			} catch (InterruptedException e) {
				e.printStackTrace();
			}
		}
	}


	public void setAutomateCheckStubService(AutomateCheckStubService automateCheckStubService) {
		this.automateCheckStubService = automateCheckStubService;
	}

}
