package com.capspay.service.timecard;

import com.capspay.dto.timecard.HourTimecardDto;
import org.springframework.stereotype.Service;

@Service
public interface TimecardImportService {

    HourTimecardDto saveHourTimecard(String message) throws Exception;
}
