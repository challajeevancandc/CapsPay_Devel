package com.capspay.quartz.schedule;

import org.quartz.JobExecutionContext;
import org.quartz.JobExecutionException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.quartz.QuartzJobBean;


public class ScheduleMountDrivesPing extends QuartzJobBean {
    private static final Logger logger = LoggerFactory.getLogger(ScheduleMountDrivesPing.class);

    private MountDrivesPing mountDrivesPing;


    public void setMountDrivesPing(MountDrivesPing mountDrivesPing) {
        this.mountDrivesPing = mountDrivesPing;
    }

    @Override
    protected void executeInternal(JobExecutionContext context) throws JobExecutionException {
        try {
            mountDrivesPing.mountDrivesPing();
        } catch (Exception e) {
            logger.error("Error message : " + e.getStackTrace());
        } finally {
            System.gc();
            Runtime.getRuntime().gc();
            try {
                Thread.sleep(10000);
            } catch (InterruptedException e) {
                logger.error("Error message : " + e.getStackTrace());
            }
        }
    }


}
