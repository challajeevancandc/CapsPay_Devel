package com.capspay.dao.system;

import java.util.List;

import com.capspay.dto.system.HireLocationDto;
import com.capspay.model.system.*;

public interface HireLocationDao {

	List<HireLocationDto> getAllHireLocationsDetails();

	HireLocation saveOrUpdateHireLocation(HireLocation hireLocation);
	
	List<HireLocation> getHireLocationComboList(String filterParam);
}
