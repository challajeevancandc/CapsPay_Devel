package com.capspay.service.projects.impl;

import java.util.List;

import org.springframework.transaction.annotation.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.projects.BatchDao;
import com.capspay.dto.combo.BatchHeaderComboDto;
import com.capspay.service.projects.BatchService;

@Service(value = "batchService")
@Transactional
public class BatchServiceImpl implements BatchService {

	private static final Logger logger = LoggerFactory.getLogger(BatchServiceImpl.class);

	@Autowired
	BatchDao batchDao;
	
	@Override
	public List<BatchHeaderComboDto> getBatchHeaderComboList(final Integer projectId, final String batchStatus, final String batchType) {
		logger.info("BatchServiceImpl -> getBatchHeaderComboList");
		List<BatchHeaderComboDto> batchHeaderComboDtoList = batchDao.getBatchHeaderComboList(projectId, batchStatus, batchType);
		return batchHeaderComboDtoList;
	}
	
	@Override
	public List<BatchHeaderComboDto> getBatchHeaderComboByBatchNumber(final Integer batchId, final Integer eorId, final Integer clientId) {
		logger.info("BatchServiceImpl -> getBatchHeaderComboByBatchNumber");
		List<BatchHeaderComboDto> batchHeaderComboDtoList = batchDao.getBatchHeaderComboByBatchNumber(batchId, eorId, clientId);
		return batchHeaderComboDtoList;
	}
	
	public void setBatchDao(final BatchDao batchDao) {
		this.batchDao = batchDao;
	}
		
}
