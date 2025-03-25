package com.capspay.Kafka.builder;

import com.capspay.Kafka.EventConstants;
import com.capspay.dto.batch.BatchEventDto;
import org.springframework.stereotype.Component;

@Component
public class BatchEventKeyBuilder implements EventKeyBuilder<BatchEventDto> {

    @Override
    public String buildEventKey(BatchEventDto dto) {
        return String.join(":",
                EventConstants.BATCH_VALUE,
                String.valueOf(dto.getBatchId())
        );
    }
}
