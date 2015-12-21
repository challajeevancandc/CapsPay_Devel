package com.capspay.service.projects;

import java.util.List;

import com.capspay.dto.combo.BatchHeaderComboDto;
import com.capspay.dto.projects.BatchDto;

public interface BatchService {

	List<BatchHeaderComboDto> getBatchHeaderComboList(final Integer projectId, final String batchStatus, final String batchType);

	List<BatchHeaderComboDto> getBatchHeaderComboByBatchNumber(final Long batchId, final Integer eorId, final Integer clientId);

	List<BatchDto> getBatchList(final Integer clientId, final Integer projectId, final String batchStatus, final Integer clientUser);

	BatchDto saveOrUpdateBatch(BatchDto batchDto);

}
