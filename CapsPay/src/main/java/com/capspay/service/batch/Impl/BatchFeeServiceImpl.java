package com.capspay.service.batch.Impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.batch.BatchFeeDao;
import com.capspay.dto.batch.BatchFeeDto;
import com.capspay.model.batch.BatchFee;
import com.capspay.service.batch.BatchFeeService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;

@Transactional
@Service("batchFeeService")
public class BatchFeeServiceImpl extends ConcurrencyControllServiceUtility implements BatchFeeService {

	private static final Logger logger = LoggerFactory.getLogger(BatchFeeServiceImpl.class);

	@Autowired
	BatchFeeDao batchFeeDao;

	@Override
	public List<BatchFeeDto> getBatchFeeList(final Long batchId) throws Exception {
		logger.info("BatchFeeServiceImpl -> getBatchFeeList");
		try {
			return this.batchFeeDao.getBatchFeeList(batchId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public BatchFeeDto saveOrUpdateBatchFee(BatchFeeDto batchFeeDto) throws Exception {
		logger.info("BatchFeeServiceImpl -> saveOrUpdateBatchFee");
		try {
			BatchFee batchFee = new BatchFee();
			// Concurrency Control
			if (batchFeeDto.getBatchFeeId() != null && batchFeeDto.getBatchFeeId() > 0) {
				batchFee = getEntityById(BatchFee.class, batchFeeDto.getBatchFeeId());
				checkConcurrencyControl(batchFee.getUpdateCount(), batchFeeDto.getUpdateCount());
			}

			// Save/Update/Delete
			BeanUtils.copyProperties(batchFeeDto, batchFee);
			if (batchFeeDto.getBatchFeeId() == null || batchFeeDto.getBatchFeeId() < 1) {
				batchFee.setBatchFeeId(null);
				batchFee.setUpdateCount(0);
				batchFee.setCreateDatetime(new Date());
			} else {
				batchFee.setUpdateCount(batchFeeDto.getUpdateCount() + 1);
			}
			batchFee.setUpdateDatetime(new Date());
			batchFee = this.batchFeeDao.saveOrUpdateBatchFee(batchFee);
			BeanUtils.copyProperties(batchFee, batchFeeDto);
			return batchFeeDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setBatchFeeDao(BatchFeeDao batchFeeDao) {
		this.batchFeeDao = batchFeeDao;
	}

}
