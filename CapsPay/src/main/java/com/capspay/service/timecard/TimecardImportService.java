package com.capspay.service.timecard;

import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.dto.timecard.ImportTimecardDto;
import org.springframework.stereotype.Service;

@Service
public interface TimecardImportService {

    HourTimecardDto saveHourTimecard(ImportTimecardDto importTimecardDto) throws Exception;
}
