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
import com.capspay.dto.setup.ContractUnionScheduleOccupationSearchDto;
import com.capspay.model.setup.ContractUnionScheduleOccupation;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.ContractUnionScheduleOccupationService;

/**
 * @author svangara
 *
 */
@Service(value = "contractUnionScheduleOccupationService")
@Transactional
public class ContractUnionScheduleOccupationServiceImpl extends ConcurrencyControllServiceUtility implements ContractUnionScheduleOccupationService {

	private static final Logger logger = LoggerFactory.getLogger(ContractUnionScheduleOccupationServiceImpl.class);
	
	@Autowired
	ContractUnionScheduleOccupationDao contractUnionScheduleOccupationDao;
	
	/**
	 * to get the all Contract Union Schedule Occupation combo list by contractUnionScheduleId
	 * 
	 * @author svangara
	 */

	@Override
	public List<ContractUnionScheduleOccupationComboDto> getContractUnionScheduleOccupationComboListByScheduleId(final Long contractUnionScheduleId) throws Exception {
		logger.info("ContractUnionScheduleOccupationServiceImpl -> getContractUnionScheduleOccupationComboListByScheduleId");
		try {
			List<ContractUnionScheduleOccupationComboDto> contractUnionScheduleOccupationComboList = contractUnionScheduleOccupationDao.getContractUnionScheduleOccupationComboListByScheduleId(contractUnionScheduleId);
			return contractUnionScheduleOccupationComboList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	/**
	 * get contract union schedule occupation list
	 */
	
	@Override
	public List<ContractUnionScheduleOccupationDto> getContractUnionScheduleOccupationList(final Long contractUnionScheduleId, final int isActive) throws Exception {
		logger.info("ContractUnionScheduleOccupationServiceImpl -> getContractUnionScheduleOccupationList");
		try {
			List<ContractUnionScheduleOccupationDto> contractUnionScheduleOccupationList = contractUnionScheduleOccupationDao.getContractUnionScheduleOccupationList(contractUnionScheduleId,isActive);
			return contractUnionScheduleOccupationList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	/**
	 *  adding/deleting/updating contract union schedule occupation
	 */
	
	@Override
	public ContractUnionScheduleOccupationDto saveOrUpdateContractUnionScheduleOccupation(ContractUnionScheduleOccupationDto contractUnionScheduleOccupationDto) throws Exception {
		logger.info("ContractUnionScheduleOccupationServiceImpl -> saveOrUpdateContractUnionScheduleOccupation");
		Long batchIdInPayCard = 0L;
		Long batchIdInDay = 0L;
		try {
			ContractUnionScheduleOccupation contractUnionScheduleOccupation = new ContractUnionScheduleOccupation();
			if (contractUnionScheduleOccupationDto.getDeleted() == 1 ) {
				batchIdInPayCard = contractUnionScheduleOccupationDao.checkScheduleOccupationInUseInPayCard(contractUnionScheduleOccupationDto.getContractUnionScheduleOccupationId());
				batchIdInDay = contractUnionScheduleOccupationDao.checkScheduleOccupationInUseOnDay(contractUnionScheduleOccupationDto.getContractUnionScheduleOccupationId());
			}
			
			if ((batchIdInPayCard != null && batchIdInPayCard > 0) || (batchIdInDay != null && batchIdInDay > 0)) {
				contractUnionScheduleOccupationDto.setUpdateCount(-2);
				contractUnionScheduleOccupationDto.setMessage("This Schedule Occupation is in use and cannot be deleted");
			} else {
				if (contractUnionScheduleOccupationDto.getContractUnionScheduleOccupationId() != null && contractUnionScheduleOccupationDto.getContractUnionScheduleOccupationId() > 0) {
					contractUnionScheduleOccupation = getEntityById(ContractUnionScheduleOccupation.class, contractUnionScheduleOccupationDto.getContractUnionScheduleOccupationId());
					checkConcurrencyControl(contractUnionScheduleOccupation.getUpdateCount(), contractUnionScheduleOccupationDto.getUpdateCount());
				}
				BeanUtils.copyProperties(contractUnionScheduleOccupationDto, contractUnionScheduleOccupation);
				if (contractUnionScheduleOccupation.getContractUnionScheduleOccupationId() == null) {
					contractUnionScheduleOccupation.setContractUnionScheduleOccupationId(null);
					contractUnionScheduleOccupation.setUpdateCount(0);
				} else {
					contractUnionScheduleOccupation.setUpdateCount(contractUnionScheduleOccupationDto.getUpdateCount() + 1);
				}
				contractUnionScheduleOccupation.setUpdateDatetime(new Date());
				if (contractUnionScheduleOccupation.getIsExecutive() == null) {
					contractUnionScheduleOccupation.setIsExecutive(0);
				}
				if (contractUnionScheduleOccupation.getIsCalcProdFee() == null) {
					contractUnionScheduleOccupation.setIsCalcProdFee(0);
				}
				contractUnionScheduleOccupation = contractUnionScheduleOccupationDao.saveOrUpdateContractUnionScheduleOccupation(contractUnionScheduleOccupation);
				BeanUtils.copyProperties(contractUnionScheduleOccupation, contractUnionScheduleOccupationDto);
			}
			return contractUnionScheduleOccupationDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public List<ContractUnionScheduleOccupationSearchDto> getContractUnionScheduleOccupationListByColumns(String occupationCode, String description) throws Exception {
		logger.info("ContractUnionScheduleOccupationServiceImpl -> getContractUnionScheduleOccupationListByColumns");
		List<ContractUnionScheduleOccupationSearchDto> contractUnionScheduleOccupationListByColumns = null;
		try {
			if (occupationCode == null) {
				occupationCode = "%";
			}
			if (description == null) {
				description = "%";
			}
			contractUnionScheduleOccupationListByColumns = contractUnionScheduleOccupationDao.getContractUnionScheduleOccupationListByColumns(occupationCode, description);
			return contractUnionScheduleOccupationListByColumns;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	public void setContractUnionScheduleOccupationDao(ContractUnionScheduleOccupationDao contractUnionScheduleOccupationDao) {
		this.contractUnionScheduleOccupationDao = contractUnionScheduleOccupationDao;
	}

}
