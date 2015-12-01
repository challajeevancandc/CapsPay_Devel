package com.capspay.service.batch.Impl;

import java.text.SimpleDateFormat;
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


@Service("batchExpenseCostCodeService")
@Transactional
public class BatchExpenseCostCodeServiceImpl extends ConcurrencyControllServiceUtility implements BatchExpenseCostCodeService {
	
	
private static final Logger logger = LoggerFactory.getLogger(BatchExpenseCostCodeServiceImpl.class);
	
	SimpleDateFormat simpleDateFormat = new SimpleDateFormat("yyyy-M-dd");
	
	@Autowired
	BatchExpenseCostCodeDao batchExpenseCostCodeDao;

	@Override
	public List<BatchExpenseCostCodeDto> getBatchExpenseCostCodeList(Long batchId, Long contractId) throws Exception {
		logger.info("BatchExpenseCostCodeServiceImpl -> getBatchExpenseCostCodeList");
		List<BatchExpenseCostCodeDto> batchExpenseCostCodeDtoList = new ArrayList<BatchExpenseCostCodeDto>();
		try {
			batchExpenseCostCodeDtoList = batchExpenseCostCodeDao.getBatchExpenseCostCodeList(batchId, contractId);
			return batchExpenseCostCodeDtoList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public BatchExpenseCostCodeDto saveOrUpdateBatchExpenseCostCodeDto(BatchExpenseCostCodeDto batchExpenseCostCodeDto) throws Exception {
		logger.info("BatchExpenseCostCodeServiceImpl -> saveOrUpdateBatchExpenseCostCodeDto");
		try {
			//Date effectiveDate = simpleDateFormat.parse("2008-01-01");
			// save or update Batch Expense Cost Code
			BatchExpenseCostCode batchExpenseCostCode = new BatchExpenseCostCode();
			if (batchExpenseCostCodeDto.getBatchExpenseCostCodeId() != null && batchExpenseCostCodeDto.getBatchExpenseCostCodeId() > 0) {
				batchExpenseCostCode = getEntityById(BatchExpenseCostCode.class, batchExpenseCostCodeDto.getBatchExpenseCostCodeId());
				checkConcurrencyControl(batchExpenseCostCodeDto.getUpdateCount(), batchExpenseCostCode.getUpdateCount());
			}
			BeanUtils.copyProperties(batchExpenseCostCodeDto, batchExpenseCostCode);
			if (batchExpenseCostCode.getBatchExpenseCostCodeId() == null || batchExpenseCostCode.getBatchExpenseCostCodeId() <=0) {
				batchExpenseCostCode.setBatchExpenseCostCodeId(null);
				batchExpenseCostCode.setUpdateCount(0);
			} else {
				batchExpenseCostCode.setUpdateCount(batchExpenseCostCodeDto.getUpdateCount()+1);
			}
			batchExpenseCostCode.setUpdateDatetime(new Date());
			if (batchExpenseCostCode.getContractType() == null) {
				batchExpenseCostCode.setContractType("");
			}
			if (batchExpenseCostCode.getHireLocationId() == null || batchExpenseCostCode.getHireLocationId().toString() == "" || batchExpenseCostCode.getHireLocationId() <= 0) {
				batchExpenseCostCode.setHireLocationId(null);
			}
			if (batchExpenseCostCode.getContractUnionScheduleId() == null || batchExpenseCostCode.getContractUnionScheduleId().toString() == "" || batchExpenseCostCode.getContractUnionScheduleId() <=0 ) {
				batchExpenseCostCode.setContractUnionScheduleId(null);
			}
			if (batchExpenseCostCode.getContractUnionScheduleOccupationId() == null || batchExpenseCostCode.getContractUnionScheduleOccupationId().toString() == "" || batchExpenseCostCode.getContractUnionScheduleOccupationId() <=0 ) {
				batchExpenseCostCode.setContractUnionScheduleOccupationId(null);
			}
			//batchExpenseCostCode.setEffectiveDate(effectiveDate);
			batchExpenseCostCode = batchExpenseCostCodeDao.saveOrUpdateBatchExpenseCostCode(batchExpenseCostCode);
			BeanUtils.copyProperties(batchExpenseCostCode, batchExpenseCostCodeDto);
			if (batchExpenseCostCodeDto.getDeleted()!= 1) {
				batchExpenseCostCodeDto = batchExpenseCostCodeDao.getBatchExpenseCostCodeListById(batchExpenseCostCodeDto.getBatchExpenseCostCodeId());
			}
			return batchExpenseCostCodeDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	public void setBatchExpenseCostCodeDao(BatchExpenseCostCodeDao batchExpenseCostCodeDao) {
		this.batchExpenseCostCodeDao = batchExpenseCostCodeDao;
	}


}
