package com.capspay.Kafka.service;

import com.capspay.Kafka.builder.EventKeyBuilder;
import com.capspay.Kafka.mapper.EventMapper;
import com.capspay.Kafka.producer.DataSyncProducer;
import com.capspay.dto.eor.EorEmployeeEventDto;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;

import static com.capspay.Kafka.TopicConstants.CAPSPAY_FPS_EOREMPLOYEE_TOPIC_ENV_VAR;

@Service
public class EorEmployeeEventProducer extends AbstractEventProducer<EorEmployeeEventDto> {

    public EorEmployeeEventProducer(EventKeyBuilder<EorEmployeeEventDto> eventKeyBuilder,
                                    EventMapper<EorEmployeeEventDto> eventMapper,
                                    ObjectMapper objectMapper,
                                    DataSyncProducer producer,
                                    Environment environment) {
        super(eventKeyBuilder,
                eventMapper,
                objectMapper,
                producer,
                environment,
                CAPSPAY_FPS_EOREMPLOYEE_TOPIC_ENV_VAR
        );
    }
}
