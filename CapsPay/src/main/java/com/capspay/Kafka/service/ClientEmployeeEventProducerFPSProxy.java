package com.capspay.Kafka.service;

import com.capspay.dao.client.ProjectDao;
import com.capspay.dto.eor.ClientEmployeeEventDto;
import com.capspay.dto.eor.EorEmployeeEventDto;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import static org.apache.commons.lang3.ObjectUtils.defaultIfNull;

@Service
public class ClientEmployeeEventProducerFPSProxy implements EventProducer<ClientEmployeeEventDto> {

    private static final Logger logger = LoggerFactory.getLogger(ClientEmployeeEventProducerFPSProxy.class);

    private final EorEmployeeEventProducer eorEmployeeEventProducer;
    private final ProjectDao projectDao;

    public ClientEmployeeEventProducerFPSProxy(EorEmployeeEventProducer eorEmployeeEventProducer, ProjectDao projectDao) {
        this.eorEmployeeEventProducer = eorEmployeeEventProducer;
        this.projectDao = projectDao;
    }

    @Override
    public void sendEvent(ClientEmployeeEventDto dto, ActionType actionType) {
        try {
            Integer existsFPSProjectsByClientId = projectDao.existsFPSProjectsByClientId(dto.getClientId());
            if (defaultIfNull(existsFPSProjectsByClientId, 0) > 0) {
                eorEmployeeEventProducer.sendEvent(new EorEmployeeEventDto(dto.getEorEmployeeId()), actionType);
            } else {
                logger.info("eor employee: {} does not belong to a client with any fps projects. event not sent", dto.getEorEmployeeId());
            }
        } catch (Exception e) {
            logger.error(e.getMessage(), e);
        }
    }


}
