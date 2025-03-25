package com.capspay.Kafka.mapper;

import com.capspay.Kafka.EventConstants;
import com.capspay.Kafka.service.ActionType;
import com.capspay.dto.batch.BatchEventDto;
import org.springframework.stereotype.Component;

import java.util.HashMap;
import java.util.Map;

@Component
public class BatchEventMapper implements EventMapper<BatchEventDto> {

    @Override
    public Map<String, Object> buildEventMap(BatchEventDto dto, ActionType actionType) {
        Map<String, Object> eventMap = new HashMap<>();
        eventMap.put(EventConstants.ENTITY_KEY, EventConstants.BATCH_VALUE);
        eventMap.put(EventConstants.ID_KEY, dto.getBatchId());
        eventMap.put(EventConstants.ACTION_KEY, actionType.toString());
        return eventMap;
    }
}
