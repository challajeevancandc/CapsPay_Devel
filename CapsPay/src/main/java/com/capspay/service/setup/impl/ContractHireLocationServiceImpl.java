package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.ContractHireLocationDao;
import com.capspay.dto.setup.ContractHireLocationDto;
import com.capspay.model.setup.ContractHireLocation;
import com.capspay.model.system.HireLocation;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.ContractHireLocationService;

@Service(value = "contractHireLocationService")
@Transactional
public class ContractHireLocationServiceImpl extends ConcurrencyControllServiceUtility implements ContractHireLocationService {
	private static final Logger logger = LoggerFactory.getLogger(ContractHireLocationServiceImpl.class);

	@Autowired
	ContractHireLocationDao contractHireLocationDao;

	/**
	 * Get all ContractHireLocation values from database and assign it to list of
	 * ContractHireLocation dtos.
	 */
	@Override
	public List<ContractHireLocationDto> getContractHireLocationsList(Long contractId) throws Exception {
		logger.info("ContractHireLocationServiceImpl -> getContractHireLocationsList");
		try {
			List<ContractHireLocation> contractHireLocationList = contractHireLocationDao.getContractHireLocationsList(contractId);
			List<ContractHireLocationDto> result = new ArrayList<ContractHireLocationDto>();
			for (ContractHireLocation contractHireLocation : contractHireLocationList) {
				ContractHireLocationDto contractHireLocationDto = new ContractHireLocationDto();
				BeanUtils.copyProperties(contractHireLocation, contractHireLocationDto);
				
				HireLocation hireLocation = contractHireLocation.getHireLocationObj();
				contractHireLocationDto.setHireLocationCode(hireLocation.getHireLocationCode());
				contractHireLocationDto.setHireLocationName(hireLocation.getHireLocationName());
				result.add(contractHireLocationDto);
			}
			return result;
		} catch (Exception e) {
			throw e;
		}
	}
	
	

	/**
	 * adding/updating  ContractHireLocation values to database.
	 */

	@Override
	public ContractHireLocationDto saveOrUpdateContractHireLocation(ContractHireLocationDto contractHireLocationDto) throws Exception {
		logger.info("ContractHireLocationServiceImpl -> saveOrUpdateContractHireLocation");
		try {
			ContractHireLocation contractHireLocation = new ContractHireLocation();
			if (contractHireLocationDto.getContractHireLocationId() != null && contractHireLocationDto.getContractHireLocationId() > 0) {
				contractHireLocation = getEntityById(ContractHireLocation.class,contractHireLocationDto.getContractHireLocationId());
				checkConcurrencyControl(contractHireLocation.getUpdateCount(),contractHireLocationDto.getUpdateCount());
			}
			BeanUtils.copyProperties(contractHireLocationDto, contractHireLocation);
			if (contractHireLocation.getContractHireLocationId() == null || contractHireLocation.getContractHireLocationId() < 1) {
				contractHireLocation.setContractHireLocationId(null);
				contractHireLocation.setUpdateCount(0);
			}
			else{
				contractHireLocation.setUpdateCount(contractHireLocationDto.getUpdateCount()+1);
			}
			contractHireLocation.setUpdateDatetime(new Date());
			contractHireLocation = this.contractHireLocationDao.saveOrUpdateContractHireLocation(contractHireLocation);
			BeanUtils.copyProperties(contractHireLocation, contractHireLocationDto);
			
			if(contractHireLocationDto.getDeleted() != 1){
			HireLocation hireLocation = this.contractHireLocationDao.getHireLocationById(contractHireLocation.getHireLocationId());
			contractHireLocationDto.setHireLocationCode(hireLocation.getHireLocationCode());
			contractHireLocationDto.setHireLocationName(hireLocation.getHireLocationName());
			}
			return contractHireLocationDto;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setContractHireLocationDao(ContractHireLocationDao contractHireLocationDao) {
		this.contractHireLocationDao = contractHireLocationDao;
	}
}
