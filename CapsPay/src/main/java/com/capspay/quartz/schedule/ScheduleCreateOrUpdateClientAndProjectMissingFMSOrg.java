package com.capspay.quartz.schedule;

import org.quartz.JobExecutionContext;
import org.quartz.JobExecutionException;
import org.springframework.scheduling.quartz.QuartzJobBean;

public class ScheduleCreateOrUpdateClientAndProjectMissingFMSOrg extends QuartzJobBean {
    private AutomateCreateOrUpdateClientAndProjectMissingFMSOrg automateCreateOrUpdateClientAndProjectMissingFMSOrgService;

    @Override
    protected void executeInternal(JobExecutionContext arg0) throws JobExecutionException {
        automateCreateOrUpdateClientAndProjectMissingFMSOrgService.createOrUpdateClientAndProjectMissingFMSOrg();
    }

    public void setAutomateCreateOrUpdateClientAndProjectFMSOrgService(
            AutomateCreateOrUpdateClientAndProjectMissingFMSOrg automateCreateOrUpdateClientAndProjectMissingFMSOrgService) {
        this.automateCreateOrUpdateClientAndProjectMissingFMSOrgService = automateCreateOrUpdateClientAndProjectMissingFMSOrgService;
    }
}
