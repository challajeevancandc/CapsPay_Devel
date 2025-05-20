package com.capspay.processor;

import com.capspay.Kafka.producer.ExponentialBackoffRetry;
import com.capspay.dao.projects.PayrollInputDao;
import com.capspay.dto.timecard.ImportTimecardDto;
import com.capspay.model.projects.PayrollInput;
import com.capspay.service.timecard.TimecardImportService;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Service;

@Service
public class TimecardImportProcessor {

    private static final Logger logger = LoggerFactory.getLogger(TimecardImportProcessor.class);
    private final ExponentialBackoffRetry exponentialBackoffRetry;
    private final TimecardImportService timecardImportService;
    private final PayrollInputDao payrollInputDao;
    private final ObjectMapper objectMapper;

    public TimecardImportProcessor(ExponentialBackoffRetry exponentialBackoffRetry, TimecardImportService timecardImportService, ObjectMapper objectMapper, PayrollInputDao payrollInputDao) {
        this.exponentialBackoffRetry = exponentialBackoffRetry;
        this.timecardImportService = timecardImportService;
        this.payrollInputDao = payrollInputDao;
        this.objectMapper = objectMapper;
    }

    @Async
    public void processTimecardImportMessage(String message) throws Exception {
        try {
            logger.info("processing message: {}", message);
            ImportTimecardDto importTimecardDto = objectMapper.readValue(message, ImportTimecardDto.class);
            //createPayrollInput(importTimecardDto, message);
            exponentialBackoffRetry.retry(() -> {
                try {
                    return timecardImportService.saveHourTimecard(importTimecardDto);
                } catch (Exception e) {
                    throw new RuntimeException(e);
                }
            });
        } catch (Exception e) {
            logger.error("unable to process hour timecard import message: {}", e.getMessage());
            throw e;
        }
    }

    private void createPayrollInput(ImportTimecardDto importTimecardDto, String message) {
        PayrollInput payrollInput = new PayrollInput();
        payrollInput.setPayrollInput(message);
        payrollInput.setPayrollInputSource(importTimecardDto.getSource());
        payrollInput.setPackageTrackingId(importTimecardDto.getPackageTrackingId());
        payrollInput.setPayrollInputType("saveHourTimecard");
        payrollInput.setIsErrored(0);
        payrollInput.setIsProcessed(0);
        payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, importTimecardDto.getUpdateUser());
    }


}
