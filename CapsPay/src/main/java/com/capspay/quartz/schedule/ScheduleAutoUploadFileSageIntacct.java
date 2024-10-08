package com.capspay.quartz.schedule;

import org.quartz.JobExecutionContext;
import org.quartz.JobExecutionException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.quartz.QuartzJobBean;

public class ScheduleAutoUploadFileSageIntacct extends QuartzJobBean {

    private static final Logger logger = LoggerFactory.getLogger(ScheduleAutoUploadFileSageIntacct.class);

    private AutomateUploadFileSagaIntacctService automateUploadFileSagaIntacctService;

    @Override
    protected void executeInternal(JobExecutionContext context) throws JobExecutionException {
        try {
            automateUploadFileSagaIntacctService.uploadFileSagaIntacct();
        } catch (Exception e) {
            logger.error("Error message : " + e.getStackTrace());
        } finally {
            System.gc();
            Runtime.getRuntime().gc();
            try {
                Thread.sleep(10000);
            } catch (InterruptedException e) {
                Thread.currentThread().interrupt();
                logger.error("Error message : " + e.getStackTrace());
            }
        }
    }

    public void setAutomateUploadFileSagaIntacctService(
            AutomateUploadFileSagaIntacctService automateUploadFileSagaIntacctService) {
        this.automateUploadFileSagaIntacctService = automateUploadFileSagaIntacctService;
    }
}
