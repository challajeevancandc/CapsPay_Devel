package com.capspay.quartz.schedule;

import org.quartz.JobExecutionContext;
import org.quartz.JobExecutionException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.quartz.QuartzJobBean;

public class ScheduleCreateOrUpdateClientAndProjectMissingFMSOrg extends QuartzJobBean {
    private static final Logger logger = LoggerFactory.getLogger(ScheduleCreateOrUpdateClientAndProjectMissingFMSOrg.class);
    private AutomateCreateOrUpdateClientAndProjectMissingFMSOrg automateCreateOrUpdateClientAndProjectMissingFMSOrg;

    @Override
    protected void executeInternal(JobExecutionContext arg0) throws JobExecutionException {
        try {
            automateCreateOrUpdateClientAndProjectMissingFMSOrg.createOrUpdateClientAndProjectMissingFMSOrg();
        } catch (Exception e) {
          //  e.printStackTrace();
            logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());

        }
    }

    public void setAutomateCreateOrUpdateClientAndProjectFMSOrgService(
            AutomateCreateOrUpdateClientAndProjectMissingFMSOrg automateCreateOrUpdateClientAndProjectMissingFMSOrg) {
        this.automateCreateOrUpdateClientAndProjectMissingFMSOrg = automateCreateOrUpdateClientAndProjectMissingFMSOrg;
    }
}
