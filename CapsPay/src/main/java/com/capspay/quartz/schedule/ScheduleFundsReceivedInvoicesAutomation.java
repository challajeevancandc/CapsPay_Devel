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
 * @author ktonduru
 *
 */
public class ScheduleFundsReceivedInvoicesAutomation extends QuartzJobBean {

	private static final Logger logger = LoggerFactory.getLogger(ScheduleFundsReceivedInvoicesAutomation.class);
	
	private AutomateFundsReceivedInvoicesService automateFundsReceivedInvoicesService;

	@Override
	protected void executeInternal(JobExecutionContext context) throws JobExecutionException {
		try {
			automateFundsReceivedInvoicesService.processFundsReceivedInvoicesAutomation();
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

	public void setAutomateFundsReceivedInvoicesService(
			AutomateFundsReceivedInvoicesService automateFundsReceivedInvoicesService) {
		this.automateFundsReceivedInvoicesService = automateFundsReceivedInvoicesService;
	}


	

}
