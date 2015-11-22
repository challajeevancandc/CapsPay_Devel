package com.capspay.service.common.impl;

import java.util.ArrayList;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.common.CommonDao;
import com.capspay.dto.combo.DeductionClassComboDto;
import com.capspay.dto.combo.EmployeeTypeComboDto;
import com.capspay.dto.common.CountryDto;
import com.capspay.dto.common.StateDto;
import com.capspay.model.common.Country;
import com.capspay.model.common.DeductionClass;
import com.capspay.model.common.State;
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
	private static final Logger logger = LoggerFactory.getLogger(CommonServiceImpl.class);
	
	@Autowired
	CommonDao commonDao;

	@Override
	public List<CountryDto> getCountryList(String filterParam) {
		List<Country> countryList = commonDao.getCountryList(filterParam);
		List<CountryDto> countryDtoList = new ArrayList<CountryDto>();
		for (Country country : countryList) {
			CountryDto countryDto = new CountryDto();
			countryDto.setId(country.getId());
			countryDto.setIso(country.getIso());
			countryDto.setName(country.getName());
			countryDtoList.add(countryDto);
		}
		return countryDtoList;
	}

	@Override
	public List<StateDto> getStateList(String filterParam) {
		List<State> stateList = commonDao.getStateList(filterParam);
		List<StateDto> stateDtoList = new ArrayList<StateDto>();
		for (State state : stateList) {
			StateDto stateDto = new StateDto();
			stateDto.setId(state.getId());
			stateDto.setState(state.getState());
			stateDto.setName(state.getName());
			stateDtoList.add(stateDto);
		}
		return stateDtoList;
	}

	/**
	 * to get the all DeductionClass
	 * 
	 * @author svangara
	 */

	@Override
	public List<DeductionClassComboDto> getDeductionClassComboList(String filterParam) {
		List<DeductionClass> deductionClassList = commonDao.getDeductionClassComboList(filterParam);
		List<DeductionClassComboDto> deductionClassComboDtoList = new ArrayList<DeductionClassComboDto>();
		for (DeductionClass deductionClass : deductionClassList) {
			DeductionClassComboDto deductionClassComboDto = new DeductionClassComboDto();
			deductionClassComboDto.setDeductionClassId(deductionClass.getDeductionClassId());
			deductionClassComboDto.setSymmetryTaxId(deductionClass.getSymmetryTaxId());
			deductionClassComboDto.setDescription(deductionClass.getDescription());
			deductionClassComboDtoList.add(deductionClassComboDto);
		}
		return deductionClassComboDtoList;
	}
	
	/**
	 * to get the all EmployeeType
	 * 
	 * @author svangara
	 */

	@Override
	public List<EmployeeTypeComboDto> getEmployeeTypeComboList() throws Exception {
		logger.info("CommonServiceImpl -> getEmployeeTypeComboList");
		try {
			List<EmployeeTypeComboDto> employeeTypeComboList = this.commonDao.getEmployeeTypeComboList();
			return employeeTypeComboList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	public void setCommonDao(CommonDao commonDao) {
		this.commonDao = commonDao;
	}

}
