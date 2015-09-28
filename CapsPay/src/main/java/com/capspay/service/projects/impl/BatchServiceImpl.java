package com.capspay.service.projects.impl;

import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.projects.BatchDao;
import com.capspay.dto.projects.BatchDto;
import com.capspay.service.projects.BatchService;

@Service(value = "batchService")
@Transactional
public class BatchServiceImpl implements BatchService {

	private static final Logger logger = LoggerFactory.getLogger(BatchServiceImpl.class);

	@Autowired
	BatchDao batchDao;
	
	@Override
	public List<Object[]> getBatchList(Long projectId, String batchStatus, String batchType) {
		logger.info("BatchServiceImpl -> getBatchList");
		return null;
	}
	
	@Override
	public BatchDto getBatchDetailByBatchNumber(Long batchId, Integer eorId,Long clientId) {
		logger.info("BatchServiceImpl -> getBatchDetailByBatchNumber");
		return null;
	}
	
	public void setBatchDao(final BatchDao batchDao) {
		this.batchDao = batchDao;
	}
		
}
