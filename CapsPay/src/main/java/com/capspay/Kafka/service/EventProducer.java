package com.capspay.Kafka.service;

import com.capspay.Kafka.builder.EventKeyBuilder;
import com.capspay.Kafka.mapper.EventMapper;
import com.capspay.Kafka.producer.DataSyncProducer;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.util.Map;

public abstract class EventProducer<T> {

    private static final Logger logger = LoggerFactory.getLogger(EventProducer.class);

    private final EventKeyBuilder<T> eventKeyBuilder;
    private final EventMapper<T> eventMapper;
    private final ObjectMapper objectMapper;
    private final DataSyncProducer producer;
    private final String topic;

    public EventProducer(EventKeyBuilder<T> eventKeyBuilder, EventMapper<T> eventMapper, ObjectMapper objectMapper, DataSyncProducer producer, String topic) {
        this.eventKeyBuilder = eventKeyBuilder;
        this.eventMapper = eventMapper;
        this.objectMapper = objectMapper;
        this.producer = producer;
        this.topic = topic;
    }

    public void sendEvent(T dto) {
        Map<String, Object> event = eventMapper.buildEventMap(dto);
        String eventKey = eventKeyBuilder.buildEventKey(dto);
        try {
            String serializedEvent = objectMapper.writeValueAsString(event);
            producer.sendMessage(eventKey, serializedEvent, topic);
        } catch (Exception e) {
            logger.error("Notifications exception in Class : {} and Method : {} : {}", e.getStackTrace()[1].getClassName(), e.getStackTrace()[1].getMethodName(), e.getMessage());
        }
    }


}
