package com.capspay.dao.projects;

import java.util.List;

public interface BatchDao {
	
	List<Object[]> getBatchList(final Long projectId, final String batchStatus, final String batchType);
	
	List<Object[]> getBatchDetailByBatchNumber(final Long batchId, final Integer eorId, final Long clientId);
}
