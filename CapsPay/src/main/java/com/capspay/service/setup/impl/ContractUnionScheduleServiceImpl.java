package com.capspay.service.setup.impl;

import java.math.BigDecimal;
import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.ContractUnionScheduleDao;
import com.capspay.dto.combo.ContractUnionScheduleComboDto;
import com.capspay.dto.setup.ContractUnionScheduleDto;
import com.capspay.model.setup.ContractUnionSchedule;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.ContractUnionScheduleService;
import com.capspay.utils.ApplicationConstants;

/**
 * @author apuppala
 * 
 */
@Service(value = "contractUnionScheduleService")
@Transactional
public class ContractUnionScheduleServiceImpl extends ConcurrencyControllServiceUtility implements ContractUnionScheduleService {

	private static final Logger logger = LoggerFactory.getLogger(ContractUnionScheduleServiceImpl.class);

	@Autowired
	ContractUnionScheduleDao contractUnionScheduleDao;

	@Override
	public List<ContractUnionScheduleDto> getContractUnionScheduleList(final Integer contractUnionId) throws Exception {
		logger.info("ContractUnionScheduleServiceImpl -> getContractUnionScheduleList");
		try {
			List<ContractUnionScheduleDto> contractUnionScheduleDtoList = this.contractUnionScheduleDao.getContractUnionScheduleList(contractUnionId);
			return contractUnionScheduleDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public ContractUnionScheduleDto saveOrUpdateContractUnionSchedule(ContractUnionScheduleDto contractUnionScheduleDto) throws Exception {
		logger.info("ContractUnionScheduleServiceImpl -> saveOrUpdateContractUnionSchedule");
		Integer cnt = 0;
		try {
			ContractUnionSchedule contractUnionSchedule = new ContractUnionSchedule();
			
			//Checking Whether Schedule is in use Or not
			if (contractUnionScheduleDto.getDeleted() == 1) {
				cnt = contractUnionScheduleDao.checkContractUnionScheduleIsInUseOrNot(contractUnionScheduleDto.getContractUnionScheduleId());
			}
			if (cnt != null && cnt > 0) {
				contractUnionScheduleDto.setUpdateCount(-2);
				contractUnionScheduleDto.setDeleted(0);
				contractUnionScheduleDto.setMessage(ApplicationConstants.CANNOT_DELETE_SCHEDULE_MSG + cnt);
			} else {
				//Concurrency Control
				if (contractUnionScheduleDto.getContractUnionScheduleId() != null && contractUnionScheduleDto.getContractUnionScheduleId() > 0) {
					contractUnionSchedule = getEntityById(ContractUnionSchedule.class, contractUnionScheduleDto.getContractUnionScheduleId());
					checkConcurrencyControl(contractUnionSchedule.getUpdateCount(), contractUnionScheduleDto.getUpdateCount());
				}
				
				//Save/Update/Delete Schedule
				BeanUtils.copyProperties(contractUnionScheduleDto, contractUnionSchedule);
				if (contractUnionSchedule.getContractUnionScheduleId() == null || contractUnionSchedule.getContractUnionScheduleId() <= 0) {
					contractUnionSchedule.setContractUnionScheduleId(null);
					contractUnionSchedule.setUpdateCount(0);
				} else {
					contractUnionSchedule.setUpdateCount(contractUnionScheduleDto.getUpdateCount() + 1);
				}
				if (contractUnionSchedule.getTimeCardTypeId() == null || contractUnionSchedule.getTimeCardTypeId() == 0) {
					contractUnionSchedule.setTimeCardTypeId(null);
				}

				if (contractUnionSchedule.getGuaranteeHours() == null) {
					contractUnionSchedule.setGuaranteeHours(new BigDecimal(0.00));
				}
				if (contractUnionSchedule.getGuaranteeDays() == null) {
					contractUnionSchedule.setGuaranteeDays(0);
				}
				if (contractUnionSchedule.getDistantGuaranteeHours() == null) {
					contractUnionSchedule.setDistantGuaranteeHours(new BigDecimal(0.00));
				}
				if (contractUnionSchedule.getDistantGuaranteeDays() == null) {
					contractUnionSchedule.setDistantGuaranteeDays(0);
				}
				if (contractUnionSchedule.getIsOnCallPaySameAsNonExempt() == null) {
					contractUnionSchedule.setIsOnCallPaySameAsNonExempt(0);
				}
				if (contractUnionSchedule.getIsPayGoldOTOnly() == null) {
					contractUnionSchedule.setIsPayGoldOTOnly(0);
				}
				if (contractUnionSchedule.getIsOnCallPayMealPenalty() == null) {
					contractUnionSchedule.setIsOnCallPayMealPenalty(0);
				}
				if (contractUnionSchedule.getIsOnCallPayNP() == null) {
					contractUnionSchedule.setIsOnCallPayNP(0);
				}
				if (contractUnionSchedule.getIsOnCallPayRV() == null) {
					contractUnionSchedule.setIsOnCallPayRV(0);
				}
				if (contractUnionSchedule.getIsOnCallPayLD() == null) {
					contractUnionSchedule.setIsOnCallPayLD(0);
				}
				if (contractUnionSchedule.getMaximumMultiplierWhenOTCapReached() == null) {
					contractUnionSchedule.setMaximumMultiplierWhenOTCapReached(new BigDecimal(0.00));
				}
				contractUnionSchedule.setUpdateDateTime(new Date());
				contractUnionSchedule.setMinimumCallHours(new BigDecimal(0.00));
				contractUnionSchedule = this.contractUnionScheduleDao.saveOrUpdateContractUnionSchedule(contractUnionSchedule);
				BeanUtils.copyProperties(contractUnionSchedule, contractUnionScheduleDto);
			}
			return contractUnionScheduleDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<ContractUnionScheduleComboDto> getContractUnionScheduleComboListByUnionId(Integer contractUnionId) throws Exception {
		logger.info("ContractUnionScheduleServiceImpl -> getContractUnionScheduleComboListByUnionId");
		try {
			List<ContractUnionScheduleComboDto> contractUnionScheduleComboListByUnionId = contractUnionScheduleDao.getContractUnionScheduleComboListByUnionId(contractUnionId);
			return contractUnionScheduleComboListByUnionId;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setContractUnionScheduleDao(ContractUnionScheduleDao contractUnionScheduleDao) {
		this.contractUnionScheduleDao = contractUnionScheduleDao;
	}

}
