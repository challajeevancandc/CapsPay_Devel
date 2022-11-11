package com.capspay.service.setup.impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.setup.ContractWorkLocationDao;
import com.capspay.dto.setup.ContractWorkLocationDto;
import com.capspay.model.setup.ContractWorkLocation;
import com.capspay.model.system.Location;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.ContractWorkLocationService;
import com.capspay.utils.ApplicationConstants;

@Service(value = "contractWorkLocationService")
@Transactional
public class ContractWorkLocationServiceImpl extends ConcurrencyControllServiceUtility implements ContractWorkLocationService {
	private static final Logger logger = LoggerFactory.getLogger(ContractWorkLocationServiceImpl.class);

	@Autowired
	ContractWorkLocationDao contractWorkLocationDao;

	@Override
	public List<ContractWorkLocationDto> getContractWorkLocationList(Integer contractId, Integer isAddAllLocations, Integer updateUser) throws Exception {
		logger.info("ContractWorkLocationServiceImpl -> getContractWorkLocationList");
		try {
			List<ContractWorkLocationDto> contractWorkLocationList = contractWorkLocationDao.getContractWorkLocationList(contractId, isAddAllLocations, updateUser);

			/*List<ContractWorkLocationDto> result = new ArrayList<ContractWorkLocationDto>();
			for (ContractWorkLocation contractWorkLocation : contractWorkLocationList) {
				ContractWorkLocationDto contractWorkLocationDto = new ContractWorkLocationDto();
				BeanUtils.copyProperties(contractWorkLocation,contractWorkLocationDto);

				Location location = contractWorkLocation.getLocationObj();
				contractWorkLocationDto.setLocationCode(location.getLocationCode());
				contractWorkLocationDto.setLocationName(location.getLocationName());
				result.add(contractWorkLocationDto);
			}*/
			return contractWorkLocationList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public ContractWorkLocationDto saveOrUpdateContractWorkLocation(ContractWorkLocationDto contractWorkLocationDto) throws Exception {
		logger.info("ContractWorkLocationServiceImpl -> saveOrUpdateContractWorkLocation");
		try {
			ContractWorkLocation contractWorkLocation = new ContractWorkLocation();
			
			//Concurrency Control
			if (contractWorkLocationDto.getContractWorkLocationId() != null && contractWorkLocationDto.getContractWorkLocationId() > 0) {
				contractWorkLocation = getEntityById(ContractWorkLocation.class, contractWorkLocationDto.getContractWorkLocationId());
				checkConcurrencyControl(contractWorkLocation.getUpdateCount(), contractWorkLocationDto.getUpdateCount());
			}
			BeanUtils.copyProperties(contractWorkLocationDto, contractWorkLocation);
			
			//Save/Update/Delete Contract WorkLocation
			if (contractWorkLocation.getContractWorkLocationId() == null || contractWorkLocation.getContractWorkLocationId() < 1) {
				contractWorkLocation.setContractWorkLocationId(null);
				contractWorkLocation.setUpdateCount(0);
			} else {
				contractWorkLocation.setUpdateCount(contractWorkLocationDto.getUpdateCount() + 1);
			}
			contractWorkLocation.setUpdateDatetime(new Date());
			contractWorkLocation = this.contractWorkLocationDao.saveOrUpdateContractWorkLocation(contractWorkLocation);

			BeanUtils.copyProperties(contractWorkLocation, contractWorkLocationDto);
			
			// getting the Location based upon location id
			if (contractWorkLocationDto.getDeleted() != 1) {
				Location location = this.contractWorkLocationDao.getLocationById(contractWorkLocation.getLocationId());
				contractWorkLocationDto.setLocationCode(location.getLocationCode());
				contractWorkLocationDto.setLocationName(location.getLocationName());
			}
			return contractWorkLocationDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	public String deleteContractWorkLocation(List<ContractWorkLocationDto> contractWorkLocationDto) {
		logger.info("ContractWorkLocationServiceImpl -> deleteContractWorkLocation");
		try {
		this.contractWorkLocationDao.deleteContractWorkLocation(contractWorkLocationDto);
		return ApplicationConstants.RECORDS_DELETED;
		}
		catch(Exception e) {
			throw e;
		}
	}

	public void setContractWorkLocationDao(ContractWorkLocationDao contractWorkLocationDao) {
		this.contractWorkLocationDao = contractWorkLocationDao;
	}
}
