package com.capspay.service.eor.impl;

import java.util.List;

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
public class ConsolidateServiceImpl implements ConsolidateService {
	private static final Logger logger = LoggerFactory.getLogger(ConsolidateServiceImpl.class);

	@Autowired
	ConsolidateDao consolidateDao;

	@Override
	public List<ConsolidateDto> getConsolidateList(final Integer eorId, final Integer clientId, final Integer officeId, final Integer projectId, final Integer clientParentId, final Integer billingPoolId, final Integer userId, String batchDueDateFrom, String batchDueDateTo, Integer pageOffset, Integer pageLimit) {
		logger.info("ConsolidateServiceImpl -> getConsolidateList");
		List<ConsolidateDto> consolidateDtoList = consolidateDao.getConsolidateList(eorId, clientId, officeId, projectId, clientParentId, billingPoolId, userId, batchDueDateFrom, batchDueDateTo, pageOffset, pageLimit);
		return consolidateDtoList;
	}

	@Override
	public Integer getConsolidateListCount(final Integer eorId, final Integer clientId, final Integer officeId, final Integer projectId, final Integer clientParentId, final Integer billingPoolId, final Integer userId, String batchDueDateFrom, String batchDueDateTo, Integer pageOffset, Integer pageLimit) {
		logger.info("ConsolidateServiceImpl -> getConsolidateListCount");
		return this.consolidateDao.getConsolidateListCount(eorId, clientId, officeId, projectId, clientParentId, billingPoolId, userId, batchDueDateFrom, batchDueDateTo, pageOffset, pageLimit);
	}
	
}
