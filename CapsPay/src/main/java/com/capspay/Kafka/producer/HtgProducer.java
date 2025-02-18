package com.capspay.Kafka.producer;

import com.capspay.controller.kafka.KafkaConsumerController;
import org.apache.kafka.clients.admin.AdminClientConfig;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.stereotype.Service;
import java.util.Properties;
@Service
public class HtgProducer {

    @Autowired
    KafkaTemplate<String, String> kafkaTemplate;

    @Autowired
    private KafkaConsumerController kafkaConsumerController;

    @Autowired
    Environment environment;

    public void sendHtgDetails(String message) {
        Properties props = new Properties();
        props.put(AdminClientConfig.BOOTSTRAP_SERVERS_CONFIG, environment.getProperty("BOOTSTRAP_SERVERS"));
        kafkaTemplate.send("dev-capspay-paidgross", "test123",  message);
        System.out.println("Message sent to topic '" + "dev-capspay-paidgross" + "': " + message);

        // Start the consumer only after producing a message
        kafkaConsumerController.startConsumer();
    }
}
