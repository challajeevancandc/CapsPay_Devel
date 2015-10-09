package com.capspay.service.setup.impl;

import java.util.Date;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.ContractUnionDeductionDao;
import com.capspay.dto.setup.ContractUnionDeductionDto;
import com.capspay.model.setup.ContractUnionDeduction;
import com.capspay.service.setup.ContractUnionDeductionService;
/**
 * @author svangara
 *
 */
@Service(value = "contractUnionDeductionService")
@Transactional
public class ContractUnionDeductionServiceImpl implements ContractUnionDeductionService {
private static final Logger logger = LoggerFactory.getLogger(ContractUnionDeductionServiceImpl.class);
	
	@Autowired
	ContractUnionDeductionDao contractUnionDeductionDao;
	
	/**
	 * get contract union deduction list
	 */
	
	@Override
	public List<ContractUnionDeductionDto> getContractUnionDeductionList(Long contractUnionId) {
		logger.info("ContractUnionDeductionServiceImpl -> getContractUnionDeductionList");
		List<ContractUnionDeductionDto> contractUnionDeductionDtoList = contractUnionDeductionDao.getContractUnionDeductionList(contractUnionId);
		return contractUnionDeductionDtoList;
	}
	

	/**
	 * adding/updating setup ContractUnionDeduction values to database.
	 */

	@Override
	public ContractUnionDeductionDto saveOrUpdateContractUnionDeduction(ContractUnionDeductionDto contractUnionDeductionDto) {
		
		ContractUnionDeduction contractUnionDeduction = new ContractUnionDeduction();
		BeanUtils.copyProperties(contractUnionDeductionDto, contractUnionDeduction);
		if (contractUnionDeduction.getContractUnionDeductionId() == null || contractUnionDeduction.getContractUnionDeductionId() < 1) {
			contractUnionDeduction.setContractUnionDeductionId(null);
			contractUnionDeduction.setUpdateCount(0);
			contractUnionDeduction.setCreateDatetime(new Date());
		}
		else{
			contractUnionDeduction.setUpdateCount(contractUnionDeductionDto.getUpdateCount()+1);
		}
		contractUnionDeduction.setUpdateDatetime(new Date());
		if (contractUnionDeduction.getInActiveReason() == null) {
			contractUnionDeduction.setInActiveReason("");
		}
		contractUnionDeduction = this.contractUnionDeductionDao.saveOrUpdateContractUnionDeduction(contractUnionDeduction);
		logger.info("ContractUnionDeductionServiceImpl -> saveOrUpdateContractUnionDeduction");
		BeanUtils.copyProperties(contractUnionDeduction, contractUnionDeductionDto);
		return contractUnionDeductionDto;
	}

	public void setContractUnionDeductionDao(ContractUnionDeductionDao contractUnionDeductionDao) {
		this.contractUnionDeductionDao = contractUnionDeductionDao;
	}
	
}
