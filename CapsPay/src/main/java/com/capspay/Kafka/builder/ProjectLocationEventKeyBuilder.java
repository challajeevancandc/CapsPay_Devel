package com.capspay.Kafka.builder;

import com.capspay.Kafka.EventConstants;
import com.capspay.dto.projects.ProjectLocationEventDto;
import org.springframework.stereotype.Component;

@Component
public class ProjectLocationEventKeyBuilder implements EventKeyBuilder<ProjectLocationEventDto> {

    @Override
    public String buildEventKey(ProjectLocationEventDto dto) {
        return String.join(":",
                EventConstants.PROJECT_WORK_LOCATION_VALUE,
                String.valueOf(dto.getProjectLocationId())
        );
    }
}
