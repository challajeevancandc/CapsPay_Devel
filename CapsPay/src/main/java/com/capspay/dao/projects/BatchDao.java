package com.capspay.dao.projects;

import java.util.List;

import com.capspay.dto.combo.BatchHeaderComboDto;
import com.capspay.dto.projects.BatchDto;
import com.capspay.model.projects.Batch;
import com.capspay.model.projects.BatchDefaults;

public interface BatchDao {
	
	List<BatchHeaderComboDto> getBatchHeaderComboList(final Integer projectId, final String batchStatus, final String batchType);
	
	List<BatchHeaderComboDto> getBatchHeaderComboByBatchNumber(final Long batchId, final Integer eorId, final Integer clientId);
	
	List<BatchDto> getBatchList(final Integer clientId, final Integer projectId, final String batchStatus, final Integer clientUser);
	
	Batch saveOrUpdateBatch(Batch batch);

	BatchDefaults saveOrUpdateBatchDefaults(BatchDefaults batchDefaults);
}
