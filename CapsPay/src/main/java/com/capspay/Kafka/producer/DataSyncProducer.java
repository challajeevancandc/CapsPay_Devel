package com.capspay.Kafka.producer;

import org.apache.commons.lang3.exception.ExceptionUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Service;

import java.util.concurrent.ExecutionException;

@Service
public class DataSyncProducer {

    private static final Logger logger = LoggerFactory.getLogger(DataSyncProducer.class);
    private final KafkaTemplate<String, String> kafkaTemplate;
    private final ExponentialBackoffRetry exponentialBackoffRetry;

    public DataSyncProducer(KafkaTemplate<String, String> kafkaTemplate, ExponentialBackoffRetry exponentialBackoffRetry) {
        this.kafkaTemplate = kafkaTemplate;
        this.exponentialBackoffRetry = exponentialBackoffRetry;
    }

    @Async
    public void sendMessage(String key, String value, String topic) {
        try {
            logger.info("Sending message to topic {} with key {} and value {}", topic, key, value);
            exponentialBackoffRetry.retry(() -> {
                try {
                    return kafkaTemplate.send(topic, key, value).get();
                } catch (InterruptedException | ExecutionException e) {
                    throw new RuntimeException(e);
                }
            });
            logger.info("Finished Sending message to topic {} with key {} and value {}", topic, key, value);
        } catch (Exception e) {
            logger.error("Exception while sending message: {}", ExceptionUtils.getStackTrace(e));
        }
    }

}
