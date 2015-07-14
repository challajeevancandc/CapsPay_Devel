package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.ContractWorkLocationDao;
import com.capspay.dto.setup.ContractWorkLocationDto;
import com.capspay.model.setup.ContractWorkLocation;
import com.capspay.service.setup.ContractWorkLocationService;

@Service(value = "contractWorkLocationService")
@Transactional
public class ContractWorkLocationServiceImpl implements
		ContractWorkLocationService {
	private static final Logger logger = LoggerFactory
			.getLogger(ContractWorkLocationServiceImpl.class);

	@Autowired
	ContractWorkLocationDao contractWorkLocationDao;

	@Override
	public List<ContractWorkLocationDto> getContractWorkLocationsList(int id,
			String filterByParam, String orderByParam) {
		List<ContractWorkLocation> contractWorkLocationsList = contractWorkLocationDao
				.getContractWorkLocationsList(id, filterByParam, orderByParam);
		logger.info("ContractWorkLocationServiceImpl -> getContractWorkLocationsList");
		List<ContractWorkLocationDto> result = new ArrayList<ContractWorkLocationDto>();
		for (ContractWorkLocation contractWorkLocation : contractWorkLocationsList) {
			ContractWorkLocationDto contractWorkLocationDto = new ContractWorkLocationDto();
			BeanUtils.copyProperties(contractWorkLocation,
					contractWorkLocationDto);
			result.add(contractWorkLocationDto);
		}
		return result;
	}

	/**
	 * adding/updating setup contract work location values to database.
	 * 
	 * @author svangara
	 */

	@Override
	public ContractWorkLocationDto saveOrUpdateContractWorkLocation(
			ContractWorkLocationDto contractWorkLocationDto) {
		contractWorkLocationDto.setUpdateUser(7003L);
		ContractWorkLocation contractWorkLocation = new ContractWorkLocation();
		BeanUtils.copyProperties(contractWorkLocationDto, contractWorkLocation);
		contractWorkLocation = this.contractWorkLocationDao
				.saveOrUpdateContractWorkLocation(contractWorkLocation);
		logger.info("ContractWorkLocationServiceImpl -> saveOrUpdateContractWorkLocation");
		BeanUtils.copyProperties(contractWorkLocation, contractWorkLocationDto);
		return contractWorkLocationDto;
	}

	public void setContractWorkLocationDao(
			ContractWorkLocationDao contractWorkLocationDao) {
		this.contractWorkLocationDao = contractWorkLocationDao;
	}
}
