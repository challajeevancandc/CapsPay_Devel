package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.rules.RestViolationRuleAssignmentDto;

public interface RestViolationRuleAssignmentService {
	
	List<RestViolationRuleAssignmentDto> getRestViolationRuleAssignmentList(Long contractId) throws Exception;
	
	RestViolationRuleAssignmentDto saveOrUpdateRestViolationRuleAssignment(RestViolationRuleAssignmentDto restViolationRuleAssignmentDto) throws Exception;

}
