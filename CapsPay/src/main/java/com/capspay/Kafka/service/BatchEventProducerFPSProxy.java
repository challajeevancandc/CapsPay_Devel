package com.capspay.Kafka.service;

import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dto.batch.BatchEventDto;
import com.capspay.model.projects.Batch;
import com.capspay.utils.BatchEventSentContext;
import com.capspay.utils.BooleanUtils;
import com.capspay.utils.CommonUtil;
import org.apache.commons.lang3.ObjectUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import static com.capspay.utils.ApplicationConstants.CREW;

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
            Integer isFPSProject = projectDao.isFPSProject(batch.getProjectId());
            String batchType =  CommonUtil.emptyIfNullOrLiteralNull(batch.getBatchType());
            Long batchEventSent = ObjectUtils.defaultIfNull(BatchEventSentContext.getBatchEventSent(), 0L);
            if (batchEventSent.equals(dto.getBatchId())) {
                logger.info("batch {} already sent for event, skipping", dto.getBatchId());
            } else if (BooleanUtils.toBoolean(isFPSProject) && CREW.equalsIgnoreCase(batchType)) {
                batchEventProducer.sendEvent(dto, actionType);
            } else {
                logger.info("batch: {} does not belong to an fps project. event not sent", dto.getBatchId());
            }
        } catch (Exception e) {
            logger.error(e.getMessage(), e);
        } finally {
            BatchEventSentContext.clearBatchEventSet();
        }
    }
}