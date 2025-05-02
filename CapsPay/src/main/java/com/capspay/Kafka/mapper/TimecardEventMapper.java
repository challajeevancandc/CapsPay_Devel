package com.capspay.Kafka.mapper;

import com.capspay.Kafka.EventConstants;
import com.capspay.Kafka.service.ActionType;
import com.capspay.dto.batch.TimecardEventDto;
import org.springframework.stereotype.Component;

import java.util.HashMap;
import java.util.Map;

@Component
public class TimecardEventMapper implements EventMapper<TimecardEventDto> {

    @Override
    public Map<String, Object> buildEventMap(TimecardEventDto dto, ActionType actionType) {
        Map<String, Object> eventMap = new HashMap<>();
        eventMap.put(EventConstants.ENTITY_KEY, EventConstants.TIMECARD_VALUE);
        eventMap.put(EventConstants.ID_KEY, dto.getTimecardHeaderId());
        eventMap.put(EventConstants.ACTION_KEY, actionType.toString());
        return eventMap;
    }
}
