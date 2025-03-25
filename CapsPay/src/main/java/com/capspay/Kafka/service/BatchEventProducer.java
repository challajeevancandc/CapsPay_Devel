package com.capspay.Kafka.service;

import com.capspay.Kafka.builder.EventKeyBuilder;
import com.capspay.Kafka.mapper.EventMapper;
import com.capspay.Kafka.producer.DataSyncProducer;
import com.capspay.dto.batch.BatchEventDto;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;

import static com.capspay.Kafka.TopicConstants.BATCH_DATA_SYNC_KAFKA_TOPIC_ENV_VAR;

@Service
public class BatchEventProducer extends EventProducer<BatchEventDto> {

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
                BATCH_DATA_SYNC_KAFKA_TOPIC_ENV_VAR
        );
    }
}
