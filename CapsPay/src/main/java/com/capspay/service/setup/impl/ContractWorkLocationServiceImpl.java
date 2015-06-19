package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.ContractWorkLocationDao;
import com.capspay.dto.setup.ContractDto;
import com.capspay.dto.setup.ContractWorkLocationDto;
import com.capspay.model.setup.Contract;
import com.capspay.model.setup.ContractWorkLocation;
import com.capspay.service.setup.ContractWorkLocationService;

@Service(value = "contractWorkLocationService")
@Transactional
public class ContractWorkLocationServiceImpl implements
		ContractWorkLocationService {

	@Autowired
	ContractWorkLocationDao contractWorkLocationDao;

	@Override
	public List<ContractWorkLocationDto> getContractWorkLocationsList(int id, String filterByParam,String orderByParam) {
		List<ContractWorkLocation> contractWorkLocationsList = contractWorkLocationDao.getContractWorkLocationsList(id, filterByParam, orderByParam);
		List<ContractWorkLocationDto> result = new ArrayList<ContractWorkLocationDto>();
		for (ContractWorkLocation contractWorkLocation : contractWorkLocationsList) {
			ContractWorkLocationDto contractWorkLocationDto = new ContractWorkLocationDto();
			BeanUtils.copyProperties(contractWorkLocation, contractWorkLocationDto);
			result.add(contractWorkLocationDto);
		}
		return result;
	}
	
	/**
	 * adding/updating setup contract work location values to database.
	 * @author svangara
	 */
	
	@Override
	public ContractWorkLocationDto saveOrUpdateContractWorkLocation(ContractWorkLocationDto contractWorkLocationDto) {
		contractWorkLocationDto.setUpdateUser(7003L);
		ContractWorkLocation contractWorkLocation = new ContractWorkLocation();
		BeanUtils.copyProperties(contractWorkLocationDto, contractWorkLocation);
		contractWorkLocation=this.contractWorkLocationDao.saveOrUpdateContractWorkLocation(contractWorkLocation);
		BeanUtils.copyProperties(contractWorkLocation, contractWorkLocationDto);
		return contractWorkLocationDto;
	}
	
	public void setContractWorkLocationDao(ContractWorkLocationDao contractWorkLocationDao) {
		this.contractWorkLocationDao = contractWorkLocationDao;
	}
}
