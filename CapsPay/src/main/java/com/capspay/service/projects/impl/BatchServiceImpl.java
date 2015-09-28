package com.capspay.service.projects.impl;

import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.projects.BatchDao;
import com.capspay.service.projects.BatchService;

@Service(value = "batchService")
@Transactional
public class BatchServiceImpl implements BatchService {

	private static final Logger logger = LoggerFactory.getLogger(BatchServiceImpl.class);

	@Autowired
	BatchDao batchDao;
	
	@Override
	public List<Object[]> getBatchList(final Long projectId, final String batchStatus, final String batchType) {
		logger.info("BatchServiceImpl -> getBatchList");
		return batchDao.getBatchList(projectId, batchStatus, batchType);
//		return null;
	}
	
	@Override
	public List<Object[]> getBatchDetailByBatchNumber(final Long batchId, final Integer eorId, final Long clientId) {
		logger.info("BatchServiceImpl -> getBatchDetailByBatchNumber");
		return batchDao.getBatchDetailByBatchNumber(batchId, eorId, clientId);
//		return null;
	}
	
	public void setBatchDao(final BatchDao batchDao) {
		this.batchDao = batchDao;
	}
		
}
