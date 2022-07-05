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

import com.capspay.dao.batch.BatchGrossCostCodeDao;
import com.capspay.dto.batch.BatchGrossCostCodeDto;
import com.capspay.model.batch.BatchGrossCostCode;
import com.capspay.service.batch.BatchGrossCostCodeService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;

@Service("batchGrossCostCodeService")
@Transactional
public class BatchGrossCostCodeServiceImpl extends ConcurrencyControllServiceUtility implements BatchGrossCostCodeService {

	private static final Logger logger = LoggerFactory.getLogger(BatchGrossCostCodeServiceImpl.class);

	@Autowired
	BatchGrossCostCodeDao batchGrossCostCodeDao;

	@Override
	public List<BatchGrossCostCodeDto> getBatchGrossCostCodeList(Long batchId) throws Exception {
		logger.info("BatchGrossCostCodeServiceImpl -> getBatchGrossCostCodeList");
		List<BatchGrossCostCodeDto> batchGrossCostCodeDtoList = new ArrayList<BatchGrossCostCodeDto>();
		try {
			batchGrossCostCodeDtoList = batchGrossCostCodeDao.getBatchGrossCostCodeList(batchId);
			return batchGrossCostCodeDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public BatchGrossCostCodeDto saveOrUpdateBatchGrossCostCode(BatchGrossCostCodeDto batchGrossCostCodeDto) throws Exception {
		logger.info("BatchGrossCostCodeServiceImpl -> saveOrUpdateBatchGrossCostCode");
		try {
			BatchGrossCostCode batchGrossCostCode = new BatchGrossCostCode();

			// Concurrency
			if (batchGrossCostCodeDto.getBatchGrossCostCodeId() != null && batchGrossCostCodeDto.getBatchGrossCostCodeId() > 0) {
				batchGrossCostCode = getEntityById(BatchGrossCostCode.class, batchGrossCostCodeDto.getBatchGrossCostCodeId());
				checkConcurrencyControl(batchGrossCostCode.getUpdateCount(), batchGrossCostCodeDto.getUpdateCount());
			}
			BeanUtils.copyProperties(batchGrossCostCodeDto, batchGrossCostCode);
			// Save/Update
			if (batchGrossCostCode.getBatchGrossCostCodeId() == null || batchGrossCostCode.getBatchGrossCostCodeId() <= 0) {
				batchGrossCostCode.setBatchGrossCostCodeId(null);
				batchGrossCostCode.setUpdateCount(0);
			} else {
				batchGrossCostCode.setUpdateCount(batchGrossCostCodeDto.getUpdateCount() + 1);
			}
			
			if (batchGrossCostCode.getContractId() == null || batchGrossCostCode.getContractId() == 0) {
				batchGrossCostCode.setContractId(null);
			}
			if (batchGrossCostCode.getContractUnionScheduleId() == null || batchGrossCostCode.getContractUnionScheduleId() == 0) {
				batchGrossCostCode.setContractUnionScheduleId(null);
			}
			if (batchGrossCostCode.getContractUnionId() == null || batchGrossCostCode.getContractUnionId() == 0) {
				batchGrossCostCode.setContractUnionId(null);
			}
			if (batchGrossCostCode.getContractUnionScheduleOccupationId() == null || batchGrossCostCode.getContractUnionScheduleOccupationId() == 0) {
				batchGrossCostCode.setContractUnionScheduleOccupationId(null);
			}
			batchGrossCostCode.setUpdateDatetime(new Date());
			batchGrossCostCode = batchGrossCostCodeDao.saveOrUpdateBatchGrossCostCode(batchGrossCostCode);
			BeanUtils.copyProperties(batchGrossCostCode, batchGrossCostCodeDto);
			return batchGrossCostCodeDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setBatchGrossCostCodeDao(BatchGrossCostCodeDao batchGrossCostCodeDao) {
		this.batchGrossCostCodeDao = batchGrossCostCodeDao;
	}
}
