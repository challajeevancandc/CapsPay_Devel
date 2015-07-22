package com.capspay.service.common.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.common.CommonDao;
import com.capspay.dto.combo.DeductionClassComboDto;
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

	/**
	 * to get the all DeductionClass
	 * 
	 * @author svangara
	 */

	@Override
	public List<DeductionClassComboDto> getDeductionClassList(String filterParam) {
		List<Object[]> deductionClassList = commonDao
				.getDeductionClassList(filterParam);
		List<DeductionClassComboDto> deductionClassComboDtoList = new ArrayList<DeductionClassComboDto>();
		for (Object[] deductionClass : deductionClassList) {
			DeductionClassComboDto deductionClassComboDto = new DeductionClassComboDto();
			deductionClassComboDto.setId((Long) deductionClass[0]);
			deductionClassComboDto
					.setSymmetryTaxId((Integer) deductionClass[1]);
			deductionClassComboDto.setDescription((String) deductionClass[2]);
			deductionClassComboDtoList.add(deductionClassComboDto);
		}
		return deductionClassComboDtoList;
	}

	public void setCommonDao(CommonDao commonDao) {
		this.commonDao = commonDao;
	}

}
