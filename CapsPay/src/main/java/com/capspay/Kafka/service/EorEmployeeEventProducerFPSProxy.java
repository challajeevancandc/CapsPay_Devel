package com.capspay.Kafka.service;

import com.capspay.dao.client.ClientEmployeeDao;
import com.capspay.dto.client.ClientEmployeeDto;
import com.capspay.dto.eor.EorEmployeeEventDto;
import org.apache.commons.collections4.CollectionUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class EorEmployeeEventProducerFPSProxy implements EventProducer<EorEmployeeEventDto> {

    private static final Logger logger = LoggerFactory.getLogger(EorEmployeeEventProducerFPSProxy.class);

    private final EorEmployeeEventProducer eorEmployeeEventProducer;
    private final ClientEmployeeDao clientEmployeeDao;

    public EorEmployeeEventProducerFPSProxy(EorEmployeeEventProducer eorEmployeeEventProducer, ClientEmployeeDao clientEmployeeDao) {
        this.eorEmployeeEventProducer = eorEmployeeEventProducer;
        this.clientEmployeeDao = clientEmployeeDao;
    }

    @Override
    public void sendEvent(EorEmployeeEventDto dto, ActionType actionType) {
        try {
            List<ClientEmployeeDto> clientEmployeesWithFPSProjects = clientEmployeeDao.getClientEmployeesWithFPSProjectsByEorEmployeeId(dto.getEorEmployeeId());
            if (CollectionUtils.isNotEmpty(clientEmployeesWithFPSProjects)) {
                eorEmployeeEventProducer.sendEvent(dto, actionType);
            } else {
                logger.info("eor employee: {} does not belong to a client with any fps projects. event not sent", dto.getEorEmployeeId());
            }
        } catch (Exception e) {
            logger.error(e.getMessage(), e);
        }
    }


}
