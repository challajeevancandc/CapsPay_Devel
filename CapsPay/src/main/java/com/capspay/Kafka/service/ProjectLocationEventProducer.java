package com.capspay.Kafka.service;

import com.capspay.Kafka.builder.EventKeyBuilder;
import com.capspay.Kafka.mapper.EventMapper;
import com.capspay.Kafka.producer.DataSyncProducer;
import com.capspay.dto.projects.ProjectLocationDto;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

@Service
public class ProjectLocationEventProducer extends EventProducer<ProjectLocationDto> {

    public ProjectLocationEventProducer(EventKeyBuilder<ProjectLocationDto> eventKeyBuilder,
                                        EventMapper<ProjectLocationDto> eventMapper,
                                        ObjectMapper objectMapper,
                                        DataSyncProducer producer,
                                        @Value("${PROJECT_LOCATION_DATA_SYNC_KAFKA_TOPIC:dev-capspay-data-sync}") String topic) {
        super(eventKeyBuilder, eventMapper, objectMapper, producer, topic);
    }
}
