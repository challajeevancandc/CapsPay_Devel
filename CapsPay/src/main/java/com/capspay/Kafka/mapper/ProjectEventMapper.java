package com.capspay.Kafka.mapper;

import com.capspay.Kafka.service.ActionType;
import com.capspay.Kafka.EventConstants;
import com.capspay.dto.client.ProjectDto;
import org.springframework.stereotype.Component;

import java.util.HashMap;
import java.util.Map;

@Component
public class ProjectEventMapper implements EventMapper<ProjectDto> {

    @Override
    public Map<String, Object> buildEventMap(ProjectDto dto, ActionType actionType) {
        Map<String, Object> eventMap = new HashMap<>();
        eventMap.put(EventConstants.ENTITY_KEY, EventConstants.PROJECT_VALUE);
        eventMap.put(EventConstants.ID_KEY, dto.getProjectId());
        eventMap.put(EventConstants.ACTION_KEY, actionType.toString());
        return eventMap;
    }
}
