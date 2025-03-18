package com.capspay.Kafka.mapper;

import com.capspay.Kafka.EventConstants;
import com.capspay.dto.projects.BatchDto;
import org.springframework.stereotype.Component;

import java.util.HashMap;
import java.util.Map;

@Component
public class BatchEventMapper implements EventMapper<BatchDto> {

    @Override
    public Map<String, Object> buildEventMap(BatchDto dto) {
        Map<String, Object> eventMap = new HashMap<>();
        eventMap.put(EventConstants.ENTITY_KEY, EventConstants.BATCH_VALUE);
        eventMap.put(EventConstants.BATCH_ID_KEY, dto.getBatchId());
        eventMap.put(EventConstants.PROJECT_ID_KEY, dto.getProjectId());
        return eventMap;
    }
}
