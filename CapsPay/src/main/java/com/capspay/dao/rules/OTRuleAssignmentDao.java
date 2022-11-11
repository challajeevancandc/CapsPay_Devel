package com.capspay.dao.rules;

import java.util.List;

import com.capspay.dto.rules.OTRuleAssignmentDto;
import com.capspay.model.rules.OtRuleAssignment;

public interface OTRuleAssignmentDao {
	
	List<OTRuleAssignmentDto> getOTRuleAssignmentList(Integer contractId);
	
	OtRuleAssignment saveOrUpdateOTRuleAssignment(OtRuleAssignment otRuleAssignment);

	void deleteOTRuleAssignment(List<OTRuleAssignmentDto> otRuleAssignmentDto);
}
