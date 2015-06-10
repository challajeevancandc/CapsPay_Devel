package com.capspay.service.system;

import java.util.List;

import com.capspay.dto.system.HireLocationDto;;

public interface HireLocationService {
	List<HireLocationDto> getAllHireLocationsDetails();
	void saveOrUpdateHireLocation(HireLocationDto hireLocationDto);
}
