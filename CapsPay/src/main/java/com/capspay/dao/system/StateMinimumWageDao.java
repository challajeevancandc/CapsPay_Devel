package com.capspay.dao.system;

import java.util.List;

import com.capspay.model.system.StateMinimumWage;

public interface StateMinimumWageDao {
	
	List<StateMinimumWage> getStateMinimumWageList();

	StateMinimumWage saveOrUpdateStateMinimumWage(StateMinimumWage stateMinimumWage);
	
}
