package com.capspay.Kafka.mapper;

import com.capspay.Kafka.EventConstants;
import com.capspay.Kafka.mapper.utils.MappingUtils;
import com.capspay.Kafka.service.ActionType;
import com.capspay.dto.eor.EorEmployeeMappingErrorsEventDto;
import com.capspay.dto.timecard.HourTimecardDto;
import org.apache.commons.lang3.StringUtils;
import org.springframework.stereotype.Component;

import java.util.HashMap;
import java.util.Map;

@Component
public class EorEmployeeMappingErrorsEventMapper implements EventMapper<EorEmployeeMappingErrorsEventDto> {

    @Override
    public Map<String, Object> buildEventMap(EorEmployeeMappingErrorsEventDto dto, ActionType actionType) {
        Map<String, Object> eventMap = new HashMap<>();
        eventMap.put(EventConstants.REQUEST_ID_KEY, dto.getRequestId());
        eventMap.put(EventConstants.ERROR_MESSAGE_KEY, dto.getErrorMessage());
        eventMap.put(EventConstants.FIRST_NAME_KEY, dto.getFirstName());
        eventMap.put(EventConstants.LAST_NAME_KEY, dto.getLastName());
        eventMap.put(EventConstants.MIDDLE_NAME_KEY, dto.getMiddleName());
        eventMap.put(EventConstants.SSN_KEY, dto.getSsn());
        eventMap.put(EventConstants.BATCH_ID_KEY, dto.getBatchId());
        eventMap.put(EventConstants.CLIENT_ALTERNATIVE_ID_KEY, dto.getClientAlternativeId());
        eventMap.put(EventConstants.EXTERNAL_REFERENCE_ID_KEY, dto.getExternalReferenceId());
        return eventMap;
    }

    public static EorEmployeeMappingErrorsEventDto toEventDto(
            HourTimecardDto source,
            String requestId,
            String errorMessage) {

        if (source == null) {
            return null;
        }

        EorEmployeeMappingErrorsEventDto target = new EorEmployeeMappingErrorsEventDto();

        target.setRequestId(MappingUtils.safeTrim(requestId));
        target.setErrorMessage(MappingUtils.safeTrim(errorMessage));
        target.setFirstName(MappingUtils.safeTrim(source.getFirstName()));
        target.setLastName(MappingUtils.safeTrim(source.getLastName()));
        target.setMiddleName(MappingUtils.safeTrim(source.getMiddleName()));
        target.setSsn(MappingUtils.safeTrim(source.getSsn()));
        target.setBatchId(MappingUtils.safeLong(source.getBatchId()));

        if (StringUtils.isNotEmpty(source.getExternalReferenceId())) {
            target.setExternalReferenceId(MappingUtils.safeTrim(source.getExternalReferenceId()));
        } else if (StringUtils.isNotEmpty(source.getTimeCardTrackingId())) {
            target.setExternalReferenceId(MappingUtils.safeTrim(source.getTimeCardTrackingId()));
        } else {
            target.setExternalReferenceId("N/A");
        }

        target.setExternalReferenceId(MappingUtils.safeTrim(source.getExternalReferenceId()));
        target.setClientAlternativeId(MappingUtils.safeInteger(source.getClientEmployeeAlternateID()));

        return target;
    }
}