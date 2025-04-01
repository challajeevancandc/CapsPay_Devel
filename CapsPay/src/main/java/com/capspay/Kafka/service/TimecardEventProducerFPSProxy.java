package com.capspay.Kafka.service;

import com.capspay.dao.batch.TimecardDao;
import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dto.batch.TimecardEventDto;
import com.capspay.model.projects.Batch;
import com.capspay.model.timecard.TimecardHeader;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

@Service
public class TimecardEventProducerFPSProxy implements EventProducer<TimecardEventDto> {

    private static final Logger logger = LoggerFactory.getLogger(TimecardEventProducerFPSProxy.class);

    private final TimecardEventProducer timecardEventProducer;
    private final ProjectDao projectDao;
    private final BatchDao batchDao;
    private final TimecardDao timecardDao;

    public TimecardEventProducerFPSProxy(TimecardEventProducer timecardEventProducer, ProjectDao projectDao, BatchDao batchDao, TimecardDao timecardDao) {
        this.timecardEventProducer = timecardEventProducer;
        this.projectDao = projectDao;
        this.batchDao = batchDao;
        this.timecardDao = timecardDao;
    }

    @Override
    public void sendEvent(TimecardEventDto dto, ActionType actionType) {
        try {
            TimecardHeader timecardHeaderById = timecardDao.getTimecardHeaderById(dto.getTimecardHeaderId());
            Batch batch = batchDao.findById(timecardHeaderById.getBatchId());
            if (!isFPSProject(batch.getProjectId())) {
                logger.info("timecard: {} does not belong to an fps project. event not sent", dto.getTimecardHeaderId());
                return;
            }
            timecardEventProducer.sendEvent(dto, actionType);
        }catch (Exception e) {
            logger.error(e.getMessage(), e);
        }
    }

    private boolean isFPSProject(Integer projectId) {
        Integer isFPSProject = projectDao.isFPSProject(projectId);
        return isFPSProject != null && isFPSProject.equals(1);
    }
}
