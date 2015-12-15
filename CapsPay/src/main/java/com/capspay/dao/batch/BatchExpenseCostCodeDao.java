package com.capspay.dao.batch;

import java.util.List;

import com.capspay.dto.batch.BatchExpenseCostCodeDto;
import com.capspay.model.batch.BatchExpenseCostCode;

public interface BatchExpenseCostCodeDao {

	List<BatchExpenseCostCodeDto> getBatchExpenseCostCodeList(Integer batchId, Integer contractId);

	BatchExpenseCostCode saveOrUpdateBatchExpenseCostCode(BatchExpenseCostCode batchExpenseCostCode);
}
