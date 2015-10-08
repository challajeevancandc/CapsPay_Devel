package com.capspay.dao.common;

import java.util.List;

import com.capspay.model.common.Country;
import com.capspay.model.common.DeductionClass;
import com.capspay.model.common.State;

public interface CommonDao {

	List<Country> getCountryList(String filterParam);

	List<State> getStateList(String filterParam);
	
	List<DeductionClass> getDeductionClassComboList(String filterParam);
	
	List<Object[]> getEmployeeTypeComboList(String filterParam);
	
	<T> T getEntityById(Class<T> entity, Long id);
}
