package com.capspay.service.system;

import java.util.List;

import com.capspay.dto.system.StateMinimumWageDto;

public interface StateMinimumWageService {

	List<StateMinimumWageDto> getStateMinimumWageList(Integer isShowAll) throws Exception;
	StateMinimumWageDto saveOrUpdateStateMinimumWage(StateMinimumWageDto stateMinimumWageDto) throws Exception;
}
