package com.capspay.Kafka.service;

import com.capspay.Kafka.builder.EventKeyBuilder;
import com.capspay.Kafka.mapper.EventMapper;
import com.capspay.Kafka.producer.DataSyncProducer;
import com.capspay.dto.client.ProjectDto;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

@Service
public class ProjectEventProducer extends EventProducer<ProjectDto> {

    public ProjectEventProducer(EventKeyBuilder<ProjectDto> eventKeyBuilder,
                                EventMapper<ProjectDto> eventMapper,
                                ObjectMapper objectMapper,
                                DataSyncProducer producer,
                                @Value("${PROJECT_DATA_SYNC_KAFKA_TOPIC:dev-capspay-data-sync}") String topic) {
        super(eventKeyBuilder, eventMapper, objectMapper, producer, topic);
    }
}
