package com.capspay.service.common;

import java.util.List;

import com.capspay.dto.common.CountryDto;
import com.capspay.dto.common.StateDto;
import com.capspay.dto.setup.ContractDto;
import com.capspay.dto.setup.OfficeDto;
import com.capspay.dto.system.HireLocationDto;
import com.capspay.dto.system.LocationDto;
import com.capspay.dto.system.LookupDto;
import com.capspay.dto.system.WorkStatusDto;
import com.capspay.model.common.Country;
import com.capspay.model.common.State;
import com.capspay.model.setup.Contract;
import com.capspay.model.setup.Office;
import com.capspay.model.system.HireLocation;
import com.capspay.model.system.Location;

public interface CommonService {
	List<LookupDto> getLookupComboList(String filterParam);
	/*List<ContractDto> getContractsList(String filterParam);*/
	List<ContractDto> getContractsList(String filterByParam,String orderByParam1,String orderByParam2);
	List<CountryDto> getCountryList(String filterParam);
	List<StateDto> getStateList(String filterParam);
	List<HireLocationDto> getHireLocationList(String filterParam);
	List<LocationDto> getLocationList(String filterParam);
	List<OfficeDto> getOfficeList(String filterParam);
	List<WorkStatusDto> getWorkStatusListByDistinctStatus(String filterParam);
}
