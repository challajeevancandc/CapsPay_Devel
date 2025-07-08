package com.capspay.quartz.schedule;

import org.quartz.JobExecutionContext;
import org.quartz.JobExecutionException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.quartz.QuartzJobBean;

public class ScheduleJobForExcelImportExceptions extends QuartzJobBean {

    private AutomateExcelImportExceptions automateExcelImportExceptions;
    private static final Logger logger = LoggerFactory.getLogger(ScheduleJobForExcelImportExceptions.class);

    protected void executeInternal(JobExecutionContext context) throws JobExecutionException {
        try {
            automateExcelImportExceptions.generateExcelImportExceptions();
        } catch (Exception e) {
            logger.error("automateExcelImportExceptions Error message : " + e.getStackTrace());
        }
    }
    public void setAutomateExcelImportExceptions(AutomateExcelImportExceptions automateExcelImportExceptions) {
        this.automateExcelImportExceptions = automateExcelImportExceptions;
    }

}
