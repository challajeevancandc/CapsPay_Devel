package com.capspay.dao.rules;

import java.util.List;

import com.capspay.dto.rules.OTRuleAssignmentDto;

public interface OTRuleAssignmentDao {
	
	List<OTRuleAssignmentDto> getOTRuleAssignmentList(Long contractId);
}
