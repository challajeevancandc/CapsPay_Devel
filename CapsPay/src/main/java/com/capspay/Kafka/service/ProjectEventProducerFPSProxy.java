package com.capspay.Kafka.service;

import com.capspay.dao.client.ProjectDao;
import com.capspay.dto.projects.ProjectEventDto;
import com.capspay.utils.BooleanUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

@Service
public class ProjectEventProducerFPSProxy implements EventProducer<ProjectEventDto> {

    private static final Logger logger = LoggerFactory.getLogger(ProjectEventProducerFPSProxy.class);

    private final ProjectEventProducer projectEventProducer;
    private final ProjectDao projectDao;

    public ProjectEventProducerFPSProxy(ProjectEventProducer projectEventProducer, ProjectDao projectDao) {
        this.projectEventProducer = projectEventProducer;
        this.projectDao = projectDao;
    }

    @Override
    public void sendEvent(ProjectEventDto dto, ActionType actionType) {
        try {
            Integer isFPSProject = projectDao.isFPSProject(dto.getProjectId());
            if (BooleanUtils.toBoolean(isFPSProject)) {
                projectEventProducer.sendEvent(dto, actionType);
            } else {
                logger.info("projectId: {} is not an fps project. event not sent", dto.getProjectId());
            }
        } catch (Exception e) {
            logger.error(e.getMessage(), e);
        }
    }
}
