package com.capspay.Kafka.mapper;

import com.capspay.Kafka.EventConstants;
import com.capspay.Kafka.service.ActionType;
import com.capspay.dto.projects.ProjectLocationEventDto;
import org.springframework.stereotype.Component;

import java.util.HashMap;
import java.util.Map;

@Component
public class ProjectLocationEventMapper implements EventMapper<ProjectLocationEventDto> {

    @Override
    public Map<String, Object> buildEventMap(ProjectLocationEventDto dto, ActionType actionType) {
        Map<String, Object> eventMap = new HashMap<>();
        eventMap.put(EventConstants.ENTITY_KEY, EventConstants.PROJECT_WORK_LOCATION_VALUE);
        eventMap.put(EventConstants.ID_KEY, dto.getProjectLocationId());
        eventMap.put(EventConstants.ACTION_KEY, actionType.toString());
        return eventMap;
    }
}
