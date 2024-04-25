package com.capspay.quartz.schedule;

import org.quartz.JobExecutionContext;
import org.quartz.JobExecutionException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.scheduling.quartz.QuartzJobBean;
import org.springframework.stereotype.Component;


public class ScheduleCreateOrUpdateFMSOrg extends QuartzJobBean {
    private static final Logger logger = LoggerFactory.getLogger(ScheduleCreateOrUpdateFMSOrg.class);

    private AutomateCreateOrUpdateFMSOrg automateCreateOrUpdateFMSOrg;

    @Override
    protected void executeInternal(JobExecutionContext context) throws JobExecutionException {
        try {
            automateCreateOrUpdateFMSOrg.createOrUpdateMissingFMSOrg();
        } catch (Exception e) {
          //  e.printStackTrace();
            logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
            }
    }

    public void setAutomateCreateOrUpdateFMSOrg(AutomateCreateOrUpdateFMSOrg automateCreateOrUpdateFMSOrg) {
        this.automateCreateOrUpdateFMSOrg = automateCreateOrUpdateFMSOrg;
    }
}
