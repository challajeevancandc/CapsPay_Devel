package com.capspay.Kafka.consumer;

import com.capspay.processor.TimecardImportProcessor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.stereotype.Component;

@Component
public class TimecardImportConsumer {

    private static final Logger logger = LoggerFactory.getLogger(TimecardImportConsumer.class);
    private final TimecardImportProcessor processor;

    public TimecardImportConsumer(TimecardImportProcessor processor) {
        this.processor = processor;
    }

    @KafkaListener(id = "htgConsumer", topics = "dev-capspay-paidgross", groupId = "dev-capspay", autoStartup = "false")
    public void listen(String message) {
        logger.info("timecard import message Received: " + message);
        try {
            processor.processTimecardImportMessage(message);
        } catch (Exception e) {
            logger.error("error processing timecard import message: {}", e.getMessage());
        }
    }
}
