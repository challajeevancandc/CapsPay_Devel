package com.capspay.dao.common;

import java.util.List;

import com.capspay.dto.combo.EmployeeTypeComboDto;
import com.capspay.model.common.Country;
import com.capspay.model.common.DeductionClass;
import com.capspay.model.common.State;

public interface CommonDao {

	List<Country> getCountryList(String filterParam);

	List<State> getStateList(String filterParam);
	
	List<DeductionClass> getDeductionClassComboList(String filterParam);
	
	List<EmployeeTypeComboDto> getEmployeeTypeComboList();
	
	<T> T getEntityById(Class<T> entity, Integer id);
	
	<T> T getEntityById(Class<T> entity, Long id);
}
