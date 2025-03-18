package com.capspay.Kafka.generator;

import com.capspay.Kafka.EventConstants;
import com.capspay.dto.projects.BatchDto;
import org.springframework.stereotype.Component;

@Component
public class BatchEventKeyGenerator implements EventKeyGenerator<BatchDto> {

    @Override
    public String buildEventKey(BatchDto dto) {
        return String.join(":", EventConstants.BATCH_VALUE, String.valueOf(dto.getBatchId()), String.valueOf(dto.getProjectId()));
    }
}
