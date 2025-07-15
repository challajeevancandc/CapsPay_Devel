package com.capspay.service.eor.impl;

import java.util.List;

import com.capspay.dao.projects.BatchDao;
import com.capspay.model.projects.Batch;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.ConsolidateDao;
import com.capspay.dto.eor.ConsolidateDto;
import com.capspay.service.eor.ConsolidateService;


@Service(value = "consolidateService")
@Transactional
public class ConsolidateServiceImpl extends ConcurrencyControllServiceUtility implements ConsolidateService {
	private static final Logger logger = LoggerFactory.getLogger(ConsolidateServiceImpl.class);

	final ConsolidateDao consolidateDao;

	final BatchDao batchDao;

	@Autowired
	public ConsolidateServiceImpl(BatchDao batchDao, ConsolidateDao consolidateDao) {
		this.batchDao = batchDao;
		this.consolidateDao = consolidateDao;
	}

	@Override
	public List<ConsolidateDto> getConsolidateList(final Integer eorId, final Integer clientId, final Integer officeId, final Integer projectId, final Integer clientParentId, final Integer billingPoolId, final Integer userId, String batchDueDateFrom, String batchDueDateTo, Integer pageOffset, String sortColumn, String sortOrder, Integer pageLimit) {
		logger.info("ConsolidateServiceImpl -> getConsolidateList");
		List<ConsolidateDto> consolidateDtoList = consolidateDao.getConsolidateList(eorId, clientId, officeId, projectId, clientParentId, billingPoolId, userId, batchDueDateFrom, batchDueDateTo, pageOffset, sortColumn, sortOrder, pageLimit);
		return consolidateDtoList;
	}

	@Override
	public void updateCheckPrintDates(List<String> batchId, String checkPrintDate) throws Exception {
		logger.info("ConsolidateServiceImpl -> updateCheckPrintDates");
		if (batchId != null && !batchId.isEmpty()) {
			for (String batchIdItem : batchId) {
				Batch batch = getEntityById(Batch.class, Long.parseLong(batchIdItem));
				batch.setCheckPrintDate(checkPrintDate);
				batchDao.saveOrUpdateBatch(batch);
			}
		}
	}
}
