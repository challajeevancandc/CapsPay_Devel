package com.capspay.service.system;

import java.util.List;

import com.capspay.dto.combo.HireLocationComboDto;
import com.capspay.dto.system.HireLocationDto;

public interface HireLocationService {

	List<HireLocationDto> getAllHireLocationsDetails() throws Exception;

	HireLocationDto saveOrUpdateHireLocation(HireLocationDto hireLocationDto) throws Exception;
	
	List<HireLocationComboDto> getHireLocationComboList(String filterParam) throws Exception;
}
