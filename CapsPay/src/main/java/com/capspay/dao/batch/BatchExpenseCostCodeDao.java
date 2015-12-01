package com.capspay.dao.batch;

import java.util.List;

import com.capspay.dto.batch.BatchExpenseCostCodeDto;
import com.capspay.model.batch.BatchExpenseCostCode;

public interface BatchExpenseCostCodeDao {
	
	List<BatchExpenseCostCodeDto> getBatchExpenseCostCodeList(Long BatchId, Long contractId);

	BatchExpenseCostCode saveOrUpdateBatchExpenseCostCode(BatchExpenseCostCode BatchExpenseCostCode);

	BatchExpenseCostCodeDto getBatchExpenseCostCodeListById(Long BatchExpenseCostCodeId);

}
