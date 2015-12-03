package com.capspay.dao.batch;

import java.util.List;

import com.capspay.dto.batch.BatchGrossCostCodeDto;
import com.capspay.model.batch.BatchGrossCostCode;

public interface BatchGrossCostCodeDao {

	List<BatchGrossCostCodeDto> getBatchGrossCostCodeList(Long batchId);

	BatchGrossCostCode saveOrUpdateBatchGrossCostCode(BatchGrossCostCode batchGrossCostCode);

	/*public Integer checkDuplicateBatchGrossCostCode(Long batchId);*/
}
