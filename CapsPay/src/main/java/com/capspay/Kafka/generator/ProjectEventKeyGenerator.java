package com.capspay.Kafka.generator;

import com.capspay.Kafka.EventConstants;
import com.capspay.dto.client.ProjectDto;
import org.springframework.stereotype.Component;

@Component
public class ProjectEventKeyGenerator implements EventKeyGenerator<ProjectDto> {

    @Override
    public String buildEventKey(ProjectDto dto) {
        return String.join(":", EventConstants.PROJECT_VALUE, String.valueOf(dto.getProjectId()), dto.getUserId());
    }
}
