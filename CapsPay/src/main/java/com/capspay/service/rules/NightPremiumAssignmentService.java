package com.capspay.service.rules;

import java.util.List;

import com.capspay.dto.rules.NightPremiumAssignmentDto;

public interface NightPremiumAssignmentService {

	List<NightPremiumAssignmentDto> getNightPremiumAssignmentList(Long contractId) throws Exception;

	NightPremiumAssignmentDto saveOrUpdateNightPremiumAssignment(NightPremiumAssignmentDto nightPremiumAssignmentDto) throws Exception;
}
