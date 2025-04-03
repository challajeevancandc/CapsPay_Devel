package com.capspay.Kafka.builder;

import com.capspay.Kafka.EventConstants;
import com.capspay.dto.batch.TimecardEventDto;
import org.springframework.stereotype.Component;

@Component
public class TimecardEventKeyBuilder implements EventKeyBuilder<TimecardEventDto> {

    @Override
    public String buildEventKey(TimecardEventDto dto) {
        return String.join(":",
                EventConstants.TIMECARD_VALUE,
                String.valueOf(dto.getTimecardHeaderId())
        );
    }
}
