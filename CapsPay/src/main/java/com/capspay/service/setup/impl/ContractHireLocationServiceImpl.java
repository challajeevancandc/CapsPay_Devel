package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.ContractHireLocationDao;
import com.capspay.dto.setup.ContractHireLocationDto;
import com.capspay.model.setup.ContractHireLocation;
import com.capspay.service.setup.ContractHireLocationService;

@Service(value = "contractHireLocationService")
@Transactional
public class ContractHireLocationServiceImpl implements ContractHireLocationService {
	private static final Logger logger = LoggerFactory
			.getLogger(ContractHireLocationServiceImpl.class);

	@Autowired
	ContractHireLocationDao contractHireLocationDao;

	@Override
	public List<ContractHireLocationDto> getContractHireLocationsList(final Long contractId, final String filterByParam, final String orderByParam) {
		List<ContractHireLocation> contractHireLocationList = contractHireLocationDao.getContractHireLocationsList(contractId, filterByParam, orderByParam);
		logger.info("ContractHireLocationServiceImpl -> getContractHireLocationsList");
		List<ContractHireLocationDto> result = new ArrayList<ContractHireLocationDto>();
		for(ContractHireLocation contractHireLocation : contractHireLocationList){
			ContractHireLocationDto contractHireLocationDto = new ContractHireLocationDto();
			BeanUtils.copyProperties(contractHireLocation, contractHireLocationDto);
			result.add(contractHireLocationDto);
		}
		return result;
		
	}

	@Override
	public void saveOrUpdateContractHireLocation(ContractHireLocation contractHireLocation) {
//		contractHireLocation.setUpdateUser(8264L);
		this.contractHireLocationDao.saveOrUpdateContractHireLocation(contractHireLocation);
		logger.info("ContractHireLocationServiceImpl -> saveOrUpdateContractHireLocation");
	}

	public void setContractHireLocationDao(ContractHireLocationDao contractHireLocationDao) {
		this.contractHireLocationDao = contractHireLocationDao;
	}
}
