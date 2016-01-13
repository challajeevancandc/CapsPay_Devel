package com.capspay.dao.projects;

import java.util.List;

import com.capspay.dto.combo.BatchHeaderComboDto;
import com.capspay.dto.projects.BatchDefaultDto;
import com.capspay.dto.projects.BatchDto;
import com.capspay.model.projects.Batch;
import com.capspay.model.projects.BatchDefault;

public interface BatchDao {
	
	List<BatchHeaderComboDto> getBatchHeaderComboList(final Integer projectId, final String batchStatus, final String batchType);
	
	List<BatchHeaderComboDto> getBatchHeaderComboByBatchNumber(final Long batchId, final Integer eorId, final Integer clientId);
	
	List<BatchDto> getBatchList(Integer clientId, Integer projectId, String batchStatus, Integer clientUser);
	
	List<BatchDefaultDto> getBatchDefaultList(Long batchId);
	
	Batch saveOrUpdateBatch(Batch batch);

	BatchDefault saveOrUpdateBatchDefault(BatchDefault batchDefault);
}
