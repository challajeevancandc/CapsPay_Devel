package com.capspay.service.rules;

import java.util.List;
import com.capspay.dto.rules.FringeRuleAssignmentDto;

public interface FringeRuleAssignmentService {
	
	List<FringeRuleAssignmentDto> getFringeRuleAssignmentList(Integer contractId) throws Exception;

	FringeRuleAssignmentDto saveOrUpdateFringeRuleAssignment(FringeRuleAssignmentDto fringeRuleAssignmentDto) throws Exception;

	String deleteFringeRuleAssignment(List<FringeRuleAssignmentDto> fringeRuleAssignmentDto);
	
}
