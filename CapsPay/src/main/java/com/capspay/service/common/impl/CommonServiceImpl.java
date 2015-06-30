package com.capspay.service.common.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.common.CommonDao;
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
import com.capspay.model.system.Lookup;
import com.capspay.model.system.WorkStatus;
import com.capspay.service.common.CommonService;

/**
 * common service implementation to pupulate the combos
 * 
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

		List<Object[]> lookupList = commonDao.getLookupComboList(filterParam);
		List<LookupDto> lookupDtoList = new ArrayList<LookupDto>();
		for (Object[] lookup : lookupList) {
			LookupDto lookupDto = new LookupDto();
			lookupDto.setId((Long) lookup[0]);
			lookupDto.setLookupName((String) lookup[1]);
			lookupDto.setValue((String) lookup[2]);
			lookupDto.setDescription((String) lookup[3]);
			lookupDtoList.add(lookupDto);
		}
		return lookupDtoList;
//		List<Lookup> lookupList = commonDao.getLookupComboList(filterParam);
//		List<LookupDto> result = new ArrayList<LookupDto>();
//		for (Lookup lookup : lookupList) {
//			LookupDto lookupDto = new LookupDto();
//			BeanUtils.copyProperties(lookup, lookupDto);
//			result.add(lookupDto);
//		}
//		return result;
	}

	/*
	 * @Override public List<ContractDto> getContractsList(String filterParam) {
	 * List<Contract> contractsList = commonDao.getContractList(filterParam);
	 * List<ContractDto> result = new ArrayList<ContractDto>(); for (Contract
	 * contract : contractsList) { ContractDto contractDto = new ContractDto();
	 * BeanUtils.copyProperties(contract, contractDto); result.add(contractDto);
	 * } return result; }
	 */

	@Override
	public List<ContractDto> getContractsList(String filterByParam,
			String orderByParam1, String orderByParam2) {
		List<Object[]> contractList = commonDao.getContractList(filterByParam, orderByParam1, orderByParam2);
		List<ContractDto> contractDtoList = new ArrayList<ContractDto>();
		for (Object[] contract : contractList) {
			ContractDto contractDto = new ContractDto();
			contractDto.setId((Long) contract[0]);
			contractDto.setContractName((String) contract[1]);
			contractDto.setContractType((String) contract[2]);
			contractDto.setIsHideDriveTime((Integer) contract[3]);
			contractDtoList.add(contractDto);
		}
		return contractDtoList;
		/*List<Contract> contractsList = commonDao.getContractList(filterByParam,
				orderByParam1, orderByParam2);
		return contractsList;*/
	}

	@Override
	public List<HireLocationDto> getHireLocationList(String filterParam) {
		List<Object[]> hireLocationList = commonDao.getHireLocationList(filterParam);
		List<HireLocationDto> hireLocationDtoList = new ArrayList<HireLocationDto>();
		for (Object[] hireLocation : hireLocationList) {
			HireLocationDto hireLocationDto = new HireLocationDto();
			hireLocationDto.setId((Long) hireLocation[0]);
			hireLocationDto.setHireLocationCode((String) hireLocation[1]);
			hireLocationDto.setHireLocationName((String) hireLocation[2]);
			hireLocationDtoList.add(hireLocationDto);
		}
		return hireLocationDtoList;
	}

	@Override
	public List<CountryDto> getCountryList(String filterParam) {
		List<Object[]> countryList = commonDao.getCountryList(filterParam);
		List<CountryDto> countryDtoList = new ArrayList<CountryDto>();
		for (Object[] country : countryList) {
			CountryDto countryDto = new CountryDto();
			countryDto.setId((Long) country[0]);
			countryDto.setIso((String) country[1]);
			countryDto.setName((String) country[2]);
			countryDtoList.add(countryDto);
		}
		return countryDtoList;
	}

	@Override
	public List<StateDto> getStateList(String filterParam) {
		List<Object[]> stateList = commonDao.getStateList(filterParam);
		List<StateDto> stateDtoList = new ArrayList<StateDto>();
		for (Object[] state : stateList) {
			StateDto stateDto = new StateDto();
			stateDto.setId((Long) state[0]);
			stateDto.setState((String) state[1]);
			stateDto.setName((String) state[2]);
			stateDtoList.add(stateDto);
		}
		return stateDtoList;
	}

	@Override
	public List<LocationDto> getLocationList(String filterParam) {
		List<Object[]> locationList = commonDao.getLocationList(filterParam);
		List<LocationDto> locationDtoList = new ArrayList<LocationDto>();
		for (Object[] location : locationList) {
			LocationDto locationDto = new LocationDto();
			locationDto.setId((Long) location[0]);
			locationDto.setLocCode((String) location[1]);
			locationDto.setLocName((String) location[2]);
			// BeanUtils.copyProperties(location, locationDto);
			locationDtoList.add(locationDto);
		}
		return locationDtoList;
	}

	@Override
	public List<OfficeDto> getOfficeList(String filterParam) {
		List<Object[]> officeList = commonDao.getOfficeList(filterParam);
		List<OfficeDto> officeDtoList = new ArrayList<OfficeDto>();
		for (Object[] office : officeList) {
			OfficeDto officeDto = new OfficeDto();
			officeDto.setId((Long) office[0]);
			officeDto.setOfficeAbrev((String) office[1]);
			officeDto.setOfficeName((String) office[2]);
			// BeanUtils.copyProperties(location, locationDto);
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
	public List<WorkStatusDto> getWorkStatusListByDistinctStatus(
			String filterParam) {
		List<Object[]> workStatusList = commonDao.getWorkStatusListByDistinctStatus(filterParam);
		List<WorkStatusDto> workStatusDtoList = new ArrayList<WorkStatusDto>();
		for (Object[] workStatus : workStatusList) {
			WorkStatusDto workStatusDto = new WorkStatusDto();
//			workStatusDto.setId((Long) workStatus[0]);
			workStatusDto.setWorkStatusDesc((String) workStatus[0]);
			workStatusDto.setWorkStatus((String) workStatus[1]);
			// BeanUtils.copyProperties(location, locationDto);
			workStatusDtoList.add(workStatusDto);
		}
		return workStatusDtoList;
		/*List<WorkStatus> workStatusList = commonDao
				.getWorkStatusListByDistinctStatus(filterParam);
		List<WorkStatusDto> workStatusDtoList = new ArrayList<WorkStatusDto>();
		for (WorkStatus workStatus : workStatusList) {
			WorkStatusDto workStatusDto = new WorkStatusDto();
			BeanUtils.copyProperties(workStatus, workStatusDto);
			workStatusDtoList.add(workStatusDto);
		}
		return workStatusDtoList;*/
	}

	public void setCommonDao(CommonDao commonDao) {
		this.commonDao = commonDao;
	}

}
