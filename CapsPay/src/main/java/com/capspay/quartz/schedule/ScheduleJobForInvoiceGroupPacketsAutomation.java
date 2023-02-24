package com.capspay.quartz.schedule;

import org.quartz.JobExecutionContext;
import org.quartz.JobExecutionException;
import org.springframework.scheduling.quartz.QuartzJobBean;

public class ScheduleJobForInvoiceGroupPacketsAutomation extends QuartzJobBean {
	 
    private AutomateInvoiceGroupPacketsService automateInvoiceGroupPacketsService; 
     
    @Override
    protected void executeInternal(JobExecutionContext arg0)
            throws JobExecutionException {
    	automateInvoiceGroupPacketsService.processInvoiceReporstsAutomation();
    }

	public void setAutomateInvoiceGroupPacketsService(AutomateInvoiceGroupPacketsService automateInvoiceGroupPacketsService) {
		this.automateInvoiceGroupPacketsService = automateInvoiceGroupPacketsService;
	}
}