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

import com.capspay.dao.setup.ContractUnionDao;
import com.capspay.dto.combo.ContractUnionComboDto;
import com.capspay.dto.setup.ContractUnionDto;
import com.capspay.model.setup.ContractUnion;
import com.capspay.model.setup.Union;
import com.capspay.service.setup.ContractUnionService;

/**
 * This service class performs CRUD operation for the hg_union_contract(setup
 * contract-Unions) table
 * 
 * @author apuppala
 * 
 */

@Service(value = "contractUnionService")
@Transactional
public class ContractUnionServiceImpl implements ContractUnionService {
	
	private static final Logger logger = LoggerFactory.getLogger(ContractUnionServiceImpl.class);
	
	@Autowired
	ContractUnionDao contractUnionDao;
 
	/**
	 * get contract union list based upon contract id
	 */
	
	@Override
	public List<ContractUnionDto> getContractUnionList(Long contractId) {
		logger.info("ContractUnionServiceImpl -> getContractUnionList");
		List<ContractUnion> ContractUnionList = contractUnionDao.getContractUnionList(contractId);
		List<ContractUnionDto> ContractUnionDtoList = new ArrayList<ContractUnionDto>();
		
		for (ContractUnion contractUnion : ContractUnionList) {
			ContractUnionDto contractUnionDto = new ContractUnionDto();
			BeanUtils.copyProperties(contractUnion, contractUnionDto);
			Union union = contractUnion.getUnion();
			contractUnionDto.setParentUnion(union.getParentUnion());
			contractUnionDto.setUnionId(union.getUnionId());
			contractUnionDto.setDescription(union.getDescription());
			ContractUnionDtoList.add(contractUnionDto);
		}
		
		return ContractUnionDtoList;
	}

	/**
	 * save or update contract union
	 */
		
	@Override
	public ContractUnionDto saveOrUpdateContractUnion(ContractUnionDto contractUnionDto) {
		logger.info("ContractUnionServiceImpl -> saveOrUpdateContractUnion");
		ContractUnion contractUnion = new ContractUnion();
		BeanUtils.copyProperties(contractUnionDto, contractUnion);
		if(contractUnion.getContractUnionId() == null || contractUnion.getContractUnionId() < 1){
			contractUnion.setContractUnionId(null);
			contractUnion.setUpdateCount(0);
		}
		else{
			contractUnion.setUpdateCount(contractUnionDto.getUpdateCount() + 1);
		}
		contractUnion.setUpdateDatetime(new Date());
		
		if(contractUnion.getDeleted() == 1 ){
			Long cnt = contractUnionDao.checkContractUnionIsInUseOrNot(contractUnion.getUnionLocalId());
			if(cnt > 0){
				// -2 -> if contract union is  in use we can not delete
				contractUnion.setUpdateCount(-2);
			}
			else{
				// delete(update) if not in use
				contractUnion = this.contractUnionDao.saveOrUpdateContractUnion(contractUnion);
			}
		}
		else{
			Long cnt = contractUnionDao.checkContractUnionExistsOrNot(contractUnion.getUnionLocalId(), contractUnion.getContractId());
			if(cnt > 0){
				// -1 -> if contract union is  already exists for this contract id 
				contractUnion.setUpdateCount(-1);
			}
			else{
				// insert/update contract union
				contractUnion = this.contractUnionDao.saveOrUpdateContractUnion(contractUnion);
			}
		}
		
		//contractUnion = this.contractUnionDao.saveOrUpdateContractUnion(contractUnion);
		BeanUtils.copyProperties(contractUnion, contractUnionDto);
		if(contractUnionDto.getDeleted() == 0){
			Union union = this.contractUnionDao.getUnionByUnionLocalId(contractUnionDto.getUnionLocalId());
			contractUnionDto.setDescription(union.getDescription());
			contractUnionDto.setParentUnion(union.getParentUnion());
			contractUnionDto.setUnionId(union.getUnionId());
		}
		return contractUnionDto;
	}
	
	/**
	 * get missing contract union list based upon contract Id
	 */
	
	@Override
	public List<Object[]> getMissingContractUnionComboListByContractId(final Long contractId) {
		logger.info("ContractUnionServiceImpl -> getMissingContractUnionComboListByContractId");
		List<Object[]> missingContractUnionList = new ArrayList<Object[]>();
		try {
			missingContractUnionList = contractUnionDao.getMissingContractUnionComboListByContractId(contractId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return missingContractUnionList;
	}

	@Override
	public ContractUnionDto copyUnion(Long contractId,Long unionLocalId,Long contractIdTo,Long unionLocalIdTo,Long updateUser) {
		logger.info("ContractUnionServiceImpl -> copyUnion");
		contractUnionDao.copyUnion(contractId, unionLocalId, contractIdTo, unionLocalIdTo, updateUser);
		return null;
	}

	/**
	 * to get the all Union combo list by Contact Type
	 * 
	 * @author svangara
	 */

	@Override
	public List<ContractUnionComboDto> getContractUnionComboListByContractId(Long contractId) {
		logger.info("UnionServiceImpl -> getContractUnionComboListByContractId");
		List<ContractUnionComboDto> contractUnionComboListByContractId = contractUnionDao.getContractUnionComboListByContractId(contractId);
		return contractUnionComboListByContractId;
	}

	public void setContractUnionDao(ContractUnionDao contractUnionDao) {
		this.contractUnionDao = contractUnionDao;
	}
	
	
}
