package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.ContractUnionDao;
import com.capspay.dto.setup.ContractUnionDto;
import com.capspay.dto.setup.UnionDto;
import com.capspay.model.setup.ContractUnions;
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

	@Override
	public List<ContractUnionDto> getContractUnionList(Long contractId) {
		logger.info("ContractUnionServiceImpl -> getContractUnionList");
		List<ContractUnions> ContractUnionList = contractUnionDao.getContractUnionList(contractId);
		List<ContractUnionDto> ContractUnionDtoList = new ArrayList<ContractUnionDto>();
		
		for (ContractUnions contractUnions : ContractUnionList) {
			ContractUnionDto contractUnionDto = new ContractUnionDto();
			BeanUtils.copyProperties(contractUnions, contractUnionDto);
			
			List<Union> unionList = contractUnions.getUnionList();
			List<UnionDto> unionDtoList = new ArrayList<UnionDto>();
			
			if (unionList != null && !unionList.isEmpty()) {
				for (Union union : unionList) {
					UnionDto unionDto = new UnionDto(); 
					BeanUtils.copyProperties(union, unionDto);
					unionDtoList.add(unionDto);
				}
			}
			contractUnionDto.setUnionList(unionDtoList);
			ContractUnionDtoList.add(contractUnionDto);
		}
		
		return ContractUnionDtoList;
	}

	@Override
	public ContractUnionDto saveOrUpdateContractUnion(ContractUnionDto contractUnionDto) {
		logger.info("ContractUnionServiceImpl -> saveOrUpdateContractUnion");
		
		ContractUnions contractUnions = new ContractUnions();
		BeanUtils.copyProperties(contractUnionDto, contractUnions);
		if(contractUnions.getContractUnionId() == null){
			contractUnions.setContractUnionId(null);
		}
		contractUnions = this.contractUnionDao.saveOrUpdateContractUnion(contractUnions);
		BeanUtils.copyProperties(contractUnions, contractUnionDto);
		return contractUnionDto;
	}

}
