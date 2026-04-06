package com.capspay.Kafka.service;

import com.capspay.Kafka.builder.EventKeyBuilder;
import com.capspay.Kafka.mapper.EventMapper;
import com.capspay.Kafka.producer.DataSyncProducer;
import com.capspay.dao.common.CommonDao;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.core.env.Environment;

import java.util.Map;

public abstract class AbstractEventProducer<T> implements EventProducer<T> {

    private static final Logger logger = LoggerFactory.getLogger(AbstractEventProducer.class);

    private final EventKeyBuilder<T> eventKeyBuilder;
    private final EventMapper<T> eventMapper;
    private final ObjectMapper objectMapper;
    private final DataSyncProducer producer;
    private final String topic;
    private final CommonDao commonDao;

    public AbstractEventProducer(EventKeyBuilder<T> eventKeyBuilder, EventMapper<T> eventMapper, ObjectMapper objectMapper, DataSyncProducer producer, Environment environment, CommonDao commonDao, String topicEnvironmentVariableName) {
        this.eventKeyBuilder = eventKeyBuilder;
        this.eventMapper = eventMapper;
        this.objectMapper = objectMapper;
        this.producer = producer;
        this.commonDao = commonDao;
        this.topic = environment.getProperty(topicEnvironmentVariableName);
    }

    public void sendEvent(T dto, ActionType actionType) {
        Map<String, Object> event = eventMapper.buildEventMap(dto, actionType);
        String eventKey = eventKeyBuilder.buildEventKey(dto);
        try {
            String serializedEvent = objectMapper.writeValueAsString(event);
            producer.sendMessage(eventKey, serializedEvent, topic);
        } catch (Exception e) {
            StackTraceElement element = e.getStackTrace().length > 1
                    ? e.getStackTrace()[1]
                    : e.getStackTrace()[0];

            StringBuilder messageBuilder = new StringBuilder();
            messageBuilder.append("Notifications exception in Class: ")
                    .append(element.getClassName())
                    .append(" and Method: ")
                    .append(element.getMethodName())
                    .append(" : ")
                    .append(e.getMessage());

            String message = messageBuilder.toString();
            commonDao.saveAPILog("sendEvent", message, ExceptionUtils.getStackTrace(e), null);
            logger.error(message, e);
        }
    }
}