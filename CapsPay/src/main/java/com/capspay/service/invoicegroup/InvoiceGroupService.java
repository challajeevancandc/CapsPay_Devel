package com.capspay.service.invoicegroup;

import com.capspay.Kafka.service.ActionType;
import com.capspay.Kafka.service.BatchEventProducerFPSProxy;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dto.batch.BatchEventDto;
import com.capspay.utils.BatchStatus;
import org.apache.commons.collections4.CollectionUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import java.util.Arrays;
import java.util.List;

@Service
public class InvoiceGroupService {

    private static final Logger logger = LoggerFactory.getLogger(InvoiceGroupService.class);
    private final BatchDao batchDao;
    private final BatchEventProducerFPSProxy batchEventProducerFPSProxy;

    public InvoiceGroupService(BatchDao batchDao, BatchEventProducerFPSProxy batchEventProducerFPSProxy) {
        this.batchDao = batchDao;
        this.batchEventProducerFPSProxy = batchEventProducerFPSProxy;
    }

    public void sendEventOnInvoiceGroupStatusChange(Long invoiceGroupId, String status) {
        boolean isValidStatus = Arrays.stream(BatchStatus.values()).anyMatch(batchStatus -> batchStatus.getStatus().equalsIgnoreCase(status));
        if (isValidStatus) {
            this.sendEventOnInvoiceGroupStatusChange(invoiceGroupId);
        }
    }

    public void sendEventOnInvoiceGroupStatusChange(Long invoiceGroupId) {
        try {
            List<Long> batchIdsByInvoiceGroupId = batchDao.getBatchIdsByInvoiceGroupId(invoiceGroupId);
            if (CollectionUtils.isNotEmpty(batchIdsByInvoiceGroupId)) {
                for (Long batchId : batchIdsByInvoiceGroupId) {
                    BatchEventDto dto = new BatchEventDto(batchId);
                    batchEventProducerFPSProxy.sendEvent(dto, ActionType.UPDATE);
                }
            }
        } catch (Exception e) {
            logger.error("unable to send event for invoice group: " + invoiceGroupId, e);
        }

    }
}
