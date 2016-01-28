package com.capspay.service.eor;

import java.util.List;

import com.capspay.dto.eor.ConsolidateDto;

public interface ConsolidateService {

	List<ConsolidateDto> getConsolidateList(final Integer eorId, final Integer clientId, final Integer officeId, final Integer projectId, final Integer clientParentId, final Integer billingPoolId, final Integer userId, String batchDueDateFrom, String batchDueDateTo, Integer pageOffset, Integer pageLimit);
	public Integer getConsolidateListCount(final Integer eorId, final Integer clientId, final Integer officeId, final Integer projectId, final Integer clientParentId, final Integer billingPoolId, final Integer userId, String batchDueDateFrom, String batchDueDateTo, Integer pageOffset, Integer pageLimit);
}
