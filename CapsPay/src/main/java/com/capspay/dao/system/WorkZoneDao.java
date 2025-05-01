package com.capspay.dao.system;

import java.util.List;

import com.capspay.dto.system.WorkZoneDto;
import com.capspay.model.system.WorkZone;

public interface WorkZoneDao {

	List<WorkZoneDto> getWorkZoneList(String contractType, Integer unionLocalId);

	WorkZone saveOrUpateWorkZone(WorkZone workZone);

	List<WorkZoneDto> getWorkZoneComboList(String contractType, Integer unionLocalId);

	List<WorkZoneDto> getWorkZoneComboListByUnionId(String contractType, String unionId);

	List<WorkZoneDto> getWorkZoneByProjectIdAndUnionIdAndWorkZone(Integer projectId, String unionId, String workZone);
}
