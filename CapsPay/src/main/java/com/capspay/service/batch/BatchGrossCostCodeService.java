package com.capspay.service.batch;

import java.util.List;

import com.capspay.dto.batch.BatchGrossCostCodeDto;

public interface BatchGrossCostCodeService {
	
	List<BatchGrossCostCodeDto> getBatchGrossCostCodeList(Integer batchId) throws Exception;

	BatchGrossCostCodeDto saveOrUpdateBatchGrossCostCode(BatchGrossCostCodeDto batchGrossCostCodeDto) throws Exception;
}
