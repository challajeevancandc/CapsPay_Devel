package com.capspay.Kafka.service;

import static com.capspay.Kafka.TopicConstants.CAPSPAY_MOUNT_DRIVES_MONITOR_ENV_VAR;
import com.capspay.Kafka.builder.EventKeyBuilder;
import com.capspay.Kafka.mapper.EventMapper;
import com.capspay.Kafka.producer.DataSyncProducer;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;

@Service
public class MountDrivesMonitorEventProducer extends AbstractEventProducer<String> {

    public MountDrivesMonitorEventProducer(EventKeyBuilder<String> eventKeyBuilder,
                                           EventMapper<String> eventMapper,
                                           ObjectMapper objectMapper,
                                           DataSyncProducer producer,
                                           Environment environment) {
        super(eventKeyBuilder,
                eventMapper,
                objectMapper,
                producer,
                environment,
                CAPSPAY_MOUNT_DRIVES_MONITOR_ENV_VAR
        );
    }
}
