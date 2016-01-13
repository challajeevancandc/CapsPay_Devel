package com.capspay.service.system;

import java.util.List;

import com.capspay.dto.system.WorkZoneDto;

public interface WorkZoneService {

	List<WorkZoneDto> getWorkZoneList(String contractType, Integer unionLocalId) throws Exception;

	WorkZoneDto saveOrUpateWorkZone(WorkZoneDto workZoneDto) throws Exception;

	List<WorkZoneDto> getWorkZoneComboList(String contractType, Integer unionLocalId) throws Exception;

	List<WorkZoneDto> getWorkZoneComboListByUnionId(String contractType, String unionId) throws Exception;
}
