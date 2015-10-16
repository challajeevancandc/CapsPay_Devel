package com.capspay.service.rules;

import java.util.List;
import com.capspay.dto.rules.FringeRuleAssignmentDto;

public interface FringeRuleAssignmentService {
	
	List<FringeRuleAssignmentDto> getFringeRuleAssignmentList(Long contractId) throws Exception;

	FringeRuleAssignmentDto saveOrUpdateFringeRuleAssignment(FringeRuleAssignmentDto fringeRuleAssignmentDto) throws Exception;
	
}
