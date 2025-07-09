package com.capspay.Kafka.service;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

@Service
public class MountDrivesMonitorProxy implements EventProducer<String> {

    private static final Logger logger = LoggerFactory.getLogger(MountDrivesMonitorProxy.class);


    private final MountDrivesMonitorEventProducer mountDrivesMonitorEventProducer;

    public MountDrivesMonitorProxy(MountDrivesMonitorEventProducer mountDrivesMonitorEventProducer) {
        this.mountDrivesMonitorEventProducer = mountDrivesMonitorEventProducer;
    }


    @Override
    public void sendEvent(String msg , ActionType actionType) {
        try {
            mountDrivesMonitorEventProducer.sendEvent(msg,actionType);
        } catch (Exception e) {
            logger.error(e.getMessage(), e);
        }
    }
}
