package com.capspay.service.system;

import java.util.List;

import com.capspay.dto.combo.WorkStatusComboDto;
import com.capspay.dto.system.WorkStatusDto;

public interface WorkStatusService {

	List<WorkStatusDto> getWorkStatusList(String contractType, Long unionLocalId);

	WorkStatusDto saveOrUpateWorkStatus(WorkStatusDto workStatusDto);
	
	List<WorkStatusComboDto> getWorkStatusComboListByDistinctStatus(String filterParam);
	
	List<WorkStatusComboDto> getWorkStatusComboListForDayType();
	
	List<WorkStatusComboDto> getWorkStatusComboListAddPayCode();
}
