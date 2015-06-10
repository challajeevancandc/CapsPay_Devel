package com.capspay.dao.system;

import java.util.List;
import com.capspay.model.system.*;
public interface HireLocationDao {
	List<HireLocation> getAllHireLocationsDetails();
	void saveOrUpdateHireLocation(HireLocation hireLocation);
}
