package com.capspay.service.batch;

import java.util.List;

import com.capspay.dto.batch.BatchFeeDto;

public interface BatchFeeService {
	
	public List<BatchFeeDto> getBatchFeeList(Integer batchId) throws Exception;
	
	public BatchFeeDto saveOrUpdateBatchFee(BatchFeeDto batchFeeDto) throws Exception;

}
