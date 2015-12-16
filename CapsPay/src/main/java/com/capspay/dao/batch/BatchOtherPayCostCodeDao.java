package com.capspay.dao.batch;

import java.util.List;

import com.capspay.dto.batch.BatchOtherPayCostCodeDto;
import com.capspay.model.batch.BatchOtherPayCostCode;

public interface BatchOtherPayCostCodeDao {
	
	List<BatchOtherPayCostCodeDto> getBatchOtherPayCostCodeList(Long batchId, Integer contractId);

	BatchOtherPayCostCode saveOrUpdateBatchOtherPayCostCode(BatchOtherPayCostCode batchOtherPayCostCode);
}
