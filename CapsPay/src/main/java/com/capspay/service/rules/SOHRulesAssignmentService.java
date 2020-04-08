package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.rules.SOHRulesAssignmentDto;

public interface SOHRulesAssignmentService {

	List<SOHRulesAssignmentDto> getSOHRuleAssignmentList(Integer contractId) throws Exception;
	
	SOHRulesAssignmentDto saveOrUpdateSOHRulesAssignment(SOHRulesAssignmentDto sohRulesAssignmentDto) throws Exception;
}