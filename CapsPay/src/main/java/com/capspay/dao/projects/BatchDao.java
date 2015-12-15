package com.capspay.dao.projects;

import java.util.List;

import com.capspay.dto.combo.BatchHeaderComboDto;

public interface BatchDao {
	
	List<BatchHeaderComboDto> getBatchHeaderComboList(final Integer projectId, final String batchStatus, final String batchType);
	
	List<BatchHeaderComboDto> getBatchHeaderComboByBatchNumber(final Integer batchId, final Integer eorId, final Integer clientId);
}
