package com.capspay.Kafka.consumer;

import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.stereotype.Component;

@Component
public class HtgConsumer {

    @KafkaListener(topics = "dev-capspay-paidgross", groupId = "dev-capspay")
    public void listen(String message) {
        System.out.println("Payment Received: " + message);
        // write the business logic to process the message
    }
}
