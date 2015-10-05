package com.capspay.service.setup.impl;

import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.ContractUnionScheduleOccupationDao;
import com.capspay.dto.combo.ContractUnionScheduleOccupationComboDto;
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
	public List<ContractUnionScheduleOccupationComboDto> getContractUnionScheduleOccupationComboListByScheduleId(Long contractUnionScheduleId) {
		logger.info("ContractUnionScheduleServiceImpl -> getContractUnionScheduleOccupationComboListByScheduleId");
		List<ContractUnionScheduleOccupationComboDto> contractUnionScheduleOccupationComboList = contractUnionScheduleOccupationDao
				.getContractUnionScheduleOccupationComboListByScheduleId(contractUnionScheduleId);
		return contractUnionScheduleOccupationComboList;
	}

	public void setContractUnionScheduleOccupationDao(ContractUnionScheduleOccupationDao contractUnionScheduleOccupationDao) {
		this.contractUnionScheduleOccupationDao = contractUnionScheduleOccupationDao;
	}

}
