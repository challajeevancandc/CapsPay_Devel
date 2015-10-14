package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.rules.MPRuleAssignmentDto;

public interface MPRuleAssignmentService {
	
	List<MPRuleAssignmentDto> getMPRuleAssignmentList(Long contractId) throws Exception;
	
	MPRuleAssignmentDto saveOrUpdateMPRuleAssignment(MPRuleAssignmentDto mpRuleAssignmentDto) throws Exception;

}
