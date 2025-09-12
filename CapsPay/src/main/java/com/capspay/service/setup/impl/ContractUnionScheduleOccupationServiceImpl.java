package com.capspay.service.setup.impl;

import java.util.Date;
import java.util.List;
import java.util.Map;

import org.springframework.transaction.annotation.Transactional;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.ContractUnionScheduleOccupationDao;
import com.capspay.dto.combo.ContractUnionScheduleOccupationComboDto;
import com.capspay.dto.setup.ContractUnionScheduleOccupationDto;
import com.capspay.dto.timecard.TimecardOccupationComboDto;
import com.capspay.model.setup.ContractUnionScheduleOccupation;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.ContractUnionScheduleOccupationService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;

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

	@Override
	public List<ContractUnionScheduleOccupationComboDto> getContractUnionScheduleOccupationComboListByScheduleId(final Integer contractUnionScheduleId) throws Exception {
		logger.info("ContractUnionScheduleOccupationServiceImpl -> getContractUnionScheduleOccupationComboListByScheduleId");
		try {
			List<ContractUnionScheduleOccupationComboDto> contractUnionScheduleOccupationComboList = contractUnionScheduleOccupationDao.getContractUnionScheduleOccupationComboListByScheduleId(contractUnionScheduleId);
			return contractUnionScheduleOccupationComboList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<TimecardOccupationComboDto> getOccupationComboListForTimecard(Integer clientId, Integer projectId, String unionId, Integer locationId, String contractType, Integer isHRCSchedules) throws Exception {
		logger.info("ContractUnionScheduleOccupationServiceImpl -> getOccupationComboListForTimecard");
		try {
			List<TimecardOccupationComboDto> occupationComboList = contractUnionScheduleOccupationDao.getOccupationComboListForTimecard(clientId,  projectId,  unionId,  locationId,  contractType,  isHRCSchedules);
			return occupationComboList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<ContractUnionScheduleOccupationDto> getContractUnionScheduleOccupationList(final Integer contractUnionScheduleId, final int isActive) throws Exception {
		logger.info("ContractUnionScheduleOccupationServiceImpl -> getContractUnionScheduleOccupationList");
		try {
			List<ContractUnionScheduleOccupationDto> contractUnionScheduleOccupationList = contractUnionScheduleOccupationDao.getContractUnionScheduleOccupationList(contractUnionScheduleId, isActive);
			return contractUnionScheduleOccupationList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public ContractUnionScheduleOccupationDto saveOrUpdateContractUnionScheduleOccupation(ContractUnionScheduleOccupationDto contractUnionScheduleOccupationDto) throws Exception {
		logger.info("ContractUnionScheduleOccupationServiceImpl -> saveOrUpdateContractUnionScheduleOccupation");
		Long batchIdInPayCard = 0L;
		Long batchIdInDay = 0L;
		try {
			ContractUnionScheduleOccupation contractUnionScheduleOccupation = new ContractUnionScheduleOccupation();
			
			//Checking whether an Occupation is in Use Or Not
			if (contractUnionScheduleOccupationDto.getDeleted() == 1) {
				batchIdInPayCard = contractUnionScheduleOccupationDao.checkScheduleOccupationInUseInPayCard(contractUnionScheduleOccupationDto.getContractUnionScheduleOccupationId());
				batchIdInDay = contractUnionScheduleOccupationDao.checkScheduleOccupationInUseOnDay(contractUnionScheduleOccupationDto.getContractUnionScheduleOccupationId());
			}

			if ((batchIdInPayCard != null && batchIdInPayCard > 0) || (batchIdInDay != null && batchIdInDay > 0)) {
				contractUnionScheduleOccupationDto.setUpdateCount(-2);
				contractUnionScheduleOccupationDto.setMessage(ApplicationConstants.CANNOT_DELETE_OCCUPATION_MSG);
			} else {
				//Concurrency Control
				if (contractUnionScheduleOccupationDto.getContractUnionScheduleOccupationId() != null && contractUnionScheduleOccupationDto.getContractUnionScheduleOccupationId() > 0) {
					contractUnionScheduleOccupation = getEntityById(ContractUnionScheduleOccupation.class, contractUnionScheduleOccupationDto.getContractUnionScheduleOccupationId());
					checkConcurrencyControl(contractUnionScheduleOccupation.getUpdateCount(), contractUnionScheduleOccupationDto.getUpdateCount());
				}
				BeanUtils.copyProperties(contractUnionScheduleOccupationDto, contractUnionScheduleOccupation);
				
				//save/Update/Delete Occupation
				if (contractUnionScheduleOccupation.getContractUnionScheduleOccupationId() == null || contractUnionScheduleOccupation.getContractUnionScheduleOccupationId() < 1) {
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
				if(CommonUtil.nullCheck(contractUnionScheduleOccupation.getExpiryDate()).isEmpty()) {
					contractUnionScheduleOccupation.setExpiryDate(null);
				}
				contractUnionScheduleOccupation = contractUnionScheduleOccupationDao.saveOrUpdateContractUnionScheduleOccupation(contractUnionScheduleOccupation);
				BeanUtils.copyProperties(contractUnionScheduleOccupation, contractUnionScheduleOccupationDto);
			}
			return contractUnionScheduleOccupationDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<ContractUnionScheduleOccupationDto> getContractUnionScheduleOccupationListByColumns(String occupationCode, String occupationType) throws Exception {
		logger.info("ContractUnionScheduleOccupationServiceImpl -> getContractUnionScheduleOccupationListByColumns");
		List<ContractUnionScheduleOccupationDto> contractUnionScheduleOccupationListByColumns = null;
		try {
			contractUnionScheduleOccupationListByColumns = contractUnionScheduleOccupationDao.getContractUnionScheduleOccupationListByColumns(occupationCode, occupationType);
			return contractUnionScheduleOccupationListByColumns;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	public String deleteContractUnionScheduleOccupation(List<ContractUnionScheduleOccupationDto> contractUnionScheduleOccupationDto) throws Exception{
		logger.info("ContractUnionScheduleOccupationServiceImpl -> deleteContractUnionScheduleOccupation");
		try {
		this.contractUnionScheduleOccupationDao.deleteContractUnionScheduleOccupation(contractUnionScheduleOccupationDto);
		return ApplicationConstants.RECORDS_DELETED;
		}
		catch(Exception e) {
			throw e;
		}
	}

	@Override
	public List<ContractUnionScheduleOccupationComboDto> getContractUnionScheduleOccupationListByScheduleId(Integer contractUnionScheduleId, String occupationCode) throws Exception{
		try {
			List<ContractUnionScheduleOccupationComboDto> contractUnionScheduleOccupationComboList = contractUnionScheduleOccupationDao.getContractUnionScheduleOccupationListByScheduleId(contractUnionScheduleId, occupationCode);
			return contractUnionScheduleOccupationComboList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<Map<String,Object>> getOccupationListByParams(Integer eorId, Integer projectId, String searchString) throws Exception {

		List<Map<String, Object>> occupationList = contractUnionScheduleOccupationDao.getOccupationListByParams(eorId, projectId, searchString);
		return occupationList;
	}

	@Override
	public List<Map<String,Object>> getOccupationListByClientParentId(Integer eorId, Integer clientParentId, Integer clientId, Integer projectId, String searchString) throws Exception {
		List<Map<String, Object>> occupationList = contractUnionScheduleOccupationDao.getOccupationListByClientParentId(eorId, clientParentId, clientId, projectId, searchString);
		return occupationList;
	}


	@Override
	public List<Map<String,Object>> getContractUnionScheduleOccupationListByPrams(String occCode, String occDesc, Integer projectId,String locationCode,String zipCode,Integer eorEmployeeId) throws Exception {
		List<Map<String, Object>> occupationList = contractUnionScheduleOccupationDao.getContractUnionScheduleOccupationListByPrams(occCode, occDesc, projectId, locationCode, zipCode, eorEmployeeId);
		return occupationList;
	}
	@Override
	public List<Map<String,Object>> getContractUnionScheduleByScheduleOccupationId(Integer scheduleOccupationId) throws Exception{
		List<Map<String, Object>> contractUnionScheduleOccupationList = contractUnionScheduleOccupationDao.getContractUnionScheduleByScheduleOccupationId(scheduleOccupationId);
		return contractUnionScheduleOccupationList;
	}
	@Override
	public List<Map<String,Object>> getContractUnionScheduleByScheduleOccupationDescription(Integer scheduleId, String occDesc) throws Exception{
		List<Map<String, Object>> contractUnionScheduleOccupationList = contractUnionScheduleOccupationDao.getContractUnionScheduleByScheduleOccupationDescription(scheduleId, occDesc);
		return contractUnionScheduleOccupationList;
	}

	public void setContractUnionScheduleOccupationDao(ContractUnionScheduleOccupationDao contractUnionScheduleOccupationDao) {
		this.contractUnionScheduleOccupationDao = contractUnionScheduleOccupationDao;
	}

}
