package com.capspay.service.system;

import java.util.List;

import com.capspay.dto.combo.TCWorkStatusComboDto;
import com.capspay.dto.combo.WorkStatusComboDto;
import com.capspay.dto.system.WorkStatusDto;

public interface WorkStatusService {

	List<WorkStatusDto> getWorkStatusList(String contractType, Integer unionLocalId) throws Exception;

	WorkStatusDto saveOrUpateWorkStatus(WorkStatusDto workStatusDto) throws Exception;

	List<WorkStatusComboDto> getWorkStatusComboListByDistinctStatus(String filterParam) throws Exception;

	List<WorkStatusComboDto> getWorkStatusComboListForDayType() throws Exception;

	List<WorkStatusComboDto> getWorkStatusComboListAddPayCode() throws Exception;

	List<WorkStatusComboDto> getWorkStatusComboListByStatus(String contractType, String workStatus) throws Exception;

	List<TCWorkStatusComboDto> getWorkStatusComboListByUnionId(String contractType, String unionId, Integer isInternalUser) throws Exception;
}
