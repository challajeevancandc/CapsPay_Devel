package com.capspay.service.common.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.common.CommonDao;
import com.capspay.dto.combo.BenefitGroupComboDto;
import com.capspay.dto.combo.ContractComboDto;
import com.capspay.dto.combo.GLAccountComboDto;
import com.capspay.dto.combo.HireLocationComboDto;
import com.capspay.dto.combo.HolidayDefinitionComboDto;
import com.capspay.dto.combo.LocationComboDto;
import com.capspay.dto.combo.LookupComboDto;
import com.capspay.dto.combo.OfficeComboDto;
import com.capspay.dto.combo.WorkStatusComboDto;
import com.capspay.dto.common.CountryDto;
import com.capspay.dto.common.StateDto;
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
	public List<LookupComboDto> getLookupComboList(String filterParam) {

		List<Object[]> lookupList = commonDao.getLookupComboList(filterParam);
		List<LookupComboDto> lookupComboDtoList = new ArrayList<LookupComboDto>();
		for (Object[] lookup : lookupList) {
			LookupComboDto lookupComboDto = new LookupComboDto();
			lookupComboDto.setId((Long) lookup[0]);
			lookupComboDto.setLookupName((String) lookup[1]);
			lookupComboDto.setValue((String) lookup[2]);
			lookupComboDto.setDescription((String) lookup[3]);
			lookupComboDtoList.add(lookupComboDto);
		}
		return lookupComboDtoList;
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
	public List<ContractComboDto> getContractsList(String filterByParam,
			String orderByParam1, String orderByParam2) {
		List<Object[]> contractList = commonDao.getContractList(filterByParam, orderByParam1, orderByParam2);
		List<ContractComboDto> contractComboDtoList = new ArrayList<ContractComboDto>();
		for (Object[] contract : contractList) {
			ContractComboDto contractComboDto = new ContractComboDto();
			contractComboDto.setId((Long) contract[0]);
			contractComboDto.setContractName((String) contract[1]);
			contractComboDto.setContractType((String) contract[2]);
			contractComboDto.setIsHideDriveTime((Integer) contract[3]);
			contractComboDtoList.add(contractComboDto);
		}
		return contractComboDtoList;
	}

	@Override
	public List<HireLocationComboDto> getHireLocationList(String filterParam) {
		List<Object[]> hireLocationList = commonDao.getHireLocationList(filterParam);
		List<HireLocationComboDto> hireLocationComboDtoList = new ArrayList<HireLocationComboDto>();
		for (Object[] hireLocation : hireLocationList) {
			HireLocationComboDto hireLocationComboDto = new HireLocationComboDto();
			hireLocationComboDto.setId((Long) hireLocation[0]);
			hireLocationComboDto.setHireLocationCode((String) hireLocation[1]);
			hireLocationComboDto.setHireLocationName((String) hireLocation[2]);
			hireLocationComboDtoList.add(hireLocationComboDto);
		}
		return hireLocationComboDtoList;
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
	public List<LocationComboDto> getLocationList(String filterParam) {
		List<Object[]> locationList = commonDao.getLocationList(filterParam);
		List<LocationComboDto> locationComboDtoList = new ArrayList<LocationComboDto>();
		for (Object[] location : locationList) {
			LocationComboDto locationComboDto = new LocationComboDto();
			locationComboDto.setId((Long) location[0]);
			locationComboDto.setLocCode((String) location[1]);
			locationComboDto.setLocName((String) location[2]);
			locationComboDtoList.add(locationComboDto);
		}
		return locationComboDtoList;
	}

	@Override
	public List<OfficeComboDto> getOfficeList(String filterParam) {
		List<Object[]> officeList = commonDao.getOfficeList(filterParam);
		List<OfficeComboDto> officeComboDtoList = new ArrayList<OfficeComboDto>();
		for (Object[] office : officeList) {
			OfficeComboDto officeComboDto = new OfficeComboDto();
			officeComboDto.setId((Long) office[0]);
			officeComboDto.setOfficeAbrev((String) office[1]);
			officeComboDto.setOfficeName((String) office[2]);
			officeComboDto.setVirtualOffice((Integer) office[3]);
			officeComboDtoList.add(officeComboDto);
		}
		return officeComboDtoList;
	}

	/**
	 * to get the all Work Status List By Distinct Status
	 * 
	 * @author svangara
	 */

	@Override
	public List<WorkStatusComboDto> getWorkStatusListByDistinctStatus(
			String filterParam) {
		List<Object[]> workStatusList = commonDao.getWorkStatusListByDistinctStatus(filterParam);
		List<WorkStatusComboDto> workStatusComboDtoList = new ArrayList<WorkStatusComboDto>();
		for (Object[] workStatus : workStatusList) {
			WorkStatusComboDto workStatusComboDto = new WorkStatusComboDto();
//			workStatusComboDto.setId((Long) workStatus[0]);
			workStatusComboDto.setWorkStatusDesc((String) workStatus[0]);
			workStatusComboDto.setWorkStatus((String) workStatus[1]);
			workStatusComboDtoList.add(workStatusComboDto);
		}
		return workStatusComboDtoList;
	}

	/**
	 * to get the all BenefitGroup
	 * 
	 * @author svangara
	 */
	
	@Override
	public List<BenefitGroupComboDto> getBenefitGroupList(String filterParam) {
		List<Object[]> benefitGroupList = commonDao.getBenefitGroupList(filterParam);
		List<BenefitGroupComboDto> benefitGroupComboDtoList = new ArrayList<BenefitGroupComboDto>();
		for (Object[] benefitGroup : benefitGroupList) {
			BenefitGroupComboDto benefitGroupComboDto = new BenefitGroupComboDto();
			benefitGroupComboDto.setId((Long) benefitGroup[0]);
			benefitGroupComboDto.setBenefitGroup((String) benefitGroup[1]);
			benefitGroupComboDto.setDescription((String) benefitGroup[2]);
			benefitGroupComboDtoList.add(benefitGroupComboDto);
		}
		return benefitGroupComboDtoList;
	}
	
	/**
	 * to get the all HolidayDefinition
	 * 
	 * @author svangara
	 */
	
	@Override
	public List<HolidayDefinitionComboDto> getHolidayList(String filterParam) {
		List<Object[]> holidayDefinitionList = commonDao.getHolidayList(filterParam);
		List<HolidayDefinitionComboDto> holidayDefinitionComboDtoList = new ArrayList<HolidayDefinitionComboDto>();
		for (Object[] holidayDefinition : holidayDefinitionList) {
			HolidayDefinitionComboDto holidayDefinitionComboDto = new HolidayDefinitionComboDto();
			holidayDefinitionComboDto.setId((Long) holidayDefinition[0]);
			holidayDefinitionComboDto.setHolidayCode((String) holidayDefinition[1]);
			holidayDefinitionComboDto.setHolidayName((String) holidayDefinition[2]);
			holidayDefinitionComboDto.setHolidayOrder((String) holidayDefinition[3]);
			holidayDefinitionComboDtoList.add(holidayDefinitionComboDto);
		}
		return holidayDefinitionComboDtoList;
	}
	
	/**
	 * to get the all GLAccount
	 * 
	 * @author svangara
	 */

	@Override
	public List<GLAccountComboDto> getGLAccountList(
			String filterParam) {
		List<Object[]> glAccountList = commonDao.getGLAccountList(filterParam);
		List<GLAccountComboDto> glAccountComboDtoList = new ArrayList<GLAccountComboDto>();
		for (Object[] glAccount : glAccountList) {
			GLAccountComboDto glAccountComboDto = new GLAccountComboDto();
//			workStatusComboDto.setId((Long) workStatus[0]);
			glAccountComboDto.setGlAcct((String) glAccount[0]);
			glAccountComboDto.setDescription((String) glAccount[1]);
			glAccountComboDtoList.add(glAccountComboDto);
		}
		return glAccountComboDtoList;
	}
	
	public void setCommonDao(CommonDao commonDao) {
		this.commonDao = commonDao;
	}

}
