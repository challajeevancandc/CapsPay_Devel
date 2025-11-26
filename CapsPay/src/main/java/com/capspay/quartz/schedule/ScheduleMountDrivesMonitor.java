package com.capspay.quartz.schedule;

import org.quartz.JobExecutionContext;
import org.quartz.JobExecutionException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.quartz.QuartzJobBean;


public class ScheduleMountDrivesMonitor extends QuartzJobBean {
    private static final Logger logger = LoggerFactory.getLogger(ScheduleMountDrivesMonitor.class);

    private MountDrivesMonitor mountDrivesMonitor;



    @Override
    protected void executeInternal(JobExecutionContext context) throws JobExecutionException {
        try {
            mountDrivesMonitor.mountDrivesMonitor();
        } catch (Exception e) {
            logger.error("Error message : " + e.getMessage());
        } finally {
            System.gc();
            Runtime.getRuntime().gc();
            try {
                Thread.sleep(10000);
            } catch (InterruptedException e) {
                logger.error("Error message : " + e.getMessage());
            }
        }
    }


    public void setMountDrivesMonitor(MountDrivesMonitor mountDrivesMonitor) {
        this.mountDrivesMonitor = mountDrivesMonitor;
    }
}
