package com.capspay.Kafka.Config;

import org.apache.kafka.clients.consumer.ConsumerConfig;
import org.apache.kafka.clients.producer.ProducerConfig;
import org.apache.kafka.common.serialization.StringDeserializer;
import org.apache.kafka.common.serialization.StringSerializer;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.env.Environment;
import org.springframework.kafka.annotation.EnableKafka;
import org.springframework.kafka.config.ConcurrentKafkaListenerContainerFactory;
import org.springframework.kafka.core.ConsumerFactory;
import org.springframework.kafka.core.DefaultKafkaConsumerFactory;
import org.springframework.kafka.core.DefaultKafkaProducerFactory;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.kafka.core.ProducerFactory;
import org.springframework.kafka.listener.ContainerProperties;

import java.util.HashMap;
import java.util.Map;

//Disabling Kafka
//@Configuration
//@EnableKafka
public class KafkaConfig {

    private final String BOOTSTRAP_SERVER_ENV_VAR = "KAFKA_BOOTSTRAP_SERVERS";
    private final String SCHEMA_REGISTRY_ENV_VAR = "SCHEMA_REGISTRY_URL";
    private final String SECURITY_PROTOCOL_ENV_VAR = "SECURITY_PROTOCOL";
    private final String SASL_MECHANISM_ENV_VAR = "SASL_MECHANISM";
    private final String KAFKA_USERNAME_ENV_VAR = "KAFKA_USERNAME";
    private final String KAFKA_PASSWORD_ENV_VAR = "KAFKA_PASSWORD";

    @Autowired
    Environment environment;

    @Bean
    public ProducerFactory<String, String> producerFactory() {
        Map<String, Object> config = new HashMap<>();
        config.put(ProducerConfig.BOOTSTRAP_SERVERS_CONFIG, environment.getProperty(BOOTSTRAP_SERVER_ENV_VAR));
        config.put(ProducerConfig.KEY_SERIALIZER_CLASS_CONFIG, StringSerializer.class);
        config.put(ProducerConfig.VALUE_SERIALIZER_CLASS_CONFIG, StringSerializer.class);
        config.put("schema.registry.url", environment.getProperty(SCHEMA_REGISTRY_ENV_VAR));
        config.put("security.protocol", environment.getProperty(SECURITY_PROTOCOL_ENV_VAR));
        config.put("sasl.mechanism", environment.getProperty(SASL_MECHANISM_ENV_VAR));
        config.put("sasl.jaas.config", "org.apache.kafka.common.security.scram.ScramLoginModule required username="
                + environment.getProperty(KAFKA_USERNAME_ENV_VAR) + " password=" + environment.getProperty(KAFKA_PASSWORD_ENV_VAR) + ";");
        return new DefaultKafkaProducerFactory<>(config);
    }

    @Bean
    public KafkaTemplate<String, String> kafkaTemplate() {
        return new KafkaTemplate<>(producerFactory());
    }

    @Bean
    public ConsumerFactory<String, String> consumerFactory() {
        Map<String, Object> config = new HashMap<>();
        config.put(ConsumerConfig.BOOTSTRAP_SERVERS_CONFIG, environment.getProperty(BOOTSTRAP_SERVER_ENV_VAR));
        config.put(ConsumerConfig.KEY_DESERIALIZER_CLASS_CONFIG, StringDeserializer.class);
        config.put(ConsumerConfig.VALUE_DESERIALIZER_CLASS_CONFIG, StringDeserializer.class);
        config.put("schema.registry.url", environment.getProperty(SCHEMA_REGISTRY_ENV_VAR));
        config.put("security.protocol", environment.getProperty(SECURITY_PROTOCOL_ENV_VAR));
        config.put("sasl.mechanism", environment.getProperty(SASL_MECHANISM_ENV_VAR));
        config.put(ConsumerConfig.AUTO_OFFSET_RESET_CONFIG, "earliest");
        config.put("sasl.jaas.config", "org.apache.kafka.common.security.scram.ScramLoginModule required username="
                + environment.getProperty(KAFKA_USERNAME_ENV_VAR) + " password=" + environment.getProperty(KAFKA_PASSWORD_ENV_VAR) + ";");
        config.put(ConsumerConfig.REQUEST_TIMEOUT_MS_CONFIG, "60000");
        config.put(ConsumerConfig.SESSION_TIMEOUT_MS_CONFIG, "45000");
        config.put(ConsumerConfig.HEARTBEAT_INTERVAL_MS_CONFIG, "15000");
        return new DefaultKafkaConsumerFactory<>(config);
    }

    @Bean
    public ConsumerFactory<String, String> manualAckConsumerFactory() {
        Map<String, Object> config = new HashMap<>();
        config.put(ConsumerConfig.BOOTSTRAP_SERVERS_CONFIG, environment.getProperty(BOOTSTRAP_SERVER_ENV_VAR));
        config.put(ConsumerConfig.KEY_DESERIALIZER_CLASS_CONFIG, StringDeserializer.class);
        config.put(ConsumerConfig.VALUE_DESERIALIZER_CLASS_CONFIG, StringDeserializer.class);
        config.put("schema.registry.url", environment.getProperty(SCHEMA_REGISTRY_ENV_VAR));
        config.put("security.protocol", environment.getProperty(SECURITY_PROTOCOL_ENV_VAR));
        config.put("sasl.mechanism", environment.getProperty(SASL_MECHANISM_ENV_VAR));
        config.put(ConsumerConfig.AUTO_OFFSET_RESET_CONFIG, "earliest");
        config.put(ConsumerConfig.ENABLE_AUTO_COMMIT_CONFIG, "false");
        config.put("sasl.jaas.config", "org.apache.kafka.common.security.scram.ScramLoginModule required username="
                + environment.getProperty(KAFKA_USERNAME_ENV_VAR) + " password=" + environment.getProperty(KAFKA_PASSWORD_ENV_VAR) + ";");
        config.put(ConsumerConfig.REQUEST_TIMEOUT_MS_CONFIG, "60000");
        config.put(ConsumerConfig.SESSION_TIMEOUT_MS_CONFIG, "45000");
        config.put(ConsumerConfig.HEARTBEAT_INTERVAL_MS_CONFIG, "15000");
        return new DefaultKafkaConsumerFactory<>(config);
    }

    @Bean
    public ConcurrentKafkaListenerContainerFactory<String, String> kafkaListenerContainerFactory() {
        ConcurrentKafkaListenerContainerFactory<String, String> factory =
                new ConcurrentKafkaListenerContainerFactory<>();
        factory.setConsumerFactory(consumerFactory());
        factory.setConcurrency(3);
        factory.getContainerProperties().setPollTimeout(3000);
        return factory;
    }

    @Bean
    public ConcurrentKafkaListenerContainerFactory<String, String> kafkaManualAckListenerContainerFactory() {
        ConcurrentKafkaListenerContainerFactory<String, String> factory =
                new ConcurrentKafkaListenerContainerFactory<>();
        factory.setConsumerFactory(manualAckConsumerFactory());
        factory.setConcurrency(3);
        factory.getContainerProperties().setPollTimeout(3000);
        factory.getContainerProperties().setAckMode(ContainerProperties.AckMode.MANUAL_IMMEDIATE);
        return factory;
    }
}
