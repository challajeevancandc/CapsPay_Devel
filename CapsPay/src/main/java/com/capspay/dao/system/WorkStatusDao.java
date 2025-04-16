package com.capspay.dao.system;

import java.util.List;

import com.capspay.dto.combo.TCWorkStatusComboDto;
import com.capspay.dto.combo.WorkStatusComboDto;
import com.capspay.dto.system.WorkStatusDto;
import com.capspay.model.system.WorkStatus;

public interface WorkStatusDao {

	List<WorkStatusDto> getWorkStatusList(String contractType, Integer unionLocalId);

	WorkStatus saveOrUpateWorkStatus(WorkStatus workStatus);

	List<WorkStatusComboDto> getWorkStatusComboListByDistinctStatus(String filterParam);

	List<WorkStatusComboDto> getWorkStatusComboListForDayType();

	List<WorkStatusComboDto> getWorkStatusComboListAddPayCode();

	List<WorkStatusComboDto> getWorkStatusComboListByStatus(String contractType, String workStatus);

	List<TCWorkStatusComboDto> getWorkStatusComboListByUnionId(String contractType, String unionId, Integer isInternalUser);

	List<TCWorkStatusComboDto> getWorkStatusByProjectIdAndUnionIdAndWorkStatus(Integer projectId, String unionId, Integer isInternalUser, String workStatus);
}
