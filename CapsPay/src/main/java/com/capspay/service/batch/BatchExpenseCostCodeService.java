package com.capspay.service.batch;

import java.util.List;

import com.capspay.dto.batch.BatchExpenseCostCodeDto;

public interface BatchExpenseCostCodeService {

	List<BatchExpenseCostCodeDto> getBatchExpenseCostCodeList(Long clientId, Long contractId) throws Exception;

	BatchExpenseCostCodeDto saveOrUpdateBatchExpenseCostCodeDto(BatchExpenseCostCodeDto clientExpenseCostCodeDto) throws Exception;
}
