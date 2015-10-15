package com.capspay.dao.rules;

import java.util.List;
import com.capspay.dto.rules.NightPremiumAssignmentDto;
import com.capspay.model.rules.NightPremiumAssignment;

public interface NightPremiumAssignmentDao {

	List<NightPremiumAssignmentDto> getNightPremiumAssignmentList(Long contractId);

	NightPremiumAssignment saveOrUpdateNightPremiumAssignment(NightPremiumAssignment nightPremiumAssignment);
}
