package com.capspay.Kafka.service;

import com.capspay.Kafka.builder.EventKeyBuilder;
import com.capspay.Kafka.mapper.EventMapper;
import com.capspay.Kafka.producer.DataSyncProducer;
import com.capspay.dto.batch.BatchEventDto;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;

import static com.capspay.Kafka.TopicConstants.CAPSPAY_FPS_BATCH_TOPIC_ENV_VAR;

@Service
public class BatchEventProducer extends AbstractEventProducer<BatchEventDto> {

    public BatchEventProducer(EventKeyBuilder<BatchEventDto> eventKeyBuilder,
                              EventMapper<BatchEventDto> eventMapper,
                              ObjectMapper objectMapper,
                              DataSyncProducer producer,
                              Environment environment) {
        super(eventKeyBuilder,
                eventMapper,
                objectMapper,
                producer,
                environment,
                CAPSPAY_FPS_BATCH_TOPIC_ENV_VAR
        );
    }
}
