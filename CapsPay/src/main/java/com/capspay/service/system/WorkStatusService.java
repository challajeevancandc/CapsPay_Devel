package com.capspay.service.system;

import java.util.List;

import com.capspay.dto.combo.WorkStatusComboDto;

public interface WorkStatusService {

	List<WorkStatusComboDto> getWorkStatusComboListByDistinctStatus(
			String filterParam);
}
