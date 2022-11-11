package com.capspay.dao.rules;

import java.util.List;

import com.capspay.dto.rules.RestViolationRuleAssignmentDto;
import com.capspay.model.rules.RestViolationRuleAssignment;

public interface RestViolationRuleAssignmentDao {
	
	List<RestViolationRuleAssignmentDto> getRestViolationRuleAssignmentList(Integer contractId);
	
	RestViolationRuleAssignment saveOrUpdateRestViolationRuleAssignment(RestViolationRuleAssignment restViolationRuleAssignment);

	void deleteRestviolRuleAssignment(List<RestViolationRuleAssignmentDto> restViolationRuleAssignmentDto);

}
