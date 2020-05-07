package com.capspay.quartz.schedule;

import org.quartz.JobExecutionContext;
import org.quartz.JobExecutionException;
import org.springframework.scheduling.quartz.QuartzJobBean;

public class ScheduleJobForInvoicePacketsAutomation extends QuartzJobBean {
	 
    private AutomateInvoicePacketsService automateInvoicePacketsService; 
     
    @Override
    protected void executeInternal(JobExecutionContext arg0)
            throws JobExecutionException {
    	automateInvoicePacketsService.processInvoiceReporstsAutomation();
    }

	public void setAutomateInvoicePacketsService(AutomateInvoicePacketsService automateInvoicePacketsService) {
		this.automateInvoicePacketsService = automateInvoicePacketsService;
	}
}