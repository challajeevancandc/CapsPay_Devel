package com.capspay.service.batch.Impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.batch.BatchDeductionDao;
import com.capspay.dto.batch.BatchDeductionDto;
import com.capspay.dto.batch.TimecardDeductionDto;
import com.capspay.dto.setup.DeductionTypeDto;
import com.capspay.model.batch.BatchDeduction;
import com.capspay.service.batch.BatchDeductionService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;

@Transactional
@Service(value = "batchDeductionService")
public class BatchDeductionServiceImpl extends ConcurrencyControllServiceUtility implements BatchDeductionService {

	private static final Logger logger = LoggerFactory.getLogger(BatchDeductionServiceImpl.class);

	@Autowired
	private BatchDeductionDao batchDeductionDao;

	@Override
	public List<DeductionTypeDto> getDeductionTypeComboList(String lookup, Integer isUnionDeduction, Integer isAllowForBatch, Integer isAllowForTc, Integer isRestrictToClient) throws Exception {
		logger.info("BatchDeductionServiceImpl -> getDeductionTypeComboList");
		try {
			return this.batchDeductionDao.getDeductionTypeComboList(lookup, isUnionDeduction, isAllowForBatch, isAllowForTc, isRestrictToClient);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<BatchDeductionDto> getBatchDeductionList(final Long batchId) throws Exception {
		logger.info("BatchDeductionServiceImpl -> getBatchDeductionList");
		try {
			return this.batchDeductionDao.getBatchDeductionList(batchId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public BatchDeductionDto saveOrUpdateBatchDeduction(BatchDeductionDto batchDeductionDto) throws Exception {
		logger.info("BatchDeductionServiceImpl -> saveOrUpdateBatchDeduction");
		try {
			BatchDeduction batchDeduction = new BatchDeduction();
			TimecardDeductionDto timecardDeductionDto = new TimecardDeductionDto();

			// Concurrency Control
			if (batchDeductionDto.getBatchDeductionId() != null && batchDeductionDto.getBatchDeductionId() > 0) {
				batchDeduction = getEntityById(BatchDeduction.class, batchDeductionDto.getBatchDeductionId());
				checkConcurrencyControl(batchDeduction.getUpdateCount(), batchDeductionDto.getUpdateCount());
			}

			// Save/Update Batch Deduction
			BeanUtils.copyProperties(batchDeductionDto, batchDeduction);
			if (batchDeductionDto.getBatchDeductionId() == null || batchDeductionDto.getBatchDeductionId() < 1) {
				batchDeduction.setBatchDeductionId(null);
				batchDeduction.setCreateDatetime(new Date());
				batchDeduction.setUpdateCount(0);
			} else {
				batchDeduction.setUpdateCount(batchDeductionDto.getUpdateCount() + 1);
			}
			if (batchDeduction.getDeductionTypeId() == null || batchDeduction.getDeductionTypeId() == 0) {
				batchDeduction.setDeductionTypeId(null);
			}
			if (batchDeduction.getVendorId() == null || batchDeduction.getVendorId() == 0) {
				batchDeduction.setVendorId(null);
			}
			batchDeduction.setUpdateDatetime(new Date());
			batchDeduction = this.batchDeductionDao.saveOrUpdateBatchDeduction(batchDeduction);

			// Save/Update Time card Deductions
			BeanUtils.copyProperties(batchDeduction, timecardDeductionDto);

			if (batchDeductionDto.getCalculateBy().equalsIgnoreCase("F")) {
				// if Calculated by Flat
				if (batchDeductionDto.getBatchDeductionId() == null) {
					this.batchDeductionDao.insertTimecardFlatRateDeduction(timecardDeductionDto);
				} else {
					this.batchDeductionDao.updateTimecardFlatRateDeduction(timecardDeductionDto);
				}
			} else {
				// if Calculated by Percentage
				if (batchDeductionDto.getBatchDeductionId() == null) {
					this.batchDeductionDao.insertTimecardPercentageRateDeduction(timecardDeductionDto);
				} else {
					this.batchDeductionDao.updateTimecardPercentageRateDeduction(timecardDeductionDto);
				}
			}
			BeanUtils.copyProperties(batchDeduction, batchDeductionDto);
			return batchDeductionDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public String getBatchStatusById(Long batchId) throws Exception {
		logger.info("BatchDeductionServiceImpl -> getBatchStatusById");
		try {
			return this.batchDeductionDao.getBatchStatusById(batchId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setBatchDeductionDao(BatchDeductionDao batchDeductionDao) {
		this.batchDeductionDao = batchDeductionDao;
	}

}
