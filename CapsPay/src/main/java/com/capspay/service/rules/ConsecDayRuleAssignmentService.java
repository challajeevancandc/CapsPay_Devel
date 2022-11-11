package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.rules.ConsecDayRuleAssignmentDto;

public interface ConsecDayRuleAssignmentService {
	
	List<ConsecDayRuleAssignmentDto> getConsecDayRuleAssignmentList(Integer contractId) throws Exception;
	
	ConsecDayRuleAssignmentDto saveOrUpdateConsecDayRuleAssignment(ConsecDayRuleAssignmentDto consecDayRuleAssignmentDto) throws Exception;

	String deleteConsecRuleAssignment(List<ConsecDayRuleAssignmentDto> consecDayRuleAssignmentDto);

}
