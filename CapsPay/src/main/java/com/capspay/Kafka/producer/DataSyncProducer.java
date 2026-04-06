package com.capspay.Kafka.producer;

import com.capspay.dao.common.CommonDao;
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
    private final CommonDao commonDao;

    public DataSyncProducer(KafkaTemplate<String, String> kafkaTemplate, ExponentialBackoffRetry exponentialBackoffRetry, CommonDao commonDao) {
        this.kafkaTemplate = kafkaTemplate;
        this.exponentialBackoffRetry = exponentialBackoffRetry;
        this.commonDao = commonDao;
    }

    @Async
    public void sendMessage(String key, String value, String topic) throws Exception {
        logger.info("Sending message to topic {} with key {} and value {}", topic, key, value);
        exponentialBackoffRetry.retry(() -> {
            try {
                return kafkaTemplate.send(topic, key, value).get();
            } catch (InterruptedException | ExecutionException e) {
                StringBuilder logMessage = new StringBuilder();
                logMessage.append("Error in DataSyncProducer.sendMessage(topic=").append(topic)
                        .append(" | key=").append(key)
                        .append(" | value=").append(value)
                        .append(")");
                logger.error("Send message exception in topic {} and key {} : {}", topic, key, e.getMessage());
                commonDao.saveAPILog("sendMessage", logMessage.toString(), ExceptionUtils.getStackTrace(e), null);
                throw new RuntimeException(e);
            }
        });
        logger.info("Finished Sending message to topic {} with key {} and value {}", topic, key, value);
    }
}