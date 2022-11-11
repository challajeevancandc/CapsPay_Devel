package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.rules.OTRuleAssignmentDto;

public interface OTRuleAssignmentService {
	
	List<OTRuleAssignmentDto> getOTRuleAssignmentList(Integer contractId) throws Exception;
	
	OTRuleAssignmentDto saveOrUpdateOTRuleAssignment(OTRuleAssignmentDto otRuleAssignmentDto) throws Exception;

	String deleteOTRuleAssignment(List<OTRuleAssignmentDto> otRuleAssignmentDto) throws Exception;

}
