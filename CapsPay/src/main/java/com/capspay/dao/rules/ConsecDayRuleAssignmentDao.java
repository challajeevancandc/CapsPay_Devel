package com.capspay.dao.rules;

import java.util.List;

import com.capspay.dto.rules.ConsecDayRuleAssignmentDto;
import com.capspay.model.rules.ConsecDayRuleAssignment;

public interface ConsecDayRuleAssignmentDao {
	
	List<ConsecDayRuleAssignmentDto> getConsecDayRuleAssignmentList(Integer contractId);
	
	ConsecDayRuleAssignment saveOrUpdateConsecDayRuleAssignment(ConsecDayRuleAssignment consecDayRuleAssignment);

	void deleteConsecRuleAssignment(List<ConsecDayRuleAssignmentDto> consecDayRuleAssignmentDto);

}
