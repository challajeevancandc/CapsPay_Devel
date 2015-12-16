package com.capspay.service.batch;

import java.util.List;

import com.capspay.dto.batch.BatchOtherPayCostCodeDto;

public interface BatchOtherPayCostCodeService {

	List<BatchOtherPayCostCodeDto> getBatchOtherPayCostCodeList(Long batchId, Integer contractId) throws Exception;

	BatchOtherPayCostCodeDto saveOrUpdateBatchOtherPayCostCode(BatchOtherPayCostCodeDto batchOtherPayCostCodeDto) throws Exception;
}
