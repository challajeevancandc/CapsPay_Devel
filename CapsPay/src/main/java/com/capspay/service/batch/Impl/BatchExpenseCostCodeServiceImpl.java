package com.capspay.service.batch.Impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.batch.BatchExpenseCostCodeDao;
import com.capspay.dto.batch.BatchExpenseCostCodeDto;
import com.capspay.model.batch.BatchExpenseCostCode;
import com.capspay.service.batch.BatchExpenseCostCodeService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.utils.ApplicationConstants;

@Service("batchExpenseCostCodeService")
@Transactional
public class BatchExpenseCostCodeServiceImpl extends ConcurrencyControllServiceUtility implements BatchExpenseCostCodeService {

	private static final Logger logger = LoggerFactory.getLogger(BatchExpenseCostCodeServiceImpl.class);

	@Autowired
	BatchExpenseCostCodeDao batchExpenseCostCodeDao;

	@Override
	public List<BatchExpenseCostCodeDto> getBatchExpenseCostCodeList(Long batchId, Integer contractId) throws Exception {
		logger.info("BatchExpenseCostCodeServiceImpl -> getBatchExpenseCostCodeList");
		List<BatchExpenseCostCodeDto> batchExpenseCostCodeDtoList = new ArrayList<BatchExpenseCostCodeDto>();
		try {
			batchExpenseCostCodeDtoList = batchExpenseCostCodeDao.getBatchExpenseCostCodeList(batchId, contractId);
			return batchExpenseCostCodeDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public BatchExpenseCostCodeDto saveOrUpdateBatchExpenseCostCode(BatchExpenseCostCodeDto batchExpenseCostCodeDto) throws Exception {
		logger.info("BatchExpenseCostCodeServiceImpl -> saveOrUpdateBatchExpenseCostCode");
		try {
			// save or update Batch Expense Cost Code
			BatchExpenseCostCode batchExpenseCostCode = new BatchExpenseCostCode();
			// concurrency controll
			if (batchExpenseCostCodeDto.getBatchExpenseCostCodeId() != null && batchExpenseCostCodeDto.getBatchExpenseCostCodeId() > 0) {
				batchExpenseCostCode = getEntityById(BatchExpenseCostCode.class, batchExpenseCostCodeDto.getBatchExpenseCostCodeId());
				checkConcurrencyControl(batchExpenseCostCodeDto.getUpdateCount(), batchExpenseCostCode.getUpdateCount());
			}
			
			BeanUtils.copyProperties(batchExpenseCostCodeDto, batchExpenseCostCode);
			if (batchExpenseCostCode.getBatchExpenseCostCodeId() == null || batchExpenseCostCode.getBatchExpenseCostCodeId() <= 0) {
				batchExpenseCostCode.setBatchExpenseCostCodeId(null);
				batchExpenseCostCode.setUpdateCount(0);
			} else {
				batchExpenseCostCode.setUpdateCount(batchExpenseCostCodeDto.getUpdateCount() + 1);
			}
			batchExpenseCostCode.setUpdateDatetime(new Date());
			if (batchExpenseCostCode.getHireLocationId() == null || batchExpenseCostCode.getHireLocationId() == 0 ) {
				batchExpenseCostCode.setHireLocationId(null);
			}
			if (batchExpenseCostCode.getBudgetTypeId() == null || batchExpenseCostCode.getBudgetTypeId() == 0) {
				batchExpenseCostCode.setBudgetTypeId(null);
			}
			if (batchExpenseCostCode.getContractTypeId() == null || batchExpenseCostCode.getContractTypeId() == 0) {
				batchExpenseCostCode.setContractTypeId(null);
			}
			if (batchExpenseCostCode.getContractUnionScheduleId() == null || batchExpenseCostCode.getContractUnionScheduleId().toString().equals(ApplicationConstants.EMPTY_STRING) || batchExpenseCostCode.getContractUnionScheduleId() <= 0) {
				batchExpenseCostCode.setContractUnionScheduleId(null);
			}
			if (batchExpenseCostCode.getContractUnionScheduleOccupationId() == null || batchExpenseCostCode.getContractUnionScheduleOccupationId().toString().equals(ApplicationConstants.EMPTY_STRING) || batchExpenseCostCode.getContractUnionScheduleOccupationId() <= 0) {
				batchExpenseCostCode.setContractUnionScheduleOccupationId(null);
			}
			//set effective date value
//			batchExpenseCostCode.setEffectiveDate("2008-01-01");
			batchExpenseCostCode = batchExpenseCostCodeDao.saveOrUpdateBatchExpenseCostCode(batchExpenseCostCode);
			BeanUtils.copyProperties(batchExpenseCostCode, batchExpenseCostCodeDto);
			return batchExpenseCostCodeDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setBatchExpenseCostCodeDao(BatchExpenseCostCodeDao batchExpenseCostCodeDao) {
		this.batchExpenseCostCodeDao = batchExpenseCostCodeDao;
	}

}
