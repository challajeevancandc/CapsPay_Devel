package com.capspay.Kafka.mapper;

import com.capspay.Kafka.service.ActionType;
import com.capspay.Kafka.EventConstants;
import com.capspay.dto.projects.BatchDto;
import org.springframework.stereotype.Component;

import java.util.HashMap;
import java.util.Map;

@Component
public class BatchEventMapper implements EventMapper<BatchDto> {

    @Override
    public Map<String, Object> buildEventMap(BatchDto dto, ActionType actionType) {
        Map<String, Object> eventMap = new HashMap<>();
        eventMap.put(EventConstants.ENTITY_KEY, EventConstants.BATCH_VALUE);
        eventMap.put(EventConstants.ID_KEY, dto.getBatchId());
        eventMap.put(EventConstants.ACTION_KEY, actionType.toString());
        return eventMap;
    }
}
