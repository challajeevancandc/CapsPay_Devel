package com.capspay.Kafka.mapper;

import com.capspay.Kafka.service.ActionType;
import java.util.HashMap;
import java.util.Map;
import java.util.ResourceBundle;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;

@Component
public class MountDrivesMonitorEventMapper implements EventMapper<String> {
    @Autowired
    private Environment environment;

    @Override
    public Map<String, Object> buildEventMap(String msg, ActionType actionType) {
        Map<String, Object> eventMap = new HashMap<>();
        eventMap.put("errorMessage",msg);
        Integer loginType=Integer.parseInt(environment.getProperty("USER_LOGIN_TYPE"));
        String environmentName= ResourceBundle.getBundle("buildInfo").getString("serverEnvironment");
        eventMap.put("environment",loginType!=null && loginType.compareTo(3)==0?environmentName+"-Ext":environmentName+"-Int");
        return eventMap;
    }
}
