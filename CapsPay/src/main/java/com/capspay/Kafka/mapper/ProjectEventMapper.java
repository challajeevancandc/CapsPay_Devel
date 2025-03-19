package com.capspay.Kafka.mapper;

import com.capspay.Kafka.EventConstants;
import com.capspay.dto.client.ProjectDto;
import org.springframework.stereotype.Component;

import java.util.HashMap;
import java.util.Map;

@Component
public class ProjectEventMapper implements EventMapper<ProjectDto> {

    @Override
    public Map<String, Object> buildEventMap(ProjectDto dto) {
        Map<String, Object> eventMap = new HashMap<>();
        eventMap.put(EventConstants.ENTITY_KEY, EventConstants.PROJECT_VALUE);
        eventMap.put(EventConstants.PROJECT_ID_KEY, dto.getProjectId());
        eventMap.put(EventConstants.USER_ID_KEY, dto.getUserId());
        eventMap.put(EventConstants.CLIENT_ID_KEY, dto.getClientId());
        return eventMap;
    }
}
