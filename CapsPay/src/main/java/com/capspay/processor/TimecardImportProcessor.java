package com.capspay.processor;

import com.capspay.Kafka.producer.ExponentialBackoffRetry;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.projects.PayrollInputDao;
import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.dto.timecard.ImportTimecardDto;
import com.capspay.model.projects.PayrollInput;
import com.capspay.service.timecard.TimecardImportService;
import com.capspay.utils.CommonUtil;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.apache.commons.lang.exception.ExceptionUtils;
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
    private final CommonDao commonDao;

    public TimecardImportProcessor(ExponentialBackoffRetry exponentialBackoffRetry, TimecardImportService timecardImportService, ObjectMapper objectMapper, PayrollInputDao payrollInputDao, CommonDao commonDao ) {
        this.exponentialBackoffRetry = exponentialBackoffRetry;
        this.timecardImportService = timecardImportService;
        this.payrollInputDao = payrollInputDao;
        this.objectMapper = objectMapper;
        this.commonDao = commonDao;
    }

    @Async
    public void processTimecardImportMessage(String message) throws Exception {
        PayrollInput payrollInput = new PayrollInput();
        ImportTimecardDto importTimecardDto = new ImportTimecardDto();
        try {
            payrollInput = createPayrollInput(importTimecardDto, message);
            importTimecardDto = objectMapper.readValue(message, ImportTimecardDto.class);

            payrollInput.setPayrollInputSource(importTimecardDto.getSource());
            payrollInput.setPackageTrackingId(importTimecardDto.getPackageTrackingId());
            payrollInput.setBatchId(CommonUtil.nullCheck(importTimecardDto.getBatchId()) == 0 ? null : Long.valueOf(importTimecardDto.getBatchId()));
            payrollInput.setEorEmployeeId(CommonUtil.nullCheck(importTimecardDto.getEorEmployeeId()) == 0 ? null : importTimecardDto.getEorEmployeeId());


            ImportTimecardDto finalImportTimecardDto = importTimecardDto;
            PayrollInput finalPayrollInput = payrollInput;
            exponentialBackoffRetry.retry(() -> {
                try {
                    HourTimecardDto hourTimecard = new HourTimecardDto();
                    hourTimecard =  timecardImportService.saveHourTimecard(finalImportTimecardDto);
                    finalPayrollInput.setIsProcessed(1);
                    finalPayrollInput.setPayrollInputSent(objectMapper.writeValueAsString(hourTimecard));
                    payrollInputDao.saveOrUpdatePayrollInput(finalPayrollInput, finalImportTimecardDto.getUpdateUser());
                    return hourTimecard;
                } catch (Exception e) {
                    finalPayrollInput.setIsErrored(1);
                    finalPayrollInput.setException(ExceptionUtils.getStackTrace(e));
                    payrollInputDao.saveOrUpdatePayrollInput(finalPayrollInput, finalImportTimecardDto.getUpdateUser());
                    throw new RuntimeException(e);
                }

            });
        } catch (Exception e) {
            commonDao.saveAPILog("processTimecardImportMessage", "Exception", ExceptionUtils.getStackTrace(e), null);
            payrollInput.setIsErrored(1);
            payrollInput.setException(ExceptionUtils.getStackTrace(e));
            payrollInputDao.saveOrUpdatePayrollInput(payrollInput, importTimecardDto.getUpdateUser());
            throw e;
        }
    }

    private PayrollInput createPayrollInput(ImportTimecardDto importTimecardDto, String message) {
        PayrollInput payrollInput = new PayrollInput();
        payrollInput.setPayrollInput(message);
        payrollInput.setPayrollInputSource(importTimecardDto.getSource());
        payrollInput.setPackageTrackingId(importTimecardDto.getPackageTrackingId());
        payrollInput.setPayrollInputType("ImportHourTimecard");
        payrollInput.setIsErrored(0);
        payrollInput.setIsProcessed(0);
        payrollInput = payrollInputDao.saveOrUpdatePayrollInput(payrollInput, importTimecardDto.getUpdateUser());
        return payrollInput;
    }
}
