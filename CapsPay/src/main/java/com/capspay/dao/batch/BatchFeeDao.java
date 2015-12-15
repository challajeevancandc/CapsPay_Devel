package com.capspay.dao.batch;

import java.util.List;

import com.capspay.dto.batch.BatchFeeDto;
import com.capspay.model.batch.BatchFee;

public interface BatchFeeDao {
	
	public List<BatchFeeDto> getBatchFeeList(Integer batchId);
	
	public BatchFee saveOrUpdateBatchFee(BatchFee batchFee);

}
