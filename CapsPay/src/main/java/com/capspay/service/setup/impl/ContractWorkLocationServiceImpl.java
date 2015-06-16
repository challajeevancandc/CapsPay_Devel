package com.capspay.service.setup.impl;

import java.util.List;

import javax.transaction.Transactional;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.ContractWorkLocationDao;
import com.capspay.model.setup.ContractWorkLocation;
import com.capspay.service.setup.ContractWorkLocationService;

@Service(value = "contractWorkLocationService")
@Transactional
public class ContractWorkLocationServiceImpl implements
		ContractWorkLocationService {

	@Autowired
	ContractWorkLocationDao contractWorkLocationDao;

	@Override
	public List<ContractWorkLocation> getContractWorkLocationsList(String filterByParam,String orderByParam) {
		List<ContractWorkLocation> contractWorkLocationList = contractWorkLocationDao.getContractWorkLocationsList(filterByParam, orderByParam);
		return contractWorkLocationList;
	}

	@Override
	public void saveOrUpdateContractWorkLocation(
			ContractWorkLocation contractWorkLocation) {
		contractWorkLocation.setUpdateUser(8264L);	
		this.contractWorkLocationDao.saveOrUpdateContractWorkLocation(contractWorkLocation);
	}
	
	public void setContractWorkLocationDao(ContractWorkLocationDao contractWorkLocationDao) {
		this.contractWorkLocationDao = contractWorkLocationDao;
	}
}
