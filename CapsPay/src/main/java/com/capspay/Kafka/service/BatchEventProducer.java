package com.capspay.Kafka.service;

import com.capspay.Kafka.builder.EventKeyBuilder;
import com.capspay.Kafka.mapper.EventMapper;
import com.capspay.Kafka.producer.DataSyncProducer;
import com.capspay.dto.projects.BatchDto;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;

import static com.capspay.Kafka.TopicConstants.*;

@Service
public class BatchEventProducer extends EventProducer<BatchDto> {

    public BatchEventProducer(EventKeyBuilder<BatchDto> eventKeyBuilder,
                              EventMapper<BatchDto> eventMapper,
                              ObjectMapper objectMapper,
                              DataSyncProducer producer,
                              Environment environment) {
        super(eventKeyBuilder,
                eventMapper,
                objectMapper,
                producer,
                environment,
                BATCH_DATA_SYNC_KAFKA_TOPIC_ENV_VAR,
                BATCH_DATA_SYNC_DEFAULT_KAFKA_TOPIC
        );
    }
}
