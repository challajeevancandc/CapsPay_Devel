package com.capspay.Kafka.mapper;

import com.capspay.Kafka.EventConstants;
import com.capspay.dto.projects.ProjectLocationDto;
import org.springframework.stereotype.Component;

import java.util.HashMap;
import java.util.Map;

@Component
public class ProjectLocationEventMapper implements EventMapper<ProjectLocationDto> {

    @Override
    public Map<String, Object> buildEventMap(ProjectLocationDto dto) {
        Map<String, Object> eventMap = new HashMap<>();
        eventMap.put(EventConstants.ENTITY_KEY, EventConstants.PROJECT_LOCATION_VALUE);
        eventMap.put(EventConstants.PROJECT_ID_KEY, dto.getProjectId());
        eventMap.put(EventConstants.PROJECT_LOCATION_ID_KEY, dto.getProjectLocationId());
        eventMap.put(EventConstants.PAYROLL_USER_ID_KEY, dto.getUserId());
        return eventMap;
    }
}
