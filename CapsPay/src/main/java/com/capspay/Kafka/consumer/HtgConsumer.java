package com.capspay.Kafka.consumer;

import org.springframework.context.annotation.Lazy;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.stereotype.Component;

@Component
public class HtgConsumer {

    @KafkaListener(id = "htgConsumer", topics = "dev-capspay-paidgross", groupId = "dev-capspay", autoStartup = "false")
    public void listen(String message) {
        System.out.println("Payment Received: " + message);
    }
}
