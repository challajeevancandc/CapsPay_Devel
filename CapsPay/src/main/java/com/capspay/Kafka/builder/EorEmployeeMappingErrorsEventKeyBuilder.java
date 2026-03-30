package com.capspay.Kafka.builder;

import com.capspay.Kafka.EventConstants;
import com.capspay.dto.eor.EorEmployeeEventDto;
import com.capspay.dto.eor.EorEmployeeMappingErrorsEventDto;
import org.springframework.stereotype.Component;

@Component
public class EorEmployeeMappingErrorsEventKeyBuilder implements EventKeyBuilder<EorEmployeeMappingErrorsEventDto> {

    @Override
    public String buildEventKey(EorEmployeeMappingErrorsEventDto dto) {
        return String.join(":",
                EventConstants.EOR_EMPLOYEE_MAPPING_ERRORS_VALUE,
                String.valueOf(dto.getRequestId())
        );
    }
}
