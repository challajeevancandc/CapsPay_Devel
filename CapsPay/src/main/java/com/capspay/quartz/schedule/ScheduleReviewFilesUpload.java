package com.capspay.quartz.schedule;

import org.quartz.JobExecutionContext;
import org.quartz.JobExecutionException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.quartz.QuartzJobBean;

public class ScheduleReviewFilesUpload extends QuartzJobBean{
	
	private static final Logger logger = LoggerFactory.getLogger(ScheduleAutoTimecardCreation.class);
	private ReviewFilesUploadService reviewFilesUploadService;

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
				 Thread.currentThread().interrupt();
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			}
		}
	}

	public void setReviewFilesUploadService(ReviewFilesUploadService reviewFilesUploadService) {
		this.reviewFilesUploadService = reviewFilesUploadService;
	}

}
