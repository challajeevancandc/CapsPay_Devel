package com.capspay.quartz.schedule;

import org.quartz.JobExecutionContext;
import org.quartz.JobExecutionException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.quartz.QuartzJobBean;

public class ScheduleAutoExportExperianFiles  extends QuartzJobBean {

    private static final Logger logger = LoggerFactory.getLogger(ScheduleAutoExportExperianFiles.class);

    private AutomateExperianExportFileService automateExperianExportFileService;

    @Override
    protected void executeInternal(JobExecutionContext context) throws JobExecutionException {
        try {
            automateExperianExportFileService.exportExperianGeneratedFiles();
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

    public void setAutomateExperianExportFileService(
            AutomateExperianExportFileService automateExperianExportFileService) {
        this.automateExperianExportFileService = automateExperianExportFileService;
    }
}
