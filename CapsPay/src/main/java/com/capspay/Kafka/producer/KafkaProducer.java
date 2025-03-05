package com.capspay.Kafka.producer;

import com.capspay.controller.fms.ExternalController;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.apache.kafka.clients.admin.AdminClientConfig;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.stereotype.Repository;
import org.springframework.stereotype.Service;
import org.apache.kafka.clients.producer.RecordMetadata;
import org.springframework.kafka.support.SendResult;
import org.springframework.util.concurrent.ListenableFuture;
import org.springframework.util.concurrent.ListenableFutureCallback;
import java.util.concurrent.TimeUnit;
import java.util.Properties;

@Repository
public class KafkaProducer {

    @Autowired
    KafkaTemplate<String, String> kafkaTemplate;

    @Autowired
    Environment environment;

    @Autowired
    public KafkaProducer(KafkaTemplate<String, String> kafkaTemplate) {
        this.kafkaTemplate = kafkaTemplate;
    }

    private static final Logger logger = LoggerFactory.getLogger(KafkaProducer.class);

    public void sendMessage(String key, String value, String topic) {
        if (topic == null) {
            topic = environment.getProperty("KAFKA_TOPIC");
        }
        try {
            ListenableFuture<SendResult<String, String>> future = kafkaTemplate.send(topic, key, value);
            String finalTopic = topic;
            future.addCallback(new ListenableFutureCallback<SendResult<String, String>>() {
                @Override
                public void onSuccess(SendResult<String, String> result) {
                    RecordMetadata metadata = result.getRecordMetadata();
                    logger.info("Message sent successfully to topic " + finalTopic +
                            " at partition " + metadata.partition() + " with offset " + metadata.offset());
                }

                @Override
                public void onFailure(Throwable ex) {
                    logger.error("Exception while sending message: " + ExceptionUtils.getStackTrace(ex));
                    handleFailure(finalTopic, key, value, ex);
                }
            });

        } catch (Exception e) {
            logger.error("Exception while sending message: " + ExceptionUtils.getStackTrace(e));
            handleFailure(topic, key, value, e);
        }
    }

    private void handleFailure(String topic, String key, String value, Throwable ex) {
        // Implement custom retry logic
        String dlqTopic = environment.getProperty("FAILED_MESSAGES_TOPIC");
        int maxRetries = 10;
        int delay = 2; // seconds

        for (int i = 1; i <= maxRetries; i++) {
            try {
                TimeUnit.SECONDS.sleep(delay);
                kafkaTemplate.send(topic, key, value).get();
                logger.info("Retry successful on attempt " + i);
                return;
            } catch (Exception retryEx) {
                logger.error("Retry " + i + " failed: " + ExceptionUtils.getStackTrace(retryEx));
            }
        }
        // Final failure action (e.g., store failed messages in Dead Letter Queue)
        logger.info("Failed to send message after " + maxRetries + " attempts.");
        logger.info("Sending failed message to DLQ... " + dlqTopic + " with key " + key + " and value " + value);
        kafkaTemplate.send(dlqTopic, key, value);
    }
}
