package com.capspay.quartz.schedule;

import org.springframework.scheduling.quartz.QuartzJobBean;

import com.capspay.controller.common.CommonController;

import org.quartz.JobExecutionContext;
import org.quartz.JobExecutionException;

public class SchedulePrintedChecksUploadService extends QuartzJobBean  {
	 private CommonController commonController; 
     
	    @Override
	    protected void executeInternal(JobExecutionContext arg0)
	            throws JobExecutionException {
	    	commonController.uploadOriginalChecksToFMS();
	    }

		public void setCommonController(CommonController commonController) {
			this.commonController = commonController;
		}
}
