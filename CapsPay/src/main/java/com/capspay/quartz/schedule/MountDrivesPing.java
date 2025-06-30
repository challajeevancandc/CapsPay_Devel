package com.capspay.quartz.schedule;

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

@Component("mountDrivesPing")
public class MountDrivesPing {

    private static final Logger logger = LoggerFactory.getLogger(MountDrivesPing.class);

    @Autowired
    private Environment environment;

    @Autowired
    private EmailService emailService;



    public void mountDrivesPing() throws IOException {
        String methodName = new Throwable().getStackTrace()[0].getMethodName();
        try{
           String path= environment.getProperty("MOUNT_PATH");
            File mountFolder = new File(path);
            if (!(mountFolder.exists() && mountFolder.isDirectory())) {
                sendMail("Mount paths inaccessible: " + path, "Mount Paths Inaccessible");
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
