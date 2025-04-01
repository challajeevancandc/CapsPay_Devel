package com.capspay.Kafka.service;

import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.projects.ProjectLocationDao;
import com.capspay.dto.projects.ProjectLocationEventDto;
import com.capspay.model.projects.ProjectLocation;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

@Service
public class ProjectLocationEventProducerFPSProxy implements EventProducer<ProjectLocationEventDto> {

    private static final Logger logger = LoggerFactory.getLogger(ProjectLocationEventProducerFPSProxy.class);

    private final ProjectLocationEventProducer projectLocationEventProducer;
    private final ProjectDao projectDao;
    private final ProjectLocationDao projectLocationDao;

    public ProjectLocationEventProducerFPSProxy(ProjectLocationEventProducer projectLocationEventProducer, ProjectDao projectDao, ProjectLocationDao projectLocationDao) {
        this.projectLocationEventProducer = projectLocationEventProducer;
        this.projectDao = projectDao;
        this.projectLocationDao = projectLocationDao;
    }

    @Override
    public void sendEvent(ProjectLocationEventDto dto, ActionType actionType) {
        try {
            ProjectLocation projectLocation = projectLocationDao.findById(dto.getProjectLocationId());
            if (!isFPSProject(projectLocation.getProjectId())) {
                logger.info("projectLocationId: {} does not belong to an fps project. event not sent", dto.getProjectLocationId());
            }
            projectLocationEventProducer.sendEvent(dto, actionType);
        }catch (Exception e) {
            logger.error(e.getMessage(), e);
        }
    }

    private boolean isFPSProject(Integer projectId) {
        Integer isFPSProject = projectDao.isFPSProject(projectId);
        return isFPSProject != null && isFPSProject.equals(1);
    }
}
