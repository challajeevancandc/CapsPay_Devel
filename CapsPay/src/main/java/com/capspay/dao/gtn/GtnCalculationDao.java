package com.capspay.dao.gtn;

import com.capspay.dto.gtn.GtnBatchInfoDto;

public interface GtnCalculationDao {

	GtnBatchInfoDto getBatchInfo(Long batchId);

}
