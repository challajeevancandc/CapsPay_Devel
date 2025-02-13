package com.capspay.controller.kafka;

import com.capspay.Kafka.producer.HtgProducer;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class KafkaProducerController {

    @Autowired
    HtgProducer htgProducer;

    @PostMapping("/kafkaController/sendHtgDetails/")
    public void sendHtgDetails(@RequestParam String message) throws Exception{
        htgProducer.sendHtgDetails(message);
    }
}
