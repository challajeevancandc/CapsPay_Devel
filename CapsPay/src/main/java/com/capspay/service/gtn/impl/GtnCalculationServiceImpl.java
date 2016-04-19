package com.capspay.service.gtn.impl;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.gtn.GtnCalculationDao;
import com.capspay.dto.gtn.GtnBatchInfoDto;
import com.capspay.service.gtn.GtnCalculationService;

@Transactional(readOnly = true)
@Service
public class GtnCalculationServiceImpl implements GtnCalculationService {
	
	private static final Logger logger = LoggerFactory.getLogger(GtnCalculationServiceImpl.class);
	
	@Autowired
	GtnCalculationDao gtnCalculationDao;
	
	@Override
	public GtnBatchInfoDto getBatchInfo(Long batchId) {
		logger.info("GtnCalculationServiceImpl -> getBatchInfo");
		return gtnCalculationDao.getBatchInfo(batchId);
	}
}
