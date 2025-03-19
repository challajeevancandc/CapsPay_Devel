package com.capspay.Kafka.service;

import com.capspay.Kafka.builder.EventKeyBuilder;
import com.capspay.Kafka.mapper.EventMapper;
import com.capspay.Kafka.producer.DataSyncProducer;
import com.capspay.dto.projects.BatchDto;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

@Service
public class BatchEventProducer extends EventProducer<BatchDto> {

    public BatchEventProducer(EventKeyBuilder<BatchDto> eventKeyBuilder,
                              EventMapper<BatchDto> eventMapper,
                              ObjectMapper objectMapper,
                              DataSyncProducer producer,
                              @Value("${BATCH_DATA_SYNC_KAFKA_TOPIC:dev-capspay-data-sync}") String topic) {
        super(eventKeyBuilder, eventMapper, objectMapper, producer, topic);
    }
}
