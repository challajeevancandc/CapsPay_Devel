package com.capspay.service.setup.impl;

import java.util.Date;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.ContractUnionScheduleDao;
import com.capspay.dto.combo.ContractUnionScheduleComboDto;
import com.capspay.dto.setup.ContractUnionScheduleDto;
import com.capspay.model.setup.ContractUnionSchedule;
import com.capspay.service.setup.ContractUnionScheduleService;

/**
 * @author apuppala
 *
 */
@Service(value = "contractUnionScheduleService")
@Transactional
public class ContractUnionScheduleServiceImpl implements ContractUnionScheduleService {

	private static final Logger logger = LoggerFactory.getLogger(ContractUnionScheduleServiceImpl.class);
	
	@Autowired
	ContractUnionScheduleDao contractUnionScheduleDao;
	
	/**
	 * get all Contract Union Schedule list of Setup section(admin)
	 * 
	 * @return
	 */
	@Override
	public List<ContractUnionScheduleDto> getContractUnionScheduleList(final Long contractUnionId) {
		logger.info("ContractUnionScheduleServiceImpl -> getContractUnionScheduleList");
		List<ContractUnionScheduleDto> contractUnionScheduleDtoList = this.contractUnionScheduleDao.getContractUnionScheduleList(contractUnionId);
		return contractUnionScheduleDtoList;
	}

	/**
	 * For adding/Updating/Deleting Contract Union Schedule
	 * 
	 */
	@Override
	public ContractUnionScheduleDto saveOrUpdateContractUnionSchedule(ContractUnionScheduleDto contractUnionScheduleDto) {
		logger.info("ContractUnionScheduleServiceImpl -> getContractUnionScheduleList");
		ContractUnionSchedule contractUnionSchedule = new ContractUnionSchedule();
		BeanUtils.copyProperties(contractUnionScheduleDto, contractUnionSchedule);
		if(contractUnionSchedule.getContractUnionScheduleId().equals("")||contractUnionSchedule.getContractUnionScheduleId()<=0) {
			contractUnionSchedule.setContractUnionScheduleId(null);
			contractUnionSchedule.setUpdateCount(0);
		}else{
			contractUnionSchedule.setUpdateCount(contractUnionScheduleDto.getUpdateCount());
		}
		contractUnionSchedule.setUpdateDateTime(new Date());
		
		contractUnionSchedule = this.contractUnionScheduleDao.saveOrUpdateContractUnionSchedule(contractUnionSchedule);
		BeanUtils.copyProperties(contractUnionSchedule, contractUnionScheduleDto);
		return contractUnionScheduleDto;
	}
	
	/**
	 * to get the all Contract Union Schedule combo list by contractUnionId
	 * 
	 * @author svangara
	 */

	@Override
	public List<ContractUnionScheduleComboDto> getContractUnionScheduleComboListByUnionId(Long contractUnionId) {
		logger.info("ContractUnionScheduleServiceImpl -> getContractUnionScheduleComboListByUnionId");
		List<ContractUnionScheduleComboDto> contractUnionScheduleComboListByUnionId = contractUnionScheduleDao.getContractUnionScheduleComboListByUnionId(contractUnionId);
		return contractUnionScheduleComboListByUnionId;
	}

	public void setContractUnionScheduleDao(ContractUnionScheduleDao contractUnionScheduleDao) {
		this.contractUnionScheduleDao = contractUnionScheduleDao;
	}

}
