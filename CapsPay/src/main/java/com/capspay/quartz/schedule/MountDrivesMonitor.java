package com.capspay.quartz.schedule;

import com.capspay.Kafka.service.ActionType;
import com.capspay.Kafka.service.BatchEventProducerFPSProxy;
import com.capspay.Kafka.service.MountDrivesMonitorProxy;
import com.capspay.dto.batch.BatchEventDto;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.EmailService;
import java.io.File;
import java.io.IOException;
import java.util.ResourceBundle;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;

@Component("mountDrivesMonitor")
public class MountDrivesMonitor {

    private static final Logger logger = LoggerFactory.getLogger(MountDrivesMonitor.class);

    @Autowired
    private Environment environment;

    @Autowired
    private EmailService emailService;

    @Autowired
    private MountDrivesMonitorProxy mountDrivesMonitorProxy;

    public void mountDrivesMonitor(){
        try{
           String path= environment.getProperty("MOUNT_PATH");
            File mountFolder = new File(path);
            if (!(mountFolder.exists() && mountFolder.isDirectory())) {
                sendMail("Mount paths inaccessible: " + path, "Mount Paths Inaccessible");
                mountDrivesMonitorProxy.sendEvent("Mount paths inaccessible: " + path, ActionType.CREATE);
                throw new IOException("Mount paths inaccessible: " + path);
            }
        }catch (Exception e) {
            logger.error(e.getMessage());
        }
    }


    public void sendMail(String msg, String subject){
        ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
        String serverEnvironment = resource.getString("serverEnvironment");
        String environmentName = "";
        if (!"PROD".equals(serverEnvironment)) {
            environmentName = serverEnvironment;
        }
        emailService.sendEmail(environment.getProperty("CAPSPAY_DEV_EMAIL"), null, CommonUtil.nullCheck(environmentName).isEmpty()? subject:subject + " - "+environmentName, msg);

    }

}
