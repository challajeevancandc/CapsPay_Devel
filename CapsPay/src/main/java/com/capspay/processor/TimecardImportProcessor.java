package com.capspay.processor;

import com.capspay.Kafka.producer.ExponentialBackoffRetry;
import com.capspay.service.timecard.TimecardImportService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Service;

@Service
public class TimecardImportProcessor {

    private static final Logger logger = LoggerFactory.getLogger(TimecardImportProcessor.class);
    private final ExponentialBackoffRetry exponentialBackoffRetry;
    private final TimecardImportService timecardImportService;

    public TimecardImportProcessor(ExponentialBackoffRetry exponentialBackoffRetry, TimecardImportService timecardImportService) {
        this.exponentialBackoffRetry = exponentialBackoffRetry;
        this.timecardImportService = timecardImportService;
    }

    @Async
    public void processTimecardImportMessage(String message) throws Exception {
        logger.info("processing message: {}", message);
        exponentialBackoffRetry.retry(() -> {
            try {
                return timecardImportService.saveHourTimecard(message);
            } catch (Exception e) {
                throw new RuntimeException(e);
            }
        });
        logger.info("Finished processing message {}", message);
    }


}
