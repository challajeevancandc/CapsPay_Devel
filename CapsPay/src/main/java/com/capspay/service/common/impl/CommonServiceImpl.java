package com.capspay.service.common.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.common.CommonDao;
import com.capspay.dto.setup.OfficeDto;
import com.capspay.dto.system.LocationDto;
import com.capspay.dto.system.LookupDto;
import com.capspay.dto.system.WorkStatusDto;
import com.capspay.model.common.Country;
import com.capspay.model.common.State;
import com.capspay.model.setup.Contract;
import com.capspay.model.setup.Office;
import com.capspay.model.system.HireLocation;
import com.capspay.model.system.Location;
import com.capspay.model.system.Lookup;
import com.capspay.model.system.WorkStatus;
import com.capspay.service.common.CommonService;

/**
 * common service implementation to pupulate the combos
 * @author kshahu
 *
 */

@Service(value = "commonService")
@Transactional
public class CommonServiceImpl implements CommonService {
	
	@Autowired
	CommonDao commonDao;
	
	@Override
	public List<LookupDto> getLookupComboList(String filterParam) {
		
		List<Lookup> lookupList = commonDao.getLookupComboList(filterParam);
		List<LookupDto> result = new ArrayList<LookupDto>();
		for (Lookup lookup : lookupList) {
			LookupDto lookupDto = new LookupDto();
			BeanUtils.copyProperties(lookup, lookupDto);
			result.add(lookupDto);
		}
		return result;
	}
	
	
	
	/*@Override
	public List<ContractDto> getContractsList(String filterParam) {
		List<Contract> contractsList = commonDao.getContractList(filterParam);
		List<ContractDto> result = new ArrayList<ContractDto>();
		for (Contract contract : contractsList) {
			ContractDto contractDto = new ContractDto();
			BeanUtils.copyProperties(contract, contractDto);
			result.add(contractDto);
		}
		return result;
	}*/
	
	@Override
	public List<Contract> getContractsList(String filterByParam,String orderByParam1,String orderByParam2) {
		List<Contract> contractsList = commonDao.getContractList(filterByParam,orderByParam1,orderByParam2);
		return contractsList;
	}

	@Override
	public List<Country> getCountryList(String filterParam) {
		List<Country> countryList = commonDao.getCountryList(filterParam);
		return countryList;
	}

	@Override
	public List<HireLocation> getHireLocationList(String filterParam) {
		List<HireLocation> hireLocationList = commonDao.getHireLocationList(filterParam);
		return hireLocationList;
	}

	@Override
	public List<State> getStateList(String filterParam) {
		List<State> stateList = commonDao.getStateList(filterParam);
		return stateList;
	}
	
	@Override
	public List<LocationDto> getLocationList(String filterParam) {
		List<Location> locationList = commonDao.getLocationList(filterParam);
		List<LocationDto> locationDtoList = new ArrayList<LocationDto>();
		for (Location location : locationList) {
			LocationDto locationDto = new LocationDto();
			BeanUtils.copyProperties(location, locationDto);
			locationDtoList.add(locationDto);
		}
		return locationDtoList;
	}
	
	@Override
	public List<OfficeDto> getOfficeList(String filterParam) {
		List<Office> officeList = commonDao.getOfficeList(filterParam);
		List<OfficeDto> officeDtoList = new ArrayList<OfficeDto>();
		for (Office office : officeList) {
			OfficeDto officeDto = new OfficeDto();
			BeanUtils.copyProperties(office, officeDto);
			officeDtoList.add(officeDto);
		}
		return officeDtoList;
	}
	
	/**
	 * to get the all Work Status List By Distinct Status
	 * 
	 * @author svangara
	 */
	
	@Override
	public List<WorkStatusDto> getWorkStatusListByDistinctStatus(String filterParam) {
		List<WorkStatus> workStatusList = commonDao.getWorkStatusListByDistinctStatus(filterParam);
		List<WorkStatusDto> workStatusDtoList = new ArrayList<WorkStatusDto>();
		for (WorkStatus workStatus : workStatusList) {
			WorkStatusDto workStatusDto = new WorkStatusDto();
			BeanUtils.copyProperties(workStatus, workStatusDto);
			workStatusDtoList.add(workStatusDto);
		}
		return workStatusDtoList;
	}

	public void setCommonDao(CommonDao commonDao) {
		this.commonDao = commonDao;
	}



	



	


	

}
