package com.capspay.dao.common;

import java.util.List;

import com.capspay.model.common.Country;
import com.capspay.model.common.State;
import com.capspay.model.setup.Contract;
import com.capspay.model.setup.Office;
import com.capspay.model.system.HireLocation;
import com.capspay.model.system.Location;
import com.capspay.model.system.Lookup;
import com.capspay.model.system.WorkStatus;

public interface CommonDao {
	
	List<Object[]> getContractList(String filterByParam,String orderByParam1,String orderByParam2);
	List<Object[]> getLookupComboList(String filterParam);
	List<Object[]> getCountryList(String filterParam);
	List<Object[]> getHireLocationList(String filterParam);
	List<Object[]> getStateList(String filterParam);
	List<Object[]> getLocationList(String filterParam);
	List<Object[]> getOfficeList(String filterParam);
	List<Object[]> getWorkStatusListByDistinctStatus(String filterParam);
}
