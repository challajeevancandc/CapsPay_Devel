package com.capspay.Kafka.service;

import com.capspay.Kafka.builder.EventKeyBuilder;
import com.capspay.Kafka.mapper.EventMapper;
import com.capspay.Kafka.producer.DataSyncProducer;
import com.capspay.dto.batch.TimecardEventDto;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;

import static com.capspay.Kafka.TopicConstants.CAPSPAY_FPS_TIMECARD_TOPIC_ENV_VAR;

@Service
public class TimecardEventProducer extends AbstractEventProducer<TimecardEventDto> {

    public TimecardEventProducer(EventKeyBuilder<TimecardEventDto> eventKeyBuilder,
                                 EventMapper<TimecardEventDto> eventMapper,
                                 ObjectMapper objectMapper,
                                 DataSyncProducer producer,
                                 Environment environment) {
        super(eventKeyBuilder,
                eventMapper,
                objectMapper,
                producer,
                environment,
                CAPSPAY_FPS_TIMECARD_TOPIC_ENV_VAR
        );
    }
}
