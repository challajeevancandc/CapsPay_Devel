package com.capspay.service.setup.impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.setup.ContractHireLocationDao;
import com.capspay.dto.setup.ContractHireLocationDto;
import com.capspay.model.setup.ContractHireLocation;
import com.capspay.model.system.HireLocation;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.ContractHireLocationService;
import com.capspay.utils.ApplicationConstants;

@Service(value = "contractHireLocationService")
@Transactional
public class ContractHireLocationServiceImpl extends ConcurrencyControllServiceUtility implements ContractHireLocationService {
	
	private static final Logger logger = LoggerFactory.getLogger(ContractHireLocationServiceImpl.class);

	@Autowired
	ContractHireLocationDao contractHireLocationDao;

	@Override
	public List<ContractHireLocationDto> getContractHireLocationsList(Integer contractId, Integer isAddAllLocations, Integer updateUser) throws Exception {
		logger.info("ContractHireLocationServiceImpl -> getContractHireLocationsList");
		try {
			List<ContractHireLocationDto> contractHireLocationList = contractHireLocationDao.getContractHireLocationsList(contractId, isAddAllLocations, updateUser);
			return contractHireLocationList;
		} catch (Exception e) {
			throw e;
		}
	}

	@Override
	public ContractHireLocationDto saveOrUpdateContractHireLocation(ContractHireLocationDto contractHireLocationDto) throws Exception {
		logger.info("ContractHireLocationServiceImpl -> saveOrUpdateContractHireLocation");
		try {
			ContractHireLocation contractHireLocation = new ContractHireLocation();
			//Concurrency Control
			if (contractHireLocationDto.getContractHireLocationId() != null && contractHireLocationDto.getContractHireLocationId() > 0) {
				contractHireLocation = getEntityById(ContractHireLocation.class, contractHireLocationDto.getContractHireLocationId());
				checkConcurrencyControl(contractHireLocation.getUpdateCount(), contractHireLocationDto.getUpdateCount());
			}
			
			//Save/Update/Delete
			BeanUtils.copyProperties(contractHireLocationDto, contractHireLocation);
			if (contractHireLocation.getContractHireLocationId() == null || contractHireLocation.getContractHireLocationId() < 1) {
				contractHireLocation.setContractHireLocationId(null);
				contractHireLocation.setUpdateCount(0);
			} else {
				contractHireLocation.setUpdateCount(contractHireLocationDto.getUpdateCount() + 1);
			}
			contractHireLocation.setUpdateDatetime(new Date());
			contractHireLocation = this.contractHireLocationDao.saveOrUpdateContractHireLocation(contractHireLocation);
			BeanUtils.copyProperties(contractHireLocation,contractHireLocationDto);
			
			//Get ContractHire Location By Id
			if (contractHireLocationDto.getDeleted() != 1) {
				HireLocation hireLocation = this.contractHireLocationDao.getHireLocationById(contractHireLocation.getHireLocationId());
				contractHireLocationDto.setHireLocationCode(hireLocation.getHireLocationCode());
				contractHireLocationDto.setHireLocationName(hireLocation.getHireLocationName());
			}
			return contractHireLocationDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	public String deleteContractHireLocation(List<ContractHireLocationDto> contractHireLocationDto) {
		logger.info("ContractHireLocationServiceImpl -> deleteContractHireLocation");
		try {
		this.contractHireLocationDao.deleteContractHireLocation(contractHireLocationDto);
		return ApplicationConstants.RECORDS_DELETED;
		}
		catch(Exception e) {
			throw e;
		}
	}

	public void setContractHireLocationDao(ContractHireLocationDao contractHireLocationDao) {
		this.contractHireLocationDao = contractHireLocationDao;
	}
}
