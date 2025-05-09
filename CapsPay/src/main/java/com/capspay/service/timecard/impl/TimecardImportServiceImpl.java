package com.capspay.service.timecard.impl;

import com.capspay.dao.projects.PayrollInputDao;
import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.dto.timecard.ImportTimecardDto;
import com.capspay.mapper.HourTimecardMapper;
import com.capspay.model.projects.PayrollInput;
import com.capspay.service.timecard.HourTimecardService;
import com.capspay.service.timecard.TimecardImportService;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Service;

@Service
public class TimecardImportServiceImpl implements TimecardImportService {

    private final HourTimecardMapper hourTimecardMapper;
    private final HourTimecardService hourTimecardService;
    private final ObjectMapper objectMapper;
    private final PayrollInputDao payrollInputDao;

    public TimecardImportServiceImpl(HourTimecardMapper hourTimecardMapper, HourTimecardService hourTimecardService, ObjectMapper objectMapper, PayrollInputDao payrollInputDao) {
        this.hourTimecardMapper = hourTimecardMapper;
        this.hourTimecardService = hourTimecardService;
        this.objectMapper = objectMapper;
        this.payrollInputDao = payrollInputDao;
    }

    @Async
    @Override
    public HourTimecardDto saveHourTimecard(String message) throws Exception {
        ImportTimecardDto importTimecardDto = objectMapper.convertValue(message, ImportTimecardDto.class);
        createPayrollInput(importTimecardDto, message);
        HourTimecardDto hourTimecardDto = hourTimecardMapper.mapToHourTimecardDto(importTimecardDto);
        return hourTimecardService.saveOrUpdateHourTimecard(hourTimecardDto);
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
