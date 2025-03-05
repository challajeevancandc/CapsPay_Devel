package com.capspay.Kafka.consumer;

import com.capspay.util.aws.ExternalRequestSQSConsumer;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.context.annotation.Lazy;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.stereotype.Component;

@Component
public class HtgConsumer {

    private static final Logger logger = LoggerFactory.getLogger(HtgConsumer.class);

    @KafkaListener(id = "htgConsumer", topics = "dev-capspay-paidgross", groupId = "dev-capspay", autoStartup = "false")
    public void listen(String message) {
        logger.info("Payment Received: " + message);
    }
}
