/**
 * 
 */
package com.capspay.quartz.schedule;

import org.quartz.JobExecutionContext;
import org.quartz.JobExecutionException;
import org.springframework.scheduling.quartz.QuartzJobBean;

/**
 * @author ktonduru
 *
 */
public class ScheduleFundsReceivedInvoicesAutomation extends QuartzJobBean {

	private AutomateFundsReceivedInvoicesService automateFundsReceivedInvoicesService;

	@Override
	protected void executeInternal(JobExecutionContext context) throws JobExecutionException {
		try {
			automateFundsReceivedInvoicesService.processFundsReceivedInvoicesAutomation();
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

	public void setAutomateFundsReceivedInvoicesService(
			AutomateFundsReceivedInvoicesService automateFundsReceivedInvoicesService) {
		this.automateFundsReceivedInvoicesService = automateFundsReceivedInvoicesService;
	}


	

}
