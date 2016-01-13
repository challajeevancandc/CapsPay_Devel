package com.capspay.service.projects.impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.projects.BatchDao;
import com.capspay.dto.combo.BatchHeaderComboDto;
import com.capspay.dto.projects.BatchDefaultDto;
import com.capspay.dto.projects.BatchDto;
import com.capspay.model.projects.Batch;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.projects.BatchService;
import com.capspay.utils.ApplicationConstants;

@Service(value = "batchService")
@Transactional
public class BatchServiceImpl extends ConcurrencyControllServiceUtility implements BatchService {

	private static final Logger logger = LoggerFactory.getLogger(BatchServiceImpl.class);

	@Autowired
	BatchDao batchDao;

	@Override
	public List<BatchHeaderComboDto> getBatchHeaderComboList(final Integer projectId, final String batchStatus, final String batchType) throws Exception {
		logger.info("BatchServiceImpl -> getBatchHeaderComboList");
		try {
			List<BatchHeaderComboDto> batchDefaultsComboDtoList = batchDao.getBatchHeaderComboList(projectId, batchStatus, batchType);
			return batchDefaultsComboDtoList;
		} catch(Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public List<BatchHeaderComboDto> getBatchHeaderComboByBatchNumber(final Long batchId, final Integer eorId, final Integer clientId) throws Exception {
		logger.info("BatchServiceImpl -> getBatchHeaderComboByBatchNumber");
		try {
			List<BatchHeaderComboDto> batchDefaultsComboDtoList = batchDao.getBatchHeaderComboByBatchNumber(batchId, eorId, clientId);
			return batchDefaultsComboDtoList;
		} catch(Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public List<BatchDto> getBatchList(Integer clientId, Integer projectId, String batchStatus, Integer clientUser) throws Exception {
		logger.info("BatchServiceImpl -> getBatchList");
		try {
			if (batchStatus == null) {
				batchStatus = ApplicationConstants.EMPTY_STRING;
			}
			List<BatchDto> batchDtoList = batchDao.getBatchList(clientId, projectId, batchStatus, clientUser);
			return batchDtoList;
		} catch(Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public List<BatchDefaultDto> getBatchDefaultList(Long batchId) throws Exception {
		logger.info("BatchServiceImpl -> getBatchDefaultList");
		try {
			List<BatchDefaultDto> batchDefaultDtoList = batchDao.getBatchDefaultList(batchId);
			return batchDefaultDtoList;
		} catch(Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public BatchDto saveOrUpdateBatch(BatchDto batchDto) {
		logger.info("BatchServiceImpl -> saveOrUpdateBatch");
		
		Batch batch = new Batch();
		
		BeanUtils.copyProperties(batchDto, batch);
		if (batch.getBatchId() == null || batch.getBatchId() <= 0) {
			batch.setBatchId(null);
			batch.setUpdateCount(0);
		} else {
			batch.setUpdateCount(batchDto.getUpdateCount() + 1);
		}

		batch.setUpdateDatetime(new Date());
		batch = batchDao.saveOrUpdateBatch(batch);

		/*if (batchDto.getBatchDefaultDto() != null) {
			BatchDefault batchDefault = new BatchDefault();
			BeanUtils.copyProperties(batchDto.getBatchDefaultDto(), batchDefault);
			if (batchDefault.getBatchDefaultId() == null || batchDefault.getBatchDefaultId() <= 0) {
				batchDefault.setBatchDefaultId(null);
			}
			batchDefault.setUpdateCount(batch.getUpdateCount());
			batchDefault.setDeleted(batch.getDeleted());

			batchDefault.setBatchId(batch.getBatchId());
			batchDefault.setUpdateDatetime(new Date());
			batchDefault.setUpdateUser(batch.getUpdateUser());

			batchDefault = batchDao.saveOrUpdateBatchDefault(batchDefault);

		}*/

		BeanUtils.copyProperties(batch, batchDto);
		return batchDto;

	}

	public void setBatchDao(final BatchDao batchDao) {
		this.batchDao = batchDao;
	}

}
