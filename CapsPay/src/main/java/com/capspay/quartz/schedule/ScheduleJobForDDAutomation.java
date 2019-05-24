package com.capspay.quartz.schedule;

import org.quartz.JobExecutionContext;
import org.quartz.JobExecutionException;
import org.springframework.scheduling.quartz.QuartzJobBean;

public class ScheduleJobForDDAutomation extends QuartzJobBean {
	 
    private AutomateDDService automateDDService; 
     
    @Override
    protected void executeInternal(JobExecutionContext arg0)
            throws JobExecutionException {
    	automateDDService.processDirectDepositGeneration();
    }
	
	public void setAutomateDDService(AutomateDDService automateDDService) {
		this.automateDDService = automateDDService;
	}
 
   
}