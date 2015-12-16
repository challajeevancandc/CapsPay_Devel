package com.capspay.service.batch;

import java.util.List;

import com.capspay.dto.batch.BatchDeductionDto;
import com.capspay.dto.setup.DeductionTypeDto;

public interface BatchDeductionService {
	
	public List<DeductionTypeDto> getDeductionTypeComboList(String lookup, Integer isUnionDeduction, Integer isAllowForBatch, Integer isAllowForTc, Integer isRestrictToClient) throws Exception;
	
	public List<BatchDeductionDto> getBatchDeductionList(Long batchId) throws Exception;
	
	public BatchDeductionDto saveOrUpdateBatchDeduction(BatchDeductionDto batchDeductionDto) throws Exception;
	
	public String getBatchStatusById(Long batchId) throws Exception;
}
