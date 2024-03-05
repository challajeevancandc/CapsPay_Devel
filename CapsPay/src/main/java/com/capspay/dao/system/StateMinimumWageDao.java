package com.capspay.dao.system;

import java.util.List;

import com.capspay.dto.system.StateMinimumWageDto;
import com.capspay.model.system.StateMinimumWage;

public interface StateMinimumWageDao {

	List<StateMinimumWageDto> getStateMinimumWageList(Integer isShowAll);
	StateMinimumWage saveOrUpdateStateMinimumWage(StateMinimumWage stateMinimumWage);

}
