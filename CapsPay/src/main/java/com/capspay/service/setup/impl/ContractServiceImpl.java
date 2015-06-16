package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import javax.transaction.Transactional;

import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.ContractDao;
import com.capspay.dto.setup.ContractDto;
import com.capspay.model.setup.Contract;
import com.capspay.service.setup.ContractsService;

/**
 * This service class performs CRUD operation for the hg_contract(setup contracts) table
 * @author kshahu
 *
 */
@Service(value = "contractService")
@Transactional
public class ContractServiceImpl implements ContractsService {

	@Autowired
	ContractDao contractDao;
	
	/**
	 * get all Contracts values from database and assign it to list of contract dtos.
	 */
	
	@Override
	public List<ContractDto> getContractsList() {
		List<Contract> contractsList = contractDao.getContractList();
		List<ContractDto> result = new ArrayList<ContractDto>();
		for (Contract contract : contractsList) {
			ContractDto contractDto = new ContractDto();
			BeanUtils.copyProperties(contract, contractDto);
			result.add(contractDto);
		}
		return result;
	}
	
	/**
	 * adding/updating setup contract values to database.
	 */
	
	@Override
	public ContractDto saveOrUpdateContract(ContractDto contractDto) {
		//int updateCount=0;
		//updateCount=(contractDto.getId() != null)?(contractDto.getUpdateCount()+1):0;
		//contractDto.setUpdateCount(updateCount);
		contractDto.setUpdateUser(8264L);
		/*Date today = new Date();
		contractDto.setUpdateDateTime(today);*/
		Contract contract = new Contract();
		BeanUtils.copyProperties(contractDto, contract);
		contract=this.contractDao.saveOrUpdateContract(contract);
		BeanUtils.copyProperties(contract, contractDto);
		return contractDto;
	}
	
	public void setContractDao(ContractDao contractDao) {
		this.contractDao = contractDao;
	}

}
