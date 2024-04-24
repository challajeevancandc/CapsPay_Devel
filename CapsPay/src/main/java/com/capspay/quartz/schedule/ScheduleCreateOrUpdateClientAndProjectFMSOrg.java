package com.capspay.quartz.schedule;

import org.quartz.JobExecutionContext;
import org.quartz.JobExecutionException;
import org.springframework.scheduling.quartz.QuartzJobBean;

public class ScheduleCreateOrUpdateClientAndProjectFMSOrg extends QuartzJobBean {
    private AutomateCreateOrUpdateClientAndProjectFMSOrg automateCreateOrUpdateClientAndProjectFMSOrgService;

    @Override
    protected void executeInternal(JobExecutionContext arg0) throws JobExecutionException {
        automateCreateOrUpdateClientAndProjectFMSOrgService.createOrUpdateClientAndProjectFMSOrg();
    }

    public void setAutomateCreateOrUpdateClientAndProjectFMSOrgService(
            AutomateCreateOrUpdateClientAndProjectFMSOrg automateCreateOrUpdateClientAndProjectFMSOrgService) {
        this.automateCreateOrUpdateClientAndProjectFMSOrgService = automateCreateOrUpdateClientAndProjectFMSOrgService;
    }
}
