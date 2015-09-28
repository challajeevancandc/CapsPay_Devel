package com.capspay.dao.projects;

import java.util.List;

import com.capspay.model.projects.Batch;

public interface BatchDao {
	
	List<Object[]> getBatchList(final Long projectId, final String batchStatus, final String batchType);
	
	Batch getBatchDetailByBatchNumber(final Long batchId, final Integer eorId, final Long clientId);
}
