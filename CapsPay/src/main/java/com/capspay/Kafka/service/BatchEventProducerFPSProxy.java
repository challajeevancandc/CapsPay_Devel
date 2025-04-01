package com.capspay.Kafka.service;

import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dto.batch.BatchEventDto;
import com.capspay.model.projects.Batch;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

@Service
public class BatchEventProducerFPSProxy implements EventProducer<BatchEventDto> {

    private static final Logger logger = LoggerFactory.getLogger(BatchEventProducerFPSProxy.class);

    private final BatchEventProducer batchEventProducer;
    private final BatchDao batchDao;
    private final ProjectDao projectDao;


    public BatchEventProducerFPSProxy(BatchEventProducer batchEventProducer, BatchDao batchDao, ProjectDao projectDao) {
        this.batchEventProducer = batchEventProducer;
        this.batchDao = batchDao;
        this.projectDao = projectDao;
    }

    @Override
    public void sendEvent(BatchEventDto dto, ActionType actionType) {
        try {
            Batch batch = batchDao.findById(dto.getBatchId());
            if (!isFPSProject(batch.getProjectId())) {
                logger.info("batch: {} does not belong to an fps project. event not sent", dto.getBatchId());
                return;
            }
            batchEventProducer.sendEvent(dto, actionType);
        } catch (Exception e) {
            logger.error(e.getMessage(), e);
        }
    }

    private boolean isFPSProject(Integer projectId) {
        Integer isFPSProject = projectDao.isFPSProject(projectId);
        return isFPSProject != null && isFPSProject.equals(1);
    }
}
