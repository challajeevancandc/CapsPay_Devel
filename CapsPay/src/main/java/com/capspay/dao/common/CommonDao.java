package com.capspay.dao.common;

import java.util.List;

import com.capspay.model.common.Country;
import com.capspay.model.common.State;
import com.capspay.model.setup.Contract;
import com.capspay.model.system.HireLocation;
import com.capspay.model.system.Location;
import com.capspay.model.system.Lookup;

public interface CommonDao {
	
	List<Contract> getContractList(String filterByParam,String orderByParam1,String orderByParam2);
	List<Lookup> getLookupComboList(String filterParam);
	List<Country> getCountryList(String filterParam);
	List<HireLocation> getHireLocationList(String filterParam);
	List<State> getStateList(String filterParam);
	List<Location> getLocationList(String filterParam);
}
