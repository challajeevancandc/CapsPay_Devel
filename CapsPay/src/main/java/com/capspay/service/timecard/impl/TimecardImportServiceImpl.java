package com.capspay.service.timecard.impl;

import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.dto.timecard.ImportTimecardDto;
import com.capspay.mapper.HourTimecardMapper;
import com.capspay.service.timecard.HourTimecardService;
import com.capspay.service.timecard.TimecardImportService;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Service;

@Service
public class TimecardImportServiceImpl implements TimecardImportService {

    private final HourTimecardMapper hourTimecardMapper;
    private final HourTimecardService hourTimecardService;

    public TimecardImportServiceImpl(HourTimecardMapper hourTimecardMapper, HourTimecardService hourTimecardService) {
        this.hourTimecardMapper = hourTimecardMapper;
        this.hourTimecardService = hourTimecardService;
    }

    @Override
    @Async
    public HourTimecardDto saveHourTimecard(ImportTimecardDto importTimecardDto) {
        HourTimecardDto hourTimecardDto = hourTimecardMapper.mapToHourTimecardDto(importTimecardDto);
        try {
            return hourTimecardService.saveOrUpdateHourTimecard(hourTimecardDto);
        } catch (Exception e) {
            //TODO: review
        }
        return null;
    }
}
