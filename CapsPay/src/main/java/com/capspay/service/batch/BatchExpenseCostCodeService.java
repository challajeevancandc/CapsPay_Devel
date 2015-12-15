package com.capspay.service.batch;

import java.util.List;

import com.capspay.dto.batch.BatchExpenseCostCodeDto;

public interface BatchExpenseCostCodeService {

	List<BatchExpenseCostCodeDto> getBatchExpenseCostCodeList(Integer batchId, Integer contractId) throws Exception;

	BatchExpenseCostCodeDto saveOrUpdateBatchExpenseCostCode(BatchExpenseCostCodeDto batchExpenseCostCodeDto) throws Exception;
}
