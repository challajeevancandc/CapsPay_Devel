package com.capspay.Kafka.mapper;

import com.capspay.Kafka.EventConstants;
import com.capspay.Kafka.service.ActionType;
import com.capspay.dto.eor.EorEmployeeEventDto;
import org.springframework.stereotype.Component;

import java.util.HashMap;
import java.util.Map;

@Component
public class EorEmployeeEventMapper implements EventMapper<EorEmployeeEventDto> {

    @Override
    public Map<String, Object> buildEventMap(EorEmployeeEventDto dto, ActionType actionType) {
        Map<String, Object> eventMap = new HashMap<>();
        eventMap.put(EventConstants.ENTITY_KEY, EventConstants.EOR_EMPLOYEE_VALUE);
        eventMap.put(EventConstants.ID_KEY, dto.getEorEmployeeId());
        eventMap.put(EventConstants.ACTION_KEY, actionType.toString());
        return eventMap;
    }
}
