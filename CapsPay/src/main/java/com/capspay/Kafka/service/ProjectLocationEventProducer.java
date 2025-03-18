package com.capspay.Kafka.service;

import com.capspay.Kafka.generator.EventKeyGenerator;
import com.capspay.Kafka.mapper.EventMapper;
import com.capspay.Kafka.producer.DataSyncProducer;
import com.capspay.dto.projects.ProjectLocationDto;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

@Service
public class ProjectLocationEventProducer extends EventProducer<ProjectLocationDto> {

    public ProjectLocationEventProducer(EventKeyGenerator<ProjectLocationDto> eventKeyGenerator,
                                        EventMapper<ProjectLocationDto> eventMapper,
                                        ObjectMapper objectMapper,
                                        DataSyncProducer producer,
                                        @Value("${KAFKA_TOPIC:dev-capspay-kafka}") String topic) {
        super(eventKeyGenerator, eventMapper, objectMapper, producer, topic);
    }
}
