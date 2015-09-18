package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.ContractDao;
import com.capspay.dto.combo.ContractComboDto;
import com.capspay.dto.setup.ContractDto;
import com.capspay.model.setup.Contract;
import com.capspay.service.setup.ContractsService;

/**
 * This service class performs CRUD operation for the hg_contract(setup
 * contracts) table
 * 
 * @author pdevi
 * 
 */
@Service(value = "contractService")
@Transactional
public class ContractServiceImpl implements ContractsService {
	
	private static final Logger logger = LoggerFactory.getLogger(ContractServiceImpl.class);

	@Autowired
	ContractDao contractDao;

	/**
	 * get all Contracts values from database and assign it to list of contract
	 * dtos.
	 */

	@Override
	public List<ContractDto> getContractsList(final Integer page, final Integer startIndex, final Integer pageSize, final String sortColumn, final String sortDirection, final String filter) {
		List<Contract> contractsList = contractDao.getContractList(page, startIndex, pageSize, sortColumn, sortDirection, filter);
		logger.info("ContractsServiceImpl -> getContractsList");
		List<ContractDto> result = new ArrayList<ContractDto>();
		for (Contract contract : contractsList) {
			ContractDto contractDto = new ContractDto();
			BeanUtils.copyProperties(contract, contractDto);
			result.add(contractDto);
		}
		return result;
	}

	/**
	 * method to get total count
	 */
	@Override
	public Long getTotalContracts(final String filter) {
		logger.info("ContractsServiceImpl -> getTotalContracts");
		return contractDao.getTotalContracts(filter);
	}

	/**
	 * adding/updating setup contract values to database.
	 */

	@Override
	public ContractDto saveOrUpdateContract(ContractDto contractDto) {
		Contract contract = new Contract();
		BeanUtils.copyProperties(contractDto, contract);
		if(contract.getContractId() ==  null || contract.getContractId() < 1){
			contract.setContractId(null);
			contract.setUpdateCount(0);
		} else {
			contract.setUpdateCount(contractDto.getUpdateCount() + 1);
		}
		contract.setUpdateDatetime(new Date());
		contract = this.contractDao.saveOrUpdateContract(contract);
		logger.info("contractsServiceImpl -> saveOrUpdateContract");
		BeanUtils.copyProperties(contract, contractDto);
		return contractDto;
	}

	@Override
	public List<ContractComboDto> getContractComboList(final String filterByParam,final String orderByParam1, final String orderByParam2) {
		logger.info("contractsServiceImpl -> getContractComboList");
		List<Contract> contractList = contractDao.getContractComboList(filterByParam, orderByParam1, orderByParam2);
		List<ContractComboDto> contractComboDtoList = new ArrayList<ContractComboDto>();
		for (Contract contract : contractList) {
			ContractComboDto contractComboDto = new ContractComboDto();
			contractComboDto.setContractId(contract.getContractId());
			contractComboDto.setContractName(contract.getContractName());
			contractComboDto.setContractType(contract.getContractType());
			contractComboDto.setIsHideDriveTime(contract.getIsHideDriveTime());
			contractComboDtoList.add(contractComboDto);
		}
		return contractComboDtoList;
	}

	public void setContractDao(ContractDao contractDao) {
		this.contractDao = contractDao;
	}

}
