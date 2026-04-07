package com.capspay.Kafka.service;

import com.capspay.Kafka.builder.EventKeyBuilder;
import com.capspay.Kafka.mapper.EventMapper;
import com.capspay.Kafka.producer.DataSyncProducer;
import com.capspay.dao.common.CommonDao;
import com.capspay.dto.projects.ProjectEventDto;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;

import static com.capspay.Kafka.TopicConstants.CAPSPAY_FPS_PROJECT_TOPIC_ENV_VAR;

@Service
public class ProjectEventProducer extends AbstractEventProducer<ProjectEventDto> {

    public ProjectEventProducer(EventKeyBuilder<ProjectEventDto> eventKeyBuilder,
                                EventMapper<ProjectEventDto> eventMapper,
                                ObjectMapper objectMapper,
                                DataSyncProducer producer,
                                Environment environment,
                                CommonDao commonDao) {
        super(eventKeyBuilder,
                eventMapper,
                objectMapper,
                producer,
                environment,
                commonDao,
                CAPSPAY_FPS_PROJECT_TOPIC_ENV_VAR
        );
    }
}
