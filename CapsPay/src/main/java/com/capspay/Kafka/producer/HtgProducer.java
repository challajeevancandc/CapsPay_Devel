package com.capspay.Kafka.producer;

import com.capspay.controller.kafka.KafkaConsumerController;
import com.capspay.util.aws.ExternalRequestSQSConsumer;
import org.apache.kafka.clients.admin.AdminClientConfig;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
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

    private static final Logger logger = LoggerFactory.getLogger(HtgProducer.class);

    public void sendHtgDetails(String message) {
        Properties props = new Properties();
        props.put(AdminClientConfig.BOOTSTRAP_SERVERS_CONFIG, environment.getProperty("BOOTSTRAP_SERVERS"));
        kafkaTemplate.send("dev-capspay-paidgross", "test123",  message);
        logger.info("Message sent to topic '" + "dev-capspay-paidgross" + "': " + message);

        // Start the consumer only after producing a message
        //kafkaConsumerController.startConsumer("dev-capspay-paidgross", "dev-capspay");
    }
}
