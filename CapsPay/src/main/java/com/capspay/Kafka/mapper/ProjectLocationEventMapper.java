package com.capspay.Kafka.mapper;

import com.capspay.Kafka.service.ActionType;
import com.capspay.Kafka.EventConstants;
import com.capspay.dto.projects.ProjectLocationDto;
import org.springframework.stereotype.Component;

import java.util.HashMap;
import java.util.Map;

@Component
public class ProjectLocationEventMapper implements EventMapper<ProjectLocationDto> {

    @Override
    public Map<String, Object> buildEventMap(ProjectLocationDto dto, ActionType actionType) {
        Map<String, Object> eventMap = new HashMap<>();
        eventMap.put(EventConstants.ENTITY_KEY, EventConstants.PROJECT_WORK_LOCATION_VALUE);
        eventMap.put(EventConstants.ID_KEY, dto.getProjectId());
        eventMap.put(EventConstants.ACTION_KEY, actionType.toString());
        return eventMap;
    }
}
