package com.capspay.dao.common;

import java.util.List;

public interface CommonDao {

	List<Object[]> getCountryList(String filterParam);

	List<Object[]> getStateList(String filterParam);

	List<Object[]> getDeductionClassList(String filterParam);
	
	List<Object[]> getEmployeeTypeComboList(String filterParam);
}
