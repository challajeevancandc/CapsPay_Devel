package com.capspay.Kafka.service;

import com.capspay.Kafka.builder.EventKeyBuilder;
import com.capspay.Kafka.mapper.EventMapper;
import com.capspay.Kafka.producer.DataSyncProducer;
import com.capspay.dto.batch.TimecardDto;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;

import static com.capspay.Kafka.TopicConstants.TIMECARD_DATA_SYNC_DEFAULT_KAFKA_TOPIC;
import static com.capspay.Kafka.TopicConstants.TIMECARD_DATA_SYNC_KAFKA_TOPIC_ENV_VAR;

@Service
public class TimecardEventProducer extends EventProducer<TimecardDto> {

    public TimecardEventProducer(EventKeyBuilder<TimecardDto> eventKeyBuilder,
                                 EventMapper<TimecardDto> eventMapper,
                                 ObjectMapper objectMapper,
                                 DataSyncProducer producer,
                                 Environment environment) {
        super(eventKeyBuilder,
                eventMapper,
                objectMapper,
                producer,
                environment,
                TIMECARD_DATA_SYNC_KAFKA_TOPIC_ENV_VAR,
                TIMECARD_DATA_SYNC_DEFAULT_KAFKA_TOPIC
        );
    }
}
