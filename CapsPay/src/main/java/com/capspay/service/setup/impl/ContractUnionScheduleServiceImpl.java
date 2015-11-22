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
	
	/**
	 * get all Contract Union Schedule list of Setup section(admin)
	 * 
	 * @return
	 */
	@Override
	public List<ContractUnionScheduleDto> getContractUnionScheduleList(final Long contractUnionId) throws Exception {
		logger.info("ContractUnionScheduleServiceImpl -> getContractUnionScheduleList");
		try {
			List<ContractUnionScheduleDto> contractUnionScheduleDtoList = this.contractUnionScheduleDao.getContractUnionScheduleList(contractUnionId);
			return contractUnionScheduleDtoList;
		} catch (Exception e) {
			e.printStackTrace();
		     throw e;
		}
	}

	/**
	 * For adding/Updating/Deleting Contract Union Schedule
	 * 
	 */
	@Override
	public ContractUnionScheduleDto saveOrUpdateContractUnionSchedule(ContractUnionScheduleDto contractUnionScheduleDto) throws Exception {
		logger.info("ContractUnionScheduleServiceImpl -> saveOrUpdateContractUnionSchedule");
		Long cnt = 0L;
		try {
			ContractUnionSchedule contractUnionSchedule = new ContractUnionSchedule();
			if (contractUnionScheduleDto.getDeleted() == 1 ) {
				 cnt = contractUnionScheduleDao.checkContractUnionScheduleIsInUseOrNot(contractUnionScheduleDto.getContractUnionScheduleId());
			} 
			if (cnt != null && cnt > 0) {
				contractUnionScheduleDto.setUpdateCount(-2);
				contractUnionScheduleDto.setDeleted(0);
				contractUnionScheduleDto.setMessage("Cannot remove schedule - it is in use in batch " + cnt);
			} else {
				if (contractUnionScheduleDto.getContractUnionScheduleId() != null && contractUnionScheduleDto.getContractUnionScheduleId() > 0) {
					contractUnionSchedule = getEntityById(ContractUnionSchedule.class, contractUnionScheduleDto.getContractUnionScheduleId());
					checkConcurrencyControl(contractUnionSchedule.getUpdateCount(), contractUnionScheduleDto.getUpdateCount());
				}
				BeanUtils.copyProperties(contractUnionScheduleDto, contractUnionSchedule);
				if (contractUnionSchedule.getContractUnionScheduleId() == null ||contractUnionSchedule.getContractUnionScheduleId() <= 0) {
					contractUnionSchedule.setContractUnionScheduleId(null);
					contractUnionSchedule.setUpdateCount(0);
				} else {
					contractUnionSchedule.setUpdateCount(contractUnionScheduleDto.getUpdateCount() + 1);
				}
				
				if (contractUnionSchedule.getGuaranteeHours() == null)
					contractUnionSchedule.setGuaranteeHours(new BigDecimal(0.00));
				if (contractUnionSchedule.getGuaranteeDays() == null)
					contractUnionSchedule.setGuaranteeDays(0);
				if (contractUnionSchedule.getDistantGuaranteeHours() == null)
					contractUnionSchedule.setDistantGuaranteeHours(new BigDecimal(0.00));
				if (contractUnionSchedule.getDistantGuaranteeDays() == null)
					contractUnionSchedule.setDistantGuaranteeDays(0);
				if (contractUnionSchedule.getIsOnCallPaySameAsNonExempt() == null)
					contractUnionSchedule.setIsOnCallPaySameAsNonExempt(0);
				if (contractUnionSchedule.getIsPayGoldOTOnly() == null)
					contractUnionSchedule.setIsPayGoldOTOnly(0);
				if (contractUnionSchedule.getIsOnCallPayMealPenalty() == null)
					contractUnionSchedule.setIsOnCallPayMealPenalty(0);
				if (contractUnionSchedule.getIsOnCallPayNP() == null)
					contractUnionSchedule.setIsOnCallPayNP(0);
				if (contractUnionSchedule.getIsOnCallPayRV() == null)
					contractUnionSchedule.setIsOnCallPayRV(0);
				if (contractUnionSchedule.getIsOnCallPayLD() == null)
					contractUnionSchedule.setIsOnCallPayLD(0);
				if (contractUnionSchedule.getMaximumMultiplierWhenOTCapReached() == null)
					contractUnionSchedule.setMaximumMultiplierWhenOTCapReached(new BigDecimal(0.00));
				
				contractUnionSchedule.setUpdateDateTime(new Date());
				contractUnionSchedule.setMinimumCallHours(new BigDecimal(0.00));
				
				contractUnionSchedule = this.contractUnionScheduleDao.saveOrUpdateContractUnionSchedule(contractUnionSchedule);
				BeanUtils.copyProperties(contractUnionSchedule, contractUnionScheduleDto);
			}
			return contractUnionScheduleDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	/**
	 * to get the all Contract Union Schedule combo list by contractUnionId
	 * 
	 * @author svangara
	 */

	@Override
	public List<ContractUnionScheduleComboDto> getContractUnionScheduleComboListByUnionId(Long contractUnionId) throws Exception {
		logger.info("ContractUnionScheduleServiceImpl -> getContractUnionScheduleComboListByUnionId");
		try {
			List<ContractUnionScheduleComboDto> contractUnionScheduleComboListByUnionId = contractUnionScheduleDao.getContractUnionScheduleComboListByUnionId(contractUnionId);
			return contractUnionScheduleComboListByUnionId;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	public void setContractUnionScheduleDao(ContractUnionScheduleDao contractUnionScheduleDao) {
		this.contractUnionScheduleDao = contractUnionScheduleDao;
	}

}
