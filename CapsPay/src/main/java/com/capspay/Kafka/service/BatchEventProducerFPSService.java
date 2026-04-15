package com.capspay.Kafka.service;

import com.capspay.Kafka.mapper.utils.MappingUtils;
import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dao.projects.PayrollInputDao;
import com.capspay.dto.batch.BatchEventDto;
import com.capspay.model.projects.Batch;
import com.capspay.utils.BooleanUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import java.util.Objects;

@Service
public class BatchEventProducerFPSService {

    private static final Logger logger = LoggerFactory.getLogger(BatchEventProducerFPSService.class);

    private final BatchEventProducer batchEventProducer;
    private final BatchDao batchDao;
    private final ProjectDao projectDao;
    private final PayrollInputDao payrollInputDao;

    public BatchEventProducerFPSService(
            BatchEventProducer batchEventProducer,
            BatchDao batchDao,
            ProjectDao projectDao,
            PayrollInputDao payrollInputDao) {
        this.batchEventProducer = batchEventProducer;
        this.batchDao = batchDao;
        this.projectDao = projectDao;
        this.payrollInputDao = payrollInputDao;
    }

    public void sendEvent(BatchEventDto dto, ActionType actionType) {
        if (dto == null || dto.getBatchId() == null) {
            logger.warn("Skipping batch event publish because dto or batchId is null. actionType={}", actionType);
            return;
        }

        try {
            Batch batch = batchDao.findById(dto.getBatchId());
            if (batch == null) {
                logger.warn("Skipping batch event publish because batch was not found. batchId={}, actionType={}",
                        dto.getBatchId(), actionType);
                return;
            }

            if (batch.getProjectId() == null) {
                logger.warn("Skipping batch event publish because projectId is null. batchId={}", dto.getBatchId());
                return;
            }

            Integer isFPSProject = projectDao.isFPSProject(batch.getProjectId());

            if (!BooleanUtils.toBoolean(isFPSProject)) {
                logger.debug("Skipping batch event publish because project is not FPS. batchId={}, projectId={}",
                        dto.getBatchId(), batch.getProjectId());
                return;
            }

            Integer ingestedCount = MappingUtils.safeInteger(
                    payrollInputDao.getIngestedTimecardCountByBatchId(dto.getBatchId()));

            Integer distinctCount = MappingUtils.safeInteger(
                    payrollInputDao.getDistinctIngestedTimecardCountByBatchId(dto.getBatchId()));

            if (distinctCount > 0 && distinctCount != ingestedCount) {
                logger.warn("Duplicate timecards detected for batchId={}. ingestedCount={}, distinctCount={}",
                        dto.getBatchId(), ingestedCount, distinctCount);
            }

            int finalCount = (distinctCount > 0) ? distinctCount : ingestedCount;

            Integer expectedTimecardCount = batch.getExpectedTimecardCount() != null
                    ? batch.getExpectedTimecardCount()
                    : 0;

            if (!Objects.equals(finalCount, expectedTimecardCount)) {
                logger.debug("Skipping batch event publish because ingested count does not match expected count. batchId={}, ingestedTimecardCount={}, expectedTimecardCount={}",
                        dto.getBatchId(), finalCount, expectedTimecardCount);
                return;
            }

            batchEventProducer.sendEvent(dto, actionType);
        } catch (Exception e) {
            logger.error("Failed to send FPS batch event. batchId={}, actionType={}",
                    dto.getBatchId(), actionType, e);
        }
    }
}