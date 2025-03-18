package com.capspay.Kafka.service;

import com.capspay.Kafka.generator.EventKeyGenerator;
import com.capspay.Kafka.mapper.EventMapper;
import com.capspay.Kafka.producer.DataSyncProducer;
import com.capspay.dto.client.ProjectDto;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

@Service
public class ProjectEventProducer extends EventProducer<ProjectDto> {

    public ProjectEventProducer(EventKeyGenerator<ProjectDto> eventKeyGenerator,
                                EventMapper<ProjectDto> eventMapper,
                                ObjectMapper objectMapper,
                                DataSyncProducer producer,
                                @Value("${KAFKA_TOPIC:dev-capspay-kafka}") String topic) {
        super(eventKeyGenerator, eventMapper, objectMapper, producer, topic);
    }
}
