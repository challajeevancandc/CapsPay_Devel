package com.capspay.service.projects;

import java.util.List;

import com.capspay.dto.combo.BatchHeaderComboDto;

public interface BatchService {

	List<BatchHeaderComboDto> getBatchHeaderComboList(final Integer projectId, final String batchStatus, final String batchType);
	 
	List<BatchHeaderComboDto> getBatchHeaderComboByBatchNumber(final Long batchId, final Integer eorId, final Integer clientId);
}
