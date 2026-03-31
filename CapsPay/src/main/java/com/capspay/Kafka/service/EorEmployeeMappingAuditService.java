package com.capspay.Kafka.service;

import com.capspay.Kafka.mapper.EorEmployeeMappingErrorsEventMapper;
import com.capspay.Kafka.mapper.utils.EorEmployeeMappingErrorsAuditMapper;
import com.capspay.dto.eor.EorEmployeeMappingErrorsAuditDto;
import com.capspay.dto.eor.EorEmployeeMappingErrorsEventDto;
import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.model.eor.EorEmployeeMappingErrorsAudit;
import com.capspay.service.batch.TimecardService;
import org.apache.commons.lang3.StringUtils;
import org.springframework.stereotype.Service;

import java.util.UUID;

@Service
public class EorEmployeeMappingAuditService {

    private final EorEmployeeMappingErrorsEventProducerProxy eventProducer;
    private final EorEmployeeMappingAuditPersistenceService auditPersistenceService;
    private final TimecardService timecardService;

    public EorEmployeeMappingAuditService(
            EorEmployeeMappingErrorsEventProducerProxy eventProducer,
            EorEmployeeMappingAuditPersistenceService auditPersistenceService,
            TimecardService timecardService) {
        this.eventProducer = eventProducer;
        this.auditPersistenceService = auditPersistenceService;
        this.timecardService = timecardService;
    }

    public void processAndPersist(HourTimecardDto hourTimecardDto, String errorMessage) {

        String externalReferenceId = timecardService.getExternalReferenceIdByTimecardHeaderId(hourTimecardDto.getTimecardHeaderId());
        if(StringUtils.isNotEmpty(externalReferenceId)) {
            hourTimecardDto.setExternalReferenceId(externalReferenceId);
            hourTimecardDto.setTimeCardTrackingId(externalReferenceId);
        }

        EorEmployeeMappingErrorsEventDto eventDto =
                EorEmployeeMappingErrorsEventMapper.toEventDto(
                        hourTimecardDto,
                        UUID.randomUUID().toString(),
                        errorMessage
                );

        eventProducer.sendEvent(eventDto, ActionType.UNKNOWN);

        EorEmployeeMappingErrorsAuditDto auditDto = new EorEmployeeMappingErrorsAuditDto();
        auditDto.setRequestId(eventDto.getRequestId());
        auditDto.setTimecardHeaderId(hourTimecardDto.getTimecardHeaderId());
        if (StringUtils.isNotEmpty(hourTimecardDto.getExternalReferenceId())) {
            auditDto.setExternalReferenceId(hourTimecardDto.getExternalReferenceId());
        } else if (StringUtils.isNotEmpty(hourTimecardDto.getTimeCardTrackingId())) {
            auditDto.setExternalReferenceId(hourTimecardDto.getTimeCardTrackingId());
        } else {
            auditDto.setExternalReferenceId("N/A");
        }
        auditDto.setCreatedBy(hourTimecardDto.getUpdateUser());

        EorEmployeeMappingErrorsAudit audit =
                EorEmployeeMappingErrorsAuditMapper.toNewEntity(auditDto, eventDto);

        auditPersistenceService.saveAudit(audit);
    }
}