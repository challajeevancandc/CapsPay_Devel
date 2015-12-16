package com.capspay.dao.batch;

import java.util.List;

import com.capspay.dto.batch.BatchFeeDto;
import com.capspay.model.batch.BatchFee;

public interface BatchFeeDao {
	
	public List<BatchFeeDto> getBatchFeeList(Long batchId);
	
	public BatchFee saveOrUpdateBatchFee(BatchFee batchFee);

}
