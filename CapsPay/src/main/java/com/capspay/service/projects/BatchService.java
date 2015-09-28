package com.capspay.service.projects;

import java.util.List;

public interface BatchService {

	List<Object[]> getBatchList(final Long projectId, final String batchStatus, final String batchType);
	 
	List<Object[]> getBatchDetailByBatchNumber(final Long batchId, final Integer eorId, final Long clientId);
}
