package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.rules.MPRuleAssignmentDto;

public interface MPRuleAssignmentService {
	
	List<MPRuleAssignmentDto> getMPRuleAssignmentList(Integer contractId) throws Exception;
	
	MPRuleAssignmentDto saveOrUpdateMPRuleAssignment(MPRuleAssignmentDto mpRuleAssignmentDto) throws Exception;

	String deleteMpRuleAssignment(List<MPRuleAssignmentDto> mpRuleAssignmentDto);

}
