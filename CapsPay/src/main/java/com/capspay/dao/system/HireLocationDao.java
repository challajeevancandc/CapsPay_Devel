package com.capspay.dao.system;

import java.util.List;

import com.capspay.model.system.*;

public interface HireLocationDao {

	List<HireLocation> getAllHireLocationsDetails();

	HireLocation saveOrUpdateHireLocation(HireLocation hireLocation);
	
	List<Object[]> getHireLocationComboList(String filterParam);
}
