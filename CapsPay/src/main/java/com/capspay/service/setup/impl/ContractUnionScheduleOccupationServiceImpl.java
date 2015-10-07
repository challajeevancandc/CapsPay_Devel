package com.capspay.service.setup.impl;

import java.util.Date;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.ContractUnionScheduleOccupationDao;
import com.capspay.dto.combo.ContractUnionScheduleOccupationComboDto;
import com.capspay.dto.setup.ContractUnionScheduleOccupationDto;
import com.capspay.model.setup.ContractUnionScheduleOccupation;
import com.capspay.service.setup.ContractUnionScheduleOccupationService;

/**
 * @author svangara
 *
 */
@Service(value = "contractUnionScheduleOccupationService")
@Transactional
public class ContractUnionScheduleOccupationServiceImpl implements ContractUnionScheduleOccupationService {

	private static final Logger logger = LoggerFactory.getLogger(ContractUnionScheduleOccupationServiceImpl.class);
	
	@Autowired
	ContractUnionScheduleOccupationDao contractUnionScheduleOccupationDao;
	
	/**
	 * to get the all Contract Union Schedule Occupation combo list by contractUnionScheduleId
	 * 
	 * @author svangara
	 */

	@Override
	public List<ContractUnionScheduleOccupationComboDto> getContractUnionScheduleOccupationComboListByScheduleId(final Long contractUnionScheduleId) {
		logger.info("ContractUnionScheduleOccupationServiceImpl -> getContractUnionScheduleOccupationComboListByScheduleId");
		List<ContractUnionScheduleOccupationComboDto> contractUnionScheduleOccupationComboList = contractUnionScheduleOccupationDao
				.getContractUnionScheduleOccupationComboListByScheduleId(contractUnionScheduleId);
		return contractUnionScheduleOccupationComboList;
	}
	
	/**
	 * get contract union schedule occupation list
	 */
	
	@Override
	public List<ContractUnionScheduleOccupationDto> getContractUnionScheduleOccupationList(final Long contractUnionScheduleId, final int isActive) {
		logger.info("ContractUnionScheduleOccupationServiceImpl -> getContractUnionScheduleOccupationList");
		List<ContractUnionScheduleOccupationDto> contractUnionScheduleOccupationList = contractUnionScheduleOccupationDao.getContractUnionScheduleOccupationList(contractUnionScheduleId,isActive);
		return contractUnionScheduleOccupationList;
	}
	
	/**
	 *  adding/deleting/updating contract union schedule occupation
	 */
	
	@Override
	public ContractUnionScheduleOccupationDto saveOrUpdateContractUnionScheduleOccupation(ContractUnionScheduleOccupationDto contractUnionScheduleOccupationDto) {
		ContractUnionScheduleOccupation contractUnionScheduleOccupation = new ContractUnionScheduleOccupation();
		BeanUtils.copyProperties(contractUnionScheduleOccupationDto, contractUnionScheduleOccupation);
		if(contractUnionScheduleOccupation.getContractUnionScheduleOccupationId() == null){
			contractUnionScheduleOccupation.setContractUnionScheduleOccupationId(null);
			contractUnionScheduleOccupation.setUpdateCount(0);
		}
		else{
			contractUnionScheduleOccupation.setUpdateCount(contractUnionScheduleOccupationDto.getUpdateCount()+1);
		}
		contractUnionScheduleOccupation.setUpdateDatetime(new Date());
		contractUnionScheduleOccupation = contractUnionScheduleOccupationDao.saveOrUpdateContractUnionScheduleOccupation(contractUnionScheduleOccupation);
		logger.info("ContractUnionScheduleOccupationServiceImpl -> saveOrUpdateContractUnionScheduleOccupation");
		BeanUtils.copyProperties(contractUnionScheduleOccupation, contractUnionScheduleOccupationDto);
		return contractUnionScheduleOccupationDto;
	}

	public void setContractUnionScheduleOccupationDao(ContractUnionScheduleOccupationDao contractUnionScheduleOccupationDao) {
		this.contractUnionScheduleOccupationDao = contractUnionScheduleOccupationDao;
	}

	

	

}
