package com.capspay.Kafka.consumer;

import com.capspay.dao.common.CommonDao;
import com.capspay.processor.TimecardImportProcessor;
import org.apache.commons.lang3.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.autoconfigure.condition.ConditionalOnExpression;
import org.springframework.core.env.Environment;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.kafka.support.Acknowledgment;
import org.springframework.stereotype.Component;

@Component
@ConditionalOnExpression("!('${CAPSPAY_HOUR_TIMECARD_IMPORT_TOPIC}' == null || '${CAPSPAY_HOUR_TIMECARD_IMPORT_TOPIC}' == 'capspayHourTimecardImportTopic')")
public class TimecardImportConsumer {

    private static final Logger logger = LoggerFactory.getLogger(TimecardImportConsumer.class);
    private final TimecardImportProcessor processor;
    private final CommonDao commonDao;
    private final Environment environment;

    public TimecardImportConsumer(TimecardImportProcessor processor, CommonDao commonDao, Environment environment) {
        this.processor = processor;
        this.commonDao = commonDao;
        this.environment = environment;
    }

    @KafkaListener(id = "hourTimecardImportConsumer",
            topics = "${CAPSPAY_HOUR_TIMECARD_IMPORT_TOPIC}",
            groupId = "${CAPSPAY_HOUR_TIMECARD_IMPORT_CONSUMER_GROUP}",
            containerFactory = "kafkaManualAckListenerContainerFactory")
    public void listen(String message, Acknowledgment ack) {

        ack.acknowledge();
        try {
            String userLoginType = environment.getProperty("USER_LOGIN_TYPE");

            commonDao.saveAPILog("kafka listen","ENV", "{\"loginUserType\": \"" + userLoginType + "\", \" message\": " + message + "}","");
            processor.processTimecardImportMessage(message);
        } catch (Exception e) {
            logger.error("error processing timecard import message: {}", e.getMessage());
        }
    }
}
