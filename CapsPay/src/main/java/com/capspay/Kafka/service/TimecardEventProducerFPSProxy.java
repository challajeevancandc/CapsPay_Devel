package com.capspay.Kafka.service;

import com.capspay.dao.batch.TimecardDao;
import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dto.batch.TimecardEventDto;
import com.capspay.model.projects.Batch;
import com.capspay.model.timecard.TimecardHeader;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.SourceContext;
import com.capspay.utils.BooleanUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import static com.capspay.utils.ApplicationConstants.CapsPayOneSource;
import static com.capspay.utils.ApplicationConstants.CREW;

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
            String source = CommonUtil.nullCheck(SourceContext.getSource());
            TimecardHeader timecardHeaderById = timecardDao.getTimecardHeaderById(dto.getTimecardHeaderId());
            Batch batch = batchDao.findById(timecardHeaderById.getBatchId());
            String batchType =  CommonUtil.nullCheck(batch.getBatchType());
            Integer isFPSProject = projectDao.isFPSProject(batch.getProjectId());
            if (!CapsPayOneSource.equalsIgnoreCase(source)) {
                if (BooleanUtils.toBoolean(isFPSProject) && CREW.equalsIgnoreCase(batchType)) {
                    timecardEventProducer.sendEvent(dto, actionType);
                } else {
                    logger.info("timecard: {} does not belong to an fps project. event not sent", dto.getTimecardHeaderId());
                }
            }
        } catch (Exception e) {
            logger.error(e.getMessage(), e);
        } finally {
            SourceContext.clearSource();
        }
    }
}