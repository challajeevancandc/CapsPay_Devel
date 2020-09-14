package com.capspay.dao.rules;

import java.util.List;

import com.capspay.dto.rules.SOHRulesAssignmentDto;
import com.capspay.model.rules.SOHRuleAssignment;

public interface SOHRulesAssignmentDao {

	List<SOHRulesAssignmentDto> getSOHRuleAssignmentList(Integer contractId);
	
	SOHRuleAssignment saveOrUpdateSOHRulesAssignment(SOHRuleAssignment sohRuleAssignment);
}