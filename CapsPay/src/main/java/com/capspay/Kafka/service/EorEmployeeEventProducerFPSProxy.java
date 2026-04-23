package com.capspay.Kafka.service;

import com.capspay.Kafka.mapper.utils.MappingUtils;
import com.capspay.dao.client.ClientEmployeeDao;
import com.capspay.dao.eor.EorEmployeeDao;
import com.capspay.dto.eor.EorEmployeeEventDto;
import com.capspay.model.eor.EorEmployeeData;
import com.capspay.utils.ApplicationConstants;
import org.apache.commons.collections4.CollectionUtils;
import org.apache.commons.lang3.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

@Service
public class EorEmployeeEventProducerFPSProxy implements EventProducer<EorEmployeeEventDto> {

    private static final Logger logger = LoggerFactory.getLogger(EorEmployeeEventProducerFPSProxy.class);

    private final EorEmployeeEventProducer eorEmployeeEventProducer;
    private final ClientEmployeeDao clientEmployeeDao;
    private final EorEmployeeDao eorEmployeeDao;

    public EorEmployeeEventProducerFPSProxy(EorEmployeeEventProducer eorEmployeeEventProducer, ClientEmployeeDao clientEmployeeDao, EorEmployeeDao eorEmployeeDao) {
        this.eorEmployeeEventProducer = eorEmployeeEventProducer;
        this.clientEmployeeDao = clientEmployeeDao;
        this.eorEmployeeDao = eorEmployeeDao;
    }

    @Override
    public void sendEvent(EorEmployeeEventDto dto, ActionType actionType) {
        if (dto == null || dto.getEorEmployeeId() == null) {
            logger.warn("EOR employee event not sent because dto or eorEmployeeId was null");
            return;
        }

        Integer eorEmployeeId = dto.getEorEmployeeId();

        try {
            EorEmployeeData eorEmployeeData = eorEmployeeDao.getFreshEorEmployeeDataById(eorEmployeeId);
            boolean isCapsPayOneSource = ApplicationConstants.CapsPayOneSource.equalsIgnoreCase(getSafeEorEmployeeSource(eorEmployeeData));

            boolean hasFpsProjects = false;
            if (!isCapsPayOneSource) {
                hasFpsProjects = CollectionUtils.isNotEmpty(
                        clientEmployeeDao.getClientEmployeesWithFPSProjectsByEorEmployeeId(eorEmployeeId));
            }

            if (isCapsPayOneSource || hasFpsProjects) {
                eorEmployeeEventProducer.sendEvent(dto, actionType);
            } else {
                logger.info("EOR employee {} is not CapsPayOne source or has no FPS projects. event not sent.", eorEmployeeId);
            }
        } catch (Exception e) {
            logger.error(e.getMessage(), e);
        }
    }

    private String getSafeEorEmployeeSource(EorEmployeeData eorEmployeeData) {
        return eorEmployeeData == null
                ? StringUtils.EMPTY
                : MappingUtils.safeString(eorEmployeeData.getSource());
    }
}