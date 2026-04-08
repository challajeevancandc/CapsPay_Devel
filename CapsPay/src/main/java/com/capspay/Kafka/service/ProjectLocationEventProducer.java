package com.capspay.Kafka.service;

import com.capspay.Kafka.builder.EventKeyBuilder;
import com.capspay.Kafka.mapper.EventMapper;
import com.capspay.Kafka.producer.DataSyncProducer;
import com.capspay.dao.common.CommonDao;
import com.capspay.dto.projects.ProjectLocationEventDto;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;

import static com.capspay.Kafka.TopicConstants.CAPSPAY_FPS_PROJECTWORKLOCATION_TOPIC_ENV_VAR;

@Service
public class ProjectLocationEventProducer extends AbstractEventProducer<ProjectLocationEventDto> {

    public ProjectLocationEventProducer(EventKeyBuilder<ProjectLocationEventDto> eventKeyBuilder,
                                        EventMapper<ProjectLocationEventDto> eventMapper,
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
                CAPSPAY_FPS_PROJECTWORKLOCATION_TOPIC_ENV_VAR
        );
    }
}