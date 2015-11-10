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
			throw e;
		}
	}
	
	/**
	 *  adding/deleting/updating contract union schedule occupation
	 */
	
	@Override
	public ContractUnionScheduleOccupationDto saveOrUpdateContractUnionScheduleOccupation(ContractUnionScheduleOccupationDto contractUnionScheduleOccupationDto) throws Exception {
		logger.info("ContractUnionScheduleOccupationServiceImpl -> saveOrUpdateContractUnionScheduleOccupation");
		try {
			ContractUnionScheduleOccupation contractUnionScheduleOccupation = new ContractUnionScheduleOccupation();
			if (contractUnionScheduleOccupationDto.getContractUnionScheduleOccupationId() != null && contractUnionScheduleOccupationDto.getContractUnionScheduleOccupationId() > 0) {
				contractUnionScheduleOccupation = getEntityById(ContractUnionScheduleOccupation.class,contractUnionScheduleOccupationDto.getContractUnionScheduleOccupationId());
				checkConcurrencyControl(contractUnionScheduleOccupation.getUpdateCount(),contractUnionScheduleOccupationDto.getUpdateCount());
			}
			BeanUtils.copyProperties(contractUnionScheduleOccupationDto, contractUnionScheduleOccupation);
			if(contractUnionScheduleOccupation.getContractUnionScheduleOccupationId() == null){
				contractUnionScheduleOccupation.setContractUnionScheduleOccupationId(null);
				contractUnionScheduleOccupation.setUpdateCount(0);
			}
			else{
				contractUnionScheduleOccupation.setUpdateCount(contractUnionScheduleOccupationDto.getUpdateCount()+1);
			}
			contractUnionScheduleOccupation.setUpdateDatetime(new Date());
			if(contractUnionScheduleOccupation.getIsExecutive() == null){
				contractUnionScheduleOccupation.setIsExecutive(0);
			}
			if(contractUnionScheduleOccupation.getIsCalcProdFee() == null){
				contractUnionScheduleOccupation.setIsCalcProdFee(0);
			}
			
			String batchId = "";
			if(contractUnionScheduleOccupation.getDeleted() == 1 ){
				batchId = contractUnionScheduleOccupationDao.checkScheduleOccupationInUseInPayCard(contractUnionScheduleOccupation.getContractUnionScheduleOccupationId());
				if(batchId != null){
					// -2 -> if contract union schedule occupation in use in any batch or not
					contractUnionScheduleOccupation.setUpdateCount(-2);
					contractUnionScheduleOccupationDto.setMessage("This occupation is most recently in use in batch "+batchId);
				}
				else{
					batchId = contractUnionScheduleOccupationDao.checkScheduleOccupationInUseOnDay(contractUnionScheduleOccupation.getContractUnionScheduleOccupationId());
					if(batchId != null){
						// -2 -> if contract union schedule occupation in use in any batch or not
						contractUnionScheduleOccupation.setUpdateCount(-2);
						contractUnionScheduleOccupationDto.setMessage("This occupation is most recently in use in batch "+batchId);
					} else {
						// delete(update) if not in use
						contractUnionScheduleOccupation = contractUnionScheduleOccupationDao.saveOrUpdateContractUnionScheduleOccupation(contractUnionScheduleOccupation);
					}
				}
			}
			else{
				//insert and update contract union schedule occupation
				contractUnionScheduleOccupation = contractUnionScheduleOccupationDao.saveOrUpdateContractUnionScheduleOccupation(contractUnionScheduleOccupation);
			}
			BeanUtils.copyProperties(contractUnionScheduleOccupation, contractUnionScheduleOccupationDto);
			return contractUnionScheduleOccupationDto;
		} catch (Exception e) {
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
			throw e;
		}
	}
	
	public void setContractUnionScheduleOccupationDao(ContractUnionScheduleOccupationDao contractUnionScheduleOccupationDao) {
		this.contractUnionScheduleOccupationDao = contractUnionScheduleOccupationDao;
	}

}
