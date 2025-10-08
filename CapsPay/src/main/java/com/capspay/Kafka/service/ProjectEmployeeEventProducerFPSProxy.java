package com.capspay.Kafka.service;

import com.capspay.dao.client.ProjectDao;
import com.capspay.dto.eor.EorEmployeeEventDto;
import com.capspay.dto.eor.ProjectEmployeeEventDto;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import static org.apache.commons.lang3.ObjectUtils.defaultIfNull;

@Service
public class ProjectEmployeeEventProducerFPSProxy implements EventProducer<ProjectEmployeeEventDto> {

    private static final Logger logger = LoggerFactory.getLogger(ProjectEmployeeEventProducerFPSProxy.class);

    private final EorEmployeeEventProducer eorEmployeeEventProducer;
    private final ProjectDao projectDao;

    public ProjectEmployeeEventProducerFPSProxy(EorEmployeeEventProducer eorEmployeeEventProducer, ProjectDao projectDao) {
        this.eorEmployeeEventProducer = eorEmployeeEventProducer;
        this.projectDao = projectDao;
    }

    @Override
    public void sendEvent(ProjectEmployeeEventDto dto, ActionType actionType) {
        try {
            Integer fpsProject = projectDao.isFPSProject(dto.getProjectId());
            if (defaultIfNull(fpsProject, 0) > 0) {
                eorEmployeeEventProducer.sendEvent(new EorEmployeeEventDto(dto.getEorEmployeeId()), actionType);
            } else {
                logger.info("eor employee: {} does not belong to a client with any fps projects. event not sent", dto.getEorEmployeeId());
            }
        } catch (Exception e) {
            logger.error(e.getMessage(), e);
        }
    }


}
