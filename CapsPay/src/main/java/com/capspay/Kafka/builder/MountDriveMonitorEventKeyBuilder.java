package com.capspay.Kafka.builder;

import org.springframework.stereotype.Component;

@Component
public class MountDriveMonitorEventKeyBuilder implements EventKeyBuilder<String> {

    /**
     * Builds the event key for Mount Drive Monitor events.
     * The key is a constant value as per the EventConstants.
     *
     * @param msg The data transfer object, which is not used in this implementation.
     * @return The event key as a string.
     */

    @Override
    public String buildEventKey(String msg) {
        return msg!=null && msg.contains("Mount paths inaccessible")?"Mount paths inaccessible":msg;
    }
}
