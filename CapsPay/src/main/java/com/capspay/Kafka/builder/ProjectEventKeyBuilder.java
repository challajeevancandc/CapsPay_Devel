package com.capspay.Kafka.builder;

import com.capspay.Kafka.EventConstants;
import com.capspay.dto.client.ProjectDto;
import org.springframework.stereotype.Component;

@Component
public class ProjectEventKeyBuilder implements EventKeyBuilder<ProjectDto> {

    @Override
    public String buildEventKey(ProjectDto dto) {
        return String.join(":",
                EventConstants.PROJECT_VALUE,
                String.valueOf(dto.getProjectId()),
                dto.getUserId(),
                String.valueOf(dto.getClientId())
        );
    }
}
