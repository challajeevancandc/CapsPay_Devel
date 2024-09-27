package com.capspay.service.setup.impl;

import java.util.Date;
import java.util.List;

import org.apache.commons.lang3.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.setup.ContractDao;
import com.capspay.dto.combo.ContractComboDto;
import com.capspay.dto.combo.ContractTypeComboDto;
import com.capspay.dto.setup.ContractDto;
import com.capspay.model.setup.Contract;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.ContractService;

/**
 * 
 * @author pdevi
 * 
 */
@Service(value = "contractService")
@Transactional
public class ContractServiceImpl extends ConcurrencyControllServiceUtility implements ContractService {

	private static final Logger logger = LoggerFactory.getLogger(ContractServiceImpl.class);

	@Autowired
	private ContractDao contractDao;

	@Override
	public List<ContractDto> getContractsList(){
		logger.info("ContractsServiceImpl -> getContractsList");
		try {
			return contractDao.getContractList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public ContractDto saveOrUpdateContract(ContractDto contractDto) throws Exception {
		logger.info("contractsServiceImpl -> saveOrUpdateContract -> contractId: " + contractDto.getContractId() + " -> contractTypeId: " + contractDto.getContractTypeId() +" -> contractName: " + contractDto.getContractName());
		Integer count = 0;
		try {
			//Checking whether Contract is in Use or Not
			if (contractDto.getDeleted() == 1) {
				count = this.contractDao.isContractInUse(contractDto.getContractId());
			}
			
			if (count != null && count > 0) {
				contractDto.setUpdateCount(-2);
				contractDto.setDeleted(0);
			} else {
				
				Contract contract = new Contract();
				//Concurrency Control
				if (contractDto.getContractId() != null && contractDto.getContractId() > 0) {
					contract = getEntityById(Contract.class, contractDto.getContractId());
					checkConcurrencyControl(contract.getUpdateCount(), contractDto.getUpdateCount());
				}
				
				BeanUtils.copyProperties(contractDto, contract);
				//Save/Update/Delete Contract
				if (contract.getContractId() == null || contract.getContractId() < 1) {
					contract.setContractId(null);
					contract.setUpdateCount(0);
				} else {
					contract.setUpdateCount(contractDto.getUpdateCount() + 1);
				}
				if (contract.getContractTypeId() == null || contract.getContractTypeId() == 0) {
					contract.setContractTypeId(null);
				}
				if (StringUtils.isBlank(contract.getContractExpirationDate())) {
					contract.setContractExpirationDate(null);
				}
				
				contract.setUpdateDatetime(new Date());
				contract = this.contractDao.saveOrUpdateContract(contract);
				if (contractDto.getIsCopyContract() == 1) {
					this.contractDao.copyContract(contractDto.getFromContractId(), contract.getContractId(), contractDto.getUpdateUser());
				}
				BeanUtils.copyProperties(contract, contractDto);
			}
			
			return contractDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<ContractComboDto> getContractComboList() throws Exception {
		logger.info("contractsServiceImpl -> getContractComboList");
		try {
			return contractDao.getContractComboList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<ContractComboDto> getContractComboListForClient(Integer clientId, String contractType, Integer projectId) throws Exception {
		logger.info("contractsServiceImpl -> getContractComboListForClient -> clientId: " + clientId + ", contractType: " + contractType + ", projectId: " + projectId);
		try {
			List<ContractComboDto> contractComboDto = contractDao.getContractComboListForClient(clientId, contractType, projectId);
			return contractComboDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<ContractComboDto> getContractComboListForHourcard(Integer clientId, String contractType, Integer projectId) throws Exception {
		logger.info("contractsServiceImpl -> getContractComboListForHourcard -> clientId: " + clientId + ", contractType: " + contractType + ", projectId: " + projectId);
		try {
			List<ContractComboDto> contractComboDto = contractDao.getContractComboListForHourcard(clientId, contractType, projectId);
			return contractComboDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<ContractComboDto> getContractListByContractType(String contractType) throws Exception {
		logger.info("contractsServiceImpl -> getContractListByContractType contractType: "+contractType);
		try {
			List<ContractComboDto> contractComboDto = contractDao.getContractListByContractType(contractType);
			return contractComboDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<ContractTypeComboDto> getContractTypeComboList(Integer clientId, Integer projectId) throws Exception {
		logger.info("contractsServiceImpl -> getContractTypeComboList -> clientId: " + clientId + ", projectId: " + projectId);
		try {
			List<ContractTypeComboDto> contractTypeComboDto = contractDao.getContractTypeComboList(clientId, projectId);
			return contractTypeComboDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setContractDao(ContractDao contractDao) {
		this.contractDao = contractDao;
	}

}
