package com.capspay.service.common;

import java.util.List;

import com.capspay.dto.combo.DeductionClassComboDto;
import com.capspay.dto.combo.EmployeeTypeComboDto;
import com.capspay.dto.common.CountryDto;
import com.capspay.dto.common.StateDto;

public interface CommonService {

	List<CountryDto> getCountryList(String filterParam);

	List<StateDto> getStateList(Integer isEorGarnishment);

	List<DeductionClassComboDto> getDeductionClassComboList(String filterParam);
	
	List<EmployeeTypeComboDto> getEmployeeTypeComboList() throws Exception;
}
