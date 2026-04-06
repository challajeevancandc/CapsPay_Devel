package com.capspay.Kafka.service;

import static com.capspay.Kafka.TopicConstants.CAPSPAY_MONITOR_ENV_VAR;
import com.capspay.Kafka.builder.EventKeyBuilder;
import com.capspay.Kafka.mapper.EventMapper;
import com.capspay.Kafka.producer.DataSyncProducer;
import com.capspay.dao.common.CommonDao;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;

@Service
public class MonitorEventProducer extends AbstractEventProducer<String> {

    public MonitorEventProducer(EventKeyBuilder<String> eventKeyBuilder,
                                EventMapper<String> eventMapper,
                                ObjectMapper objectMapper,
                                DataSyncProducer producer,
                                Environment environment,
                                CommonDao commonDao) {
        super(eventKeyBuilder,
                eventMapper,
                objectMapper,
                producer,
                environment,
                commonDao,
                CAPSPAY_MONITOR_ENV_VAR
        );
    }
}