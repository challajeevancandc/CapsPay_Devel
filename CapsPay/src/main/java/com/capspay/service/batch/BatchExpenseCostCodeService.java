package com.capspay.service.batch;

import java.util.List;

import com.capspay.dto.batch.BatchExpenseCostCodeDto;

public interface BatchExpenseCostCodeService {

	List<BatchExpenseCostCodeDto> getBatchExpenseCostCodeList(Long batchId, Integer contractId) throws Exception;

	BatchExpenseCostCodeDto saveOrUpdateBatchExpenseCostCode(BatchExpenseCostCodeDto batchExpenseCostCodeDto) throws Exception;
}
