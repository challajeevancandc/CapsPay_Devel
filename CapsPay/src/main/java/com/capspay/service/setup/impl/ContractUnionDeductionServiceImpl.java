package com.capspay.service.setup.impl;

import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.ContractUnionDeductionDao;
import com.capspay.dto.setup.ContractUnionDeductionDto;
import com.capspay.model.setup.ContractUnionDeduction;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.ContractUnionDeductionService;
import com.capspay.utils.ApplicationConstants;


/**
 * @author svangara
 * 
 */
@Service(value = "contractUnionDeductionService")
@Transactional
public class ContractUnionDeductionServiceImpl extends ConcurrencyControllServiceUtility implements ContractUnionDeductionService {
	
	private static final Logger logger = LoggerFactory.getLogger(ContractUnionDeductionServiceImpl.class);

	@Autowired
	ContractUnionDeductionDao contractUnionDeductionDao;

	@Override
	public List<ContractUnionDeductionDto> getContractUnionDeductionList(Integer contractUnionId) throws Exception {
		logger.info("ContractUnionDeductionServiceImpl -> getContractUnionDeductionList");
		try {
			List<ContractUnionDeductionDto> contractUnionDeductionDtoList = contractUnionDeductionDao.getContractUnionDeductionList(contractUnionId);
			return contractUnionDeductionDtoList;
		} catch (Exception e) {
			throw e;
		}
	}

	@Override
	public ContractUnionDeductionDto saveOrUpdateContractUnionDeduction(ContractUnionDeductionDto contractUnionDeductionDto) throws Exception {
		logger.info("ContractUnionDeductionServiceImpl -> saveOrUpdateContractUnionDeduction");
		try {
			ContractUnionDeduction contractUnionDeduction = new ContractUnionDeduction();

			//Concurrency Control
			if (contractUnionDeductionDto.getContractUnionDeductionId() != null && contractUnionDeductionDto.getContractUnionDeductionId() > 0) {
				contractUnionDeduction = getEntityById(ContractUnionDeduction.class, contractUnionDeductionDto.getContractUnionDeductionId());
				checkConcurrencyControl(contractUnionDeduction.getUpdateCount(),contractUnionDeductionDto.getUpdateCount());
			}
			
			//Save/Update/Delete Contract Union Deduction
			BeanUtils.copyProperties(contractUnionDeductionDto,contractUnionDeduction);
			if (contractUnionDeduction.getContractUnionDeductionId() == null || contractUnionDeduction.getContractUnionDeductionId() < 1) {
				contractUnionDeduction.setContractUnionDeductionId(null);
				contractUnionDeduction.setUpdateCount(0);
				contractUnionDeduction.setCreateDatetime(new Date());
			} else {
				contractUnionDeduction.setUpdateCount(contractUnionDeductionDto.getUpdateCount() + 1);
			}
			if (contractUnionDeduction.getDeductionTypeId() == null || contractUnionDeduction.getDeductionTypeId() == 0) {
				contractUnionDeduction.setDeductionTypeId(null);
			}
			if (contractUnionDeduction.getVendorId() == null || contractUnionDeduction.getVendorId() == 0) {
				contractUnionDeduction.setVendorId(null);
			}
			if (contractUnionDeduction.getContractUnionId() == null || contractUnionDeduction.getContractUnionId() == 0) {
				contractUnionDeduction.setContractUnionId(null);
			}
			contractUnionDeduction.setUpdateDatetime(new Date());
			if (contractUnionDeduction.getInActiveReason() == null) {
				contractUnionDeduction.setInActiveReason(ApplicationConstants.EMPTY_STRING);
			}
			contractUnionDeduction = this.contractUnionDeductionDao.saveOrUpdateContractUnionDeduction(contractUnionDeduction);
			BeanUtils.copyProperties(contractUnionDeduction, contractUnionDeductionDto);
			return contractUnionDeductionDto;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setContractUnionDeductionDao(ContractUnionDeductionDao contractUnionDeductionDao) {
		this.contractUnionDeductionDao = contractUnionDeductionDao;
	}

}
