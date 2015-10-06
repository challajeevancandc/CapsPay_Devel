package com.capspay.service.system;

import java.util.List;

import com.capspay.dto.system.WorkZoneDto;

public interface WorkZoneService {

	List<WorkZoneDto> getWorkZoneList(String contractType, Long unionLocalId);

	WorkZoneDto saveOrUpateWorkZone(WorkZoneDto workZoneDto);
	
	List<WorkZoneDto> getWorkZoneComboList(String contractType, Long unionLocalId);
}
