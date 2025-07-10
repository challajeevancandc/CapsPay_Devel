package com.capspay.Kafka.service;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

@Service
public class MonitorProxy implements EventProducer<String> {

    private static final Logger logger = LoggerFactory.getLogger(MonitorProxy.class);


    private final MonitorEventProducer mountDrivesMonitorEventProducer;

    public MonitorProxy(MonitorEventProducer mountDrivesMonitorEventProducer) {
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
