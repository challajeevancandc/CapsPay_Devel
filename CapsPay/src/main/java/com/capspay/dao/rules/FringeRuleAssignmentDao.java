package com.capspay.dao.rules;

import java.util.List;

import com.capspay.dto.rules.FringeRuleAssignmentDto;
import com.capspay.model.rules.FringeRuleAssignment;

public interface FringeRuleAssignmentDao {

	List<FringeRuleAssignmentDto> getFringeRuleAssignmentList(Integer contractId);

	 FringeRuleAssignment saveOrUpdateFringeRuleAssignment(FringeRuleAssignment  fringeRuleAssignment);

	void deleteFringeRuleAssignment(List<FringeRuleAssignmentDto> fringeRuleAssignmentDto);
}
