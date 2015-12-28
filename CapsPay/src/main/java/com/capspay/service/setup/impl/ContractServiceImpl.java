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

import com.capspay.dao.setup.ContractDao;
import com.capspay.dto.combo.ContractComboDto;
import com.capspay.dto.combo.ContractTypeComboDto;
import com.capspay.dto.setup.ContractDto;
import com.capspay.model.setup.Contract;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.ContractsService;

/**
 * 
 * @author pdevi
 * 
 */
@Service(value = "contractService")
@Transactional
public class ContractServiceImpl extends ConcurrencyControllServiceUtility implements ContractsService {

	private static final Logger logger = LoggerFactory.getLogger(ContractServiceImpl.class);

	@Autowired
	ContractDao contractDao;

	@Override
	public List<ContractDto> getContractsList() throws Exception {
		logger.info("ContractsServiceImpl -> getContractsList");
		try {
			return contractDao.getContractList();
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public ContractDto saveOrUpdateContract(ContractDto contractDto) throws Exception {
		logger.info("contractsServiceImpl -> saveOrUpdateContract");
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
				
				contract.setUpdateDatetime(new Date());
				contract = this.contractDao.saveOrUpdateContract(contract);
				if (contractDto.getIsCopyContract() == 1) {
					this.contractDao.copyContract(contractDto.getFromContractId(), contract.getContractId(), contractDto.getUpdateUser());
				}
				BeanUtils.copyProperties(contract, contractDto);
			}
			
			return contractDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public List<ContractComboDto> getContractComboList(final String filterByParam, final String orderByParam1,final String orderByParam2) throws Exception {
		logger.info("contractsServiceImpl -> getContractComboList");
		try {
			List<Contract> contractList = contractDao.getContractComboList(filterByParam, orderByParam1, orderByParam2);
			List<ContractComboDto> contractComboDtoList = new ArrayList<ContractComboDto>();
			for (Contract contract : contractList) {
				ContractComboDto contractComboDto = new ContractComboDto();
				contractComboDto.setContractId(contract.getContractId());
				contractComboDto.setContractName(contract.getContractName());
				contractComboDto.setContractTypeId(contract.getContractTypeId());
				contractComboDto.setIsHideDriveTime(contract.getIsHideDriveTime());
				contractComboDtoList.add(contractComboDto);
			}
			return contractComboDtoList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public List<ContractComboDto> getContractComboListForClient(Integer clientId, String contractType, Integer projectId) throws Exception {
		logger.info("contractsServiceImpl -> getContractComboListForClient");
		try {
			List<ContractComboDto> contractComboDto = contractDao.getContractComboListForClient(clientId, contractType, projectId);
			return contractComboDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public List<ContractTypeComboDto> getContractTypeComboList(Integer clientId, Integer projectId) throws Exception {
		logger.info("contractsServiceImpl -> getContractTypeComboList");
		try {
			List<ContractTypeComboDto> contractTypeComboDto = contractDao.getContractTypeComboList(clientId, projectId);
			return contractTypeComboDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	public void setContractDao(ContractDao contractDao) {
		this.contractDao = contractDao;
	}

}
