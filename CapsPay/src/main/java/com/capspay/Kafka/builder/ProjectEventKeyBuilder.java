package com.capspay.Kafka.builder;

import com.capspay.Kafka.EventConstants;
import com.capspay.dto.projects.ProjectEventDto;
import org.springframework.stereotype.Component;

@Component
public class ProjectEventKeyBuilder implements EventKeyBuilder<ProjectEventDto> {

    @Override
    public String buildEventKey(ProjectEventDto dto) {
        return String.join(":",
                EventConstants.PROJECT_VALUE,
                String.valueOf(dto.getProjectId())
        );
    }
}
