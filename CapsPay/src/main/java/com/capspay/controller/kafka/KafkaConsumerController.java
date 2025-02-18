package com.capspay.controller.kafka;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.kafka.config.KafkaListenerEndpointRegistry;
import org.springframework.stereotype.Component;

@Component
public class KafkaConsumerController {

    @Autowired
    private KafkaListenerEndpointRegistry registry;

    public void startConsumer() {
        registry.getListenerContainer("htgConsumer").start();
    }

    public void stopConsumer() {
        registry.getListenerContainer("htgConsumer").stop();
    }
}
