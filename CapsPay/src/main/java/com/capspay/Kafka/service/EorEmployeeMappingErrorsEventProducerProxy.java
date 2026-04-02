package com.capspay.Kafka.service;

import com.capspay.dto.eor.EorEmployeeMappingErrorsEventDto;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

@Service
public class EorEmployeeMappingErrorsEventProducerProxy implements EventProducer<EorEmployeeMappingErrorsEventDto> {

    private static final Logger logger = LoggerFactory.getLogger(EorEmployeeMappingErrorsEventProducerProxy.class);

    private final EorEmployeeMappingErrorsEventProducer eorEmployeeMappingErrorsEventProducer;

    public EorEmployeeMappingErrorsEventProducerProxy(EorEmployeeMappingErrorsEventProducer eorEmployeeMappingErrorsEventProducer) {
        this.eorEmployeeMappingErrorsEventProducer = eorEmployeeMappingErrorsEventProducer;
    }

    @Override
    public void sendEvent(EorEmployeeMappingErrorsEventDto dto, ActionType actionType) {
        try {
                eorEmployeeMappingErrorsEventProducer.sendEvent(dto, actionType);
        } catch (Exception e) {
            logger.error(e.getMessage(), e);
        }
    }
}