package com.capspay.Kafka.builder;

import com.capspay.Kafka.EventConstants;
import com.capspay.dto.eor.EorEmployeeEventDto;
import org.springframework.stereotype.Component;

@Component
public class EorEmployeeEventKeyBuilder implements EventKeyBuilder<EorEmployeeEventDto> {

    @Override
    public String buildEventKey(EorEmployeeEventDto dto) {
        return String.join(":",
                EventConstants.EOR_EMPLOYEE_VALUE,
                String.valueOf(dto.getEorEmployeeId())
        );
    }
}
