package com.capspay.Kafka.service;

import com.capspay.Kafka.mapper.EorEmployeeMappingErrorsEventMapper;
import com.capspay.Kafka.mapper.utils.EorEmployeeMappingErrorsAuditMapper;
import com.capspay.dto.eor.EorEmployeeMappingErrorsAuditDto;
import com.capspay.dto.eor.EorEmployeeMappingErrorsEventDto;
import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.dto.timecard.ImportTimecardDto;
import com.capspay.model.eor.EorEmployeeMappingErrorsAudit;
import org.springframework.stereotype.Service;

import java.util.UUID;

@Service
public class EorEmployeeMappingAuditService {

    private final EorEmployeeMappingErrorsEventProducerProxy eventProducer;
    private final EorEmployeeMappingAuditPersistenceService auditPersistenceService;

    public EorEmployeeMappingAuditService(
            EorEmployeeMappingErrorsEventProducerProxy eventProducer,
            EorEmployeeMappingAuditPersistenceService auditPersistenceService) {
        this.eventProducer = eventProducer;
        this.auditPersistenceService = auditPersistenceService;
    }

    public void processAndPersist(
            ImportTimecardDto importTimecardDto,
            HourTimecardDto hourTimecardDto,
            String errorMessage) {

        EorEmployeeMappingErrorsEventDto eventDto =
                EorEmployeeMappingErrorsEventMapper.toEventDto(
                        importTimecardDto,
                        UUID.randomUUID().toString(),
                        errorMessage
                );

        eventProducer.sendEvent(eventDto, ActionType.UNKNOWN);

        EorEmployeeMappingErrorsAuditDto auditDto = new EorEmployeeMappingErrorsAuditDto();
        auditDto.setRequestId(eventDto.getRequestId());
        auditDto.setTimecardHeaderId(hourTimecardDto.getTimecardHeaderId());
        auditDto.setExternalReferenceId(importTimecardDto.getExternalReferenceId());
        auditDto.setCreatedBy(importTimecardDto.getUpdateUser());

        EorEmployeeMappingErrorsAudit audit =
                EorEmployeeMappingErrorsAuditMapper.toNewEntity(auditDto, eventDto);

        auditPersistenceService.saveAudit(audit);
    }
}