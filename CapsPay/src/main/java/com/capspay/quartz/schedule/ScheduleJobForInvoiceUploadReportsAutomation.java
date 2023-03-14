package com.capspay.quartz.schedule;

import org.quartz.JobExecutionContext;
import org.quartz.JobExecutionException;
import org.springframework.scheduling.quartz.QuartzJobBean;

public class ScheduleJobForInvoiceUploadReportsAutomation extends QuartzJobBean {
	 
    private AutomateInvoiceUploadReportsService automateInvoiceUploadReportsService; 
     
    @Override
    protected void executeInternal(JobExecutionContext arg0)
            throws JobExecutionException {
    	automateInvoiceUploadReportsService.processInvoiceReporstsAutomation();
    }

	public void setAutomateInvoiceUploadReportsService(AutomateInvoiceUploadReportsService automateInvoiceUploadReportsService) {
		this.automateInvoiceUploadReportsService = automateInvoiceUploadReportsService;
	}
}