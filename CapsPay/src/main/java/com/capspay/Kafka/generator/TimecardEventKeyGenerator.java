package com.capspay.Kafka.generator;

import com.capspay.Kafka.EventConstants;
import com.capspay.dto.batch.TimecardDto;
import org.springframework.stereotype.Component;

@Component
public class TimecardEventKeyGenerator implements EventKeyGenerator<TimecardDto> {

    @Override
    public String buildEventKey(TimecardDto dto) {
        return String.join(":",
                EventConstants.TIMECARD_VALUE,
                String.valueOf(dto.getTimecardHeaderId()),
                String.valueOf(dto.getBatchId()),
                String.valueOf(dto.getProjectEmployeeId()),
                String.valueOf(dto.getClientEmployeeId()),
                String.valueOf(dto.getEorEmployeeId())
        );
    }
}
