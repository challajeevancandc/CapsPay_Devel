package com.capspay.dao.system;

import java.util.List;

import com.capspay.dto.combo.WorkStatusComboDto;
import com.capspay.model.system.WorkStatus;

/**
 * DB layer to access the all system WorkStatus list
 * 
 * @author svangara
 * 
 */
public interface WorkStatusDao {

	List<WorkStatus> getWorkStatusList(String contractType, Long unionLocalId);

	WorkStatus saveOrUpateWorkStatus(WorkStatus workStatus);
	
	List<WorkStatusComboDto> getWorkStatusComboListByDistinctStatus(String filterParam);
	
	List<WorkStatusComboDto> getWorkStatusComboListForDayType();
	
	List<WorkStatusComboDto> getWorkStatusComboListAddPayCode();
	
	List<WorkStatusComboDto> getWorkStatusComboListByStatus(String contractType, String workStatus);
}
