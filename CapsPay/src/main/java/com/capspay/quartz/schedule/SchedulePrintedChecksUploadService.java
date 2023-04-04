package com.capspay.quartz.schedule;

import org.springframework.scheduling.quartz.QuartzJobBean;

import com.capspay.controller.common.CommonController;

import org.quartz.JobExecutionContext;
import org.quartz.JobExecutionException;

public class SchedulePrintedChecksUploadService extends QuartzJobBean  {
	 private AutomateUploadPrintedCheckService automateUploadPrintedCheckService; 
     
	    @Override
	    protected void executeInternal(JobExecutionContext arg0)
	            throws JobExecutionException {
	    	
	    	automateUploadPrintedCheckService.uploadOriginalChecksToFMS();
			
	    }

		public void setAutomateUploadPrintedCheckService(AutomateUploadPrintedCheckService automateUploadPrintedCheckService) {
			this.automateUploadPrintedCheckService = automateUploadPrintedCheckService;
		}
}
