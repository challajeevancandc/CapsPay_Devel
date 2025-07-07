package com.capspay.quartz.schedule;

import java.io.File;
import java.io.IOException;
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



    public void mountDrivesPing() throws IOException {
        String methodName = new Throwable().getStackTrace()[0].getMethodName();
        try{
           String path= environment.getProperty("MOUNT_PATH");
            File mountFolder = new File(path);
            if (!(mountFolder.exists() && mountFolder.isDirectory())) {
                throw new IOException("FSX Mount Deleted: " + path);
            }
        }catch (Exception e) {
            logger.error(e.getMessage());
        }
    }

}
