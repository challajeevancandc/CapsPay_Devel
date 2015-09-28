package com.capspay.service.projects;

import java.util.List;

import com.capspay.dto.projects.BatchDto;

public interface BatchService {

	List<Object[]> getBatchList(final Long projectId, final String batchStatus, final String batchType);
	 
	BatchDto getBatchDetailByBatchNumber(final Long batchId, final Integer eorId, final Long clientId);
}
