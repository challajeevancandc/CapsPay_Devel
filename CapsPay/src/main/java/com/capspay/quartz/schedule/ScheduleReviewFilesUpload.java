package com.capspay.quartz.schedule;

import org.quartz.JobExecutionContext;
import org.quartz.JobExecutionException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.scheduling.quartz.QuartzJobBean;
import org.springframework.stereotype.Component;

public class ScheduleReviewFilesUpload extends QuartzJobBean{
	
	private static final Logger logger = LoggerFactory.getLogger(ScheduleAutoTimecardCreation.class);
	private ReviewFilesUploadService reviewFilesUploadService;
	private AutomationFMSFilesUploadService automationFMSFilesUploadService;
	
	@Override
	protected void executeInternal(JobExecutionContext context) throws JobExecutionException {
		try {
			reviewFilesUploadService.uploadFiles();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		} finally {
			System.gc();
			Runtime.getRuntime().gc();
			 try {
				Thread.sleep(10000);
			} catch (InterruptedException e) {
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			}
		}
		try {
			automationFMSFilesUploadService.uploadFilesToFMS();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		} finally {
			System.gc();
			Runtime.getRuntime().gc();
		}
	}

	public void setReviewFilesUploadService(ReviewFilesUploadService reviewFilesUploadService) {
		this.reviewFilesUploadService = reviewFilesUploadService;
	}

    public void setAutomationFMSFilesUploadService(AutomationFMSFilesUploadService automationFMSFilesUploadService) {
        this.automationFMSFilesUploadService = automationFMSFilesUploadService;
    }
}
