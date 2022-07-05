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

import com.capspay.dao.batch.BatchOtherPayCostCodeDao;
import com.capspay.dto.batch.BatchOtherPayCostCodeDto;
import com.capspay.model.batch.BatchOtherPayCostCode;
import com.capspay.service.batch.BatchOtherPayCostCodeService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.utils.ApplicationConstants;

@Service("batchOtherPayCostCodeService")
@Transactional
public class BatchOtherPayCostCodeServiceImpl extends ConcurrencyControllServiceUtility implements BatchOtherPayCostCodeService {
	private static final Logger logger = LoggerFactory.getLogger(BatchOtherPayCostCodeServiceImpl.class);

	@Autowired
	BatchOtherPayCostCodeDao batchOtherPayCostCodeDao;

	@Override
	public List<BatchOtherPayCostCodeDto> getBatchOtherPayCostCodeList(Long batchId, Integer contractId) throws Exception {
		logger.info("BatchOtherPayCostCodeServiceImpl -> getBatchOtherPayCostCodeList");
		List<BatchOtherPayCostCodeDto> batchOtherPayCostCodeDtoList = new ArrayList<BatchOtherPayCostCodeDto>();
		try {
			batchOtherPayCostCodeDtoList = batchOtherPayCostCodeDao.getBatchOtherPayCostCodeList(batchId, contractId);
			return batchOtherPayCostCodeDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public BatchOtherPayCostCodeDto saveOrUpdateBatchOtherPayCostCode(BatchOtherPayCostCodeDto batchOtherPayCostCodeDto) throws Exception {
		logger.info("BatchOtherPayCostCodeServiceImpl -> saveOrUpdateBatchOtherPayCostCode");
		try {
			// save or update Batch OtherPay Cost Code
			BatchOtherPayCostCode batchOtherPayCostCode = new BatchOtherPayCostCode();
			// concurrency controll
			if (batchOtherPayCostCodeDto.getBatchOtherPayCostCodeId() != null && batchOtherPayCostCodeDto.getBatchOtherPayCostCodeId() > 0) {
				batchOtherPayCostCode = getEntityById(BatchOtherPayCostCode.class, batchOtherPayCostCodeDto.getBatchOtherPayCostCodeId());
				checkConcurrencyControl(batchOtherPayCostCodeDto.getUpdateCount(), batchOtherPayCostCode.getUpdateCount());
			}
			BeanUtils.copyProperties(batchOtherPayCostCodeDto, batchOtherPayCostCode);
			if (batchOtherPayCostCode.getBatchOtherPayCostCodeId() == null || batchOtherPayCostCode.getBatchOtherPayCostCodeId() <= 0) {
				batchOtherPayCostCode.setBatchOtherPayCostCodeId(null);
				batchOtherPayCostCode.setUpdateCount(0);
			} else {
				batchOtherPayCostCode.setUpdateCount(batchOtherPayCostCodeDto.getUpdateCount() + 1);
			}
			if (batchOtherPayCostCode.getBudgetTypeId() == null || batchOtherPayCostCode.getBudgetTypeId() == 0) {
				batchOtherPayCostCode.setBudgetTypeId(null);
			}
			if (batchOtherPayCostCode.getContractTypeId() == null || batchOtherPayCostCode.getContractTypeId() == 0) {
				batchOtherPayCostCode.setContractTypeId(null);
			}
			if (batchOtherPayCostCode.getHireLocationId() == null || batchOtherPayCostCode.getHireLocationId() == 0) {
				batchOtherPayCostCode.setHireLocationId(null);
			}
			if (batchOtherPayCostCode.getContractUnionScheduleId() == null || batchOtherPayCostCode.getContractUnionScheduleId().toString().equals(ApplicationConstants.EMPTY_STRING) || batchOtherPayCostCode.getContractUnionScheduleId() <= 0) {
				batchOtherPayCostCode.setContractUnionScheduleId(null);
			}
			if (batchOtherPayCostCode.getContractUnionScheduleOccupationId() == null || batchOtherPayCostCode.getContractUnionScheduleOccupationId().toString().equals(ApplicationConstants.EMPTY_STRING) || batchOtherPayCostCode.getContractUnionScheduleOccupationId() <= 0) {
				batchOtherPayCostCode.setContractUnionScheduleOccupationId(null);
			}
			batchOtherPayCostCode.setUpdateDatetime(new Date());
			//set effective date value
			batchOtherPayCostCode.setEffectiveDate("2008-01-01");
			batchOtherPayCostCode = batchOtherPayCostCodeDao.saveOrUpdateBatchOtherPayCostCode(batchOtherPayCostCode);
			BeanUtils.copyProperties(batchOtherPayCostCode, batchOtherPayCostCodeDto);
			return batchOtherPayCostCodeDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setBatchOtherPayCostCodeDao(BatchOtherPayCostCodeDao batchOtherPayCostCodeDao) {
		this.batchOtherPayCostCodeDao = batchOtherPayCostCodeDao;
	}

}
