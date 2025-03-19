package com.capspay.Kafka.builder;

import com.capspay.Kafka.EventConstants;
import com.capspay.dto.projects.ProjectLocationDto;
import org.springframework.stereotype.Component;

@Component
public class ProjectLocationEventKeyBuilder implements EventKeyBuilder<ProjectLocationDto> {

    @Override
    public String buildEventKey(ProjectLocationDto dto) {
        return String.join(":",
                EventConstants.PROJECT_LOCATION_VALUE,
                String.valueOf(dto.getProjectId()),
                String.valueOf(dto.getProjectLocationId()),
                dto.getUserId());
    }
}
