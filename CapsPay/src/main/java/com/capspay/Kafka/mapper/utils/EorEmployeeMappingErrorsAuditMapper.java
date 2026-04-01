package com.capspay.Kafka.mapper.utils;

import com.capspay.dto.eor.EorEmployeeMappingErrorsAuditDto;
import com.capspay.dto.eor.EorEmployeeMappingErrorsEventDto;
import com.capspay.model.eor.EorEmployeeMappingErrorsAudit;

import java.util.Date;

public class EorEmployeeMappingErrorsAuditMapper {

    private EorEmployeeMappingErrorsAuditMapper() {
    }

    public static EorEmployeeMappingErrorsAudit toNewEntity(EorEmployeeMappingErrorsAuditDto dto, EorEmployeeMappingErrorsEventDto request) {
        if (dto == null) {
            return null;
        }

        Date now = new Date();

        EorEmployeeMappingErrorsAudit entity = new EorEmployeeMappingErrorsAudit();
        entity.setRequestId(dto.getRequestId());
        entity.setTimecardHeaderId(dto.getTimecardHeaderId());
        entity.setRequest(request != null ? JsonUtils.toJson(request) : null);
        entity.setResponse(null);
        entity.setStatus(dto.getStatus());
        entity.setDeleted(dto.getDeleted() != null ? dto.getDeleted() : 0);
        entity.setExternalReferenceId(dto.getExternalReferenceId());
        entity.setCreatedBy(dto.getCreatedBy());
        entity.setCreatedOn(now);
        entity.setUpdatedBy(dto.getUpdatedBy() != null ? dto.getUpdatedBy() : dto.getCreatedBy());
        entity.setUpdatedOn(now);

        return entity;
    }

    public static void updateEntity(EorEmployeeMappingErrorsAudit entity, EorEmployeeMappingErrorsAuditDto dto, EorEmployeeMappingErrorsEventDto response) {
        if (entity == null || dto == null) {
            return;
        }

        entity.setResponse(response != null ? JsonUtils.toJson(response) : null);
        entity.setStatus(dto.getStatus());

        entity.setUpdatedBy(dto.getUpdatedBy());
        entity.setUpdatedOn(new Date());
    }

    public static EorEmployeeMappingErrorsAuditDto toDto(EorEmployeeMappingErrorsAudit entity) {
        if (entity == null) {
            return null;
        }

        EorEmployeeMappingErrorsAuditDto dto = new EorEmployeeMappingErrorsAuditDto();
        dto.setEorEmployeeMappingErrorAuditId(entity.getEorEmployeeMappingErrorAuditId());
        dto.setRequestId(entity.getRequestId());
        dto.setTimecardHeaderId(entity.getTimecardHeaderId());
        dto.setRequest(entity.getRequest());
        dto.setResponse(entity.getResponse());
        dto.setStatus(entity.getStatus());
        dto.setDeleted(entity.getDeleted());
        dto.setExternalReferenceId(entity.getExternalReferenceId());
        dto.setCreatedBy(entity.getCreatedBy());
        dto.setUpdatedBy(entity.getUpdatedBy());

        return dto;
    }
}