package com.capspay.dao.inquiry;

import java.util.List;

import com.capspay.dto.inquiry.DuplicatePaymentDto;

public interface DuplicatePaymentDao {

	public List<DuplicatePaymentDto> getDuplicatePaymentList(Integer clientId, Integer projectId, Long batchId, Integer isCheckPaymentType, Integer isShowAllBatches, Integer isCheckPerformanceType, Integer isCheckCostCode, Integer isCheckCpjn, Integer isShowAllProjects, String workStartDateFrom, String workStartDateTo, Integer startIndex, Integer pageSize, String sortColumn, String sortOrder, String filter);
}
