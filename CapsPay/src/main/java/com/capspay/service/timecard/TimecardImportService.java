package com.capspay.service.timecard;

import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.dto.timecard.HourTimecardGrossDto;
import com.capspay.dto.timecard.ImportTimecardDto;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Map;

@Service
public interface TimecardImportService {

    HourTimecardDto saveHourTimecard(ImportTimecardDto importTimecardDto) throws Exception;
    Map<String, Object> validateTimecardDates(List<HourTimecardGrossDto> hourTimecardGrossList) throws Exception;

    void mapImportTimeCardEmployee(HourTimecardDto hrTmc);
}
