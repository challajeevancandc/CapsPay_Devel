package com.capspay.dao.system;

import java.util.List;

import com.capspay.model.system.WorkZone;

public interface WorkZoneDao {

	List<WorkZone> getWorkZoneList(String contractType, Long unionLocalId);

	WorkZone saveOrUpateWorkZone(WorkZone workZone);
}
