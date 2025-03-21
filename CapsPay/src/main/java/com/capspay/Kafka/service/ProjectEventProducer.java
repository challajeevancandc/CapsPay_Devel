package com.capspay.Kafka.service;

import com.capspay.Kafka.builder.EventKeyBuilder;
import com.capspay.Kafka.mapper.EventMapper;
import com.capspay.Kafka.producer.DataSyncProducer;
import com.capspay.dto.client.ProjectDto;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;

import static com.capspay.Kafka.TopicConstants.*;

@Service
public class ProjectEventProducer extends EventProducer<ProjectDto> {

    public ProjectEventProducer(EventKeyBuilder<ProjectDto> eventKeyBuilder,
                                EventMapper<ProjectDto> eventMapper,
                                ObjectMapper objectMapper,
                                DataSyncProducer producer,
                                Environment environment) {
        super(eventKeyBuilder,
                eventMapper,
                objectMapper,
                producer,
                environment,
                PROJECT_DATA_SYNC_KAFKA_TOPIC_ENV_VAR,
                PROJECT_DATA_SYNC_DEFAULT_KAFKA_TOPIC
        );
    }
}
