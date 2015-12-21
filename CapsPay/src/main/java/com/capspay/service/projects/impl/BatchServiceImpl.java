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
import com.capspay.dto.projects.BatchDto;
import com.capspay.model.projects.Batch;
import com.capspay.model.projects.BatchDefaults;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.projects.BatchService;

@Service(value = "batchService")
@Transactional
public class BatchServiceImpl extends ConcurrencyControllServiceUtility implements BatchService {

	private static final Logger logger = LoggerFactory.getLogger(BatchServiceImpl.class);

	@Autowired
	BatchDao batchDao;

	@Override
	public List<BatchHeaderComboDto> getBatchHeaderComboList(final Integer projectId, final String batchStatus, final String batchType) {
		logger.info("BatchServiceImpl -> getBatchHeaderComboList");
		List<BatchHeaderComboDto> batchDefaultsComboDtoList = batchDao.getBatchHeaderComboList(projectId, batchStatus, batchType);
		return batchDefaultsComboDtoList;
	}

	@Override
	public List<BatchHeaderComboDto> getBatchHeaderComboByBatchNumber(final Long batchId, final Integer eorId, final Integer clientId) {
		logger.info("BatchServiceImpl -> getBatchHeaderComboByBatchNumber");
		List<BatchHeaderComboDto> batchDefaultsComboDtoList = batchDao.getBatchHeaderComboByBatchNumber(batchId, eorId, clientId);
		return batchDefaultsComboDtoList;
	}

	@Override
	public List<BatchDto> getBatchList(final Integer clientId, final Integer projectId, final String batchStatus, final Integer clientUser) {
		logger.info("BatchServiceImpl -> getBatchList");
		List<BatchDto> batchDtoList = batchDao.getBatchList(clientId, projectId, batchStatus, clientUser);
		return batchDtoList;
	}

	@Override
	public BatchDto saveOrUpdateBatch(BatchDto batchDto) {
		logger.info("BatchServiceImpl -> saveOrUpdateBatch");
		/*
		 * List<BatchDto> batchDtoList = batchDao.getBatchList(clientId,
		 * projectId, batchStatus, clientUser) return batchDtoList;
		 */

		Batch batch = new Batch();
		/*
		 * if (batchDto.getBatchId() != null && batchDto.getBatchId() > 0) {
		 * batch = (Batch) getEntityById(Batch.class, batchDto.getBatchId());
		 * checkConcurrencyControl(batch.getUpdateCount(),
		 * batchDto.getUpdateCount()); }
		 */
		BeanUtils.copyProperties(batchDto, batch);
		if (batch.getBatchId() == null || batch.getBatchId() <= 0) {
			batch.setBatchId(null);
			batch.setUpdateCount(0);
		} else {
			batch.setUpdateCount(batchDto.getUpdateCount() + 1);
		}

		batch.setUpdateDatetime(new Date());
		batch = batchDao.saveOrUpdateBatch(batch);

		if (batchDto.getBatchDefaultsDto() != null) {
			BatchDefaults batchDefaults = new BatchDefaults();
			BeanUtils.copyProperties(batchDto.getBatchDefaultsDto(), batchDefaults);
			if (batchDefaults.getBatchDefaultsId() == null || batchDefaults.getBatchDefaultsId() <= 0) {
				batchDefaults.setBatchDefaultsId(null);
			}
			batchDefaults.setUpdateCount(batch.getUpdateCount());
			batchDefaults.setIsDeleted(batch.getDeleted());

			batchDefaults.setBatchId(batch.getBatchId());
			batchDefaults.setUpdatedOn(new Date());
			batchDefaults.setUpdateUser(batch.getUpdateUser());

			batchDefaults = batchDao.saveOrUpdateBatchDefaults(batchDefaults);

		}

		BeanUtils.copyProperties(batch, batchDto);
		return batchDto;

	}

	public void setBatchDao(final BatchDao batchDao) {
		this.batchDao = batchDao;
	}

}
