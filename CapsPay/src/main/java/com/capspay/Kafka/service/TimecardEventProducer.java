package com.capspay.Kafka.service;

import com.capspay.Kafka.builder.EventKeyBuilder;
import com.capspay.Kafka.mapper.EventMapper;
import com.capspay.Kafka.producer.DataSyncProducer;
import com.capspay.dto.batch.TimecardDto;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

@Service
public class TimecardEventProducer extends EventProducer<TimecardDto> {

    public TimecardEventProducer(EventKeyBuilder<TimecardDto> eventKeyBuilder,
                                 EventMapper<TimecardDto> eventMapper,
                                 ObjectMapper objectMapper,
                                 DataSyncProducer producer,
                                 @Value("${TIMECARD_DATA_SYNC_KAFKA_TOPIC:dev-capspay-data-sync-timecard}")  String topic) {
        super(eventKeyBuilder, eventMapper, objectMapper, producer, topic);
    }
}
