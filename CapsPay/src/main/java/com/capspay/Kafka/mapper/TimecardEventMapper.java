package com.capspay.Kafka.mapper;

import com.capspay.Kafka.EventConstants;
import com.capspay.dto.batch.TimecardDto;
import org.springframework.stereotype.Component;

import java.util.HashMap;
import java.util.Map;

@Component
public class TimecardEventMapper implements EventMapper<TimecardDto> {

    @Override
    public Map<String, Object> buildEventMap(TimecardDto dto) {
        Map<String, Object> eventMap = new HashMap<>();
        eventMap.put(EventConstants.ENTITY_KEY, EventConstants.TIMECARD_VALUE);
        eventMap.put(EventConstants.TIMECARD_HEADER_ID_KEY, dto.getTimecardHeaderId());
        eventMap.put(EventConstants.BATCH_ID_KEY, dto.getBatchId());
        eventMap.put(EventConstants.PROJECT_EMPLOYEE_ID_KEY, dto.getProjectEmployeeId());
        eventMap.put(EventConstants.CLIENT_EMPLOYEE_ID_KEY, dto.getClientEmployeeId());
        eventMap.put(EventConstants.EOR_EMPLOYEE_ID_KEY, dto.getEorEmployeeId());
        return eventMap;
    }
}
