package com.capspay.Kafka.service;

import com.capspay.dao.client.ProjectDao;
import com.capspay.dto.projects.ProjectEventDto;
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
            if (!isFPSProject(dto.getProjectId())) {
                logger.info("projectId: {} is not an fps project. event not sent", dto.getProjectId());
                return;
            }
            projectEventProducer.sendEvent(dto, actionType);
        }catch (Exception e) {
            logger.error(e.getMessage(), e);
        }
    }

    private boolean isFPSProject(Integer projectId) {
        Integer isFPSProject = projectDao.isFPSProject(projectId);
        return isFPSProject != null && isFPSProject.equals(1);
    }
}
