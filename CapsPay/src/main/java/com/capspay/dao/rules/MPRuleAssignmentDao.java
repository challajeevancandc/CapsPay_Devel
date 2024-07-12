package com.capspay.dao.rules;

import java.util.List;

import com.capspay.dto.rules.MPRuleAssignmentDto;
import com.capspay.model.rules.MPRuleAssignment;

/**
 * @author apuppala
 *
 */
public interface MPRuleAssignmentDao {
	
	List<MPRuleAssignmentDto> getMPRuleAssignmentList(Integer contractId);
	
	MPRuleAssignment saveOrUpdateMPRuleAssignment(MPRuleAssignment mpRuleAssignment);

	void deleteMpRuleAssignment(List<MPRuleAssignmentDto> mpRuleAssignmentDto);

	String getUserName(Integer securityUserId);

}
