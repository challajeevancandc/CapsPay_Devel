package com.capspay.dao.common;

import java.util.List;

import com.capspay.model.common.Country;
import com.capspay.model.common.State;

public interface CommonDao {

	List<Country> getCountryList(String filterParam);

	List<State> getStateList(String filterParam);

	List<Object[]> getDeductionClassList(String filterParam);
	
	List<Object[]> getEmployeeTypeComboList(String filterParam);
}
