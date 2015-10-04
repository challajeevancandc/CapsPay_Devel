package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.ContractUnionScheduleDao;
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
		List<ContractUnionSchedule> contractUnionScheduleList = contractUnionScheduleDao.getContractUnionScheduleList(contractUnionId);
		List<ContractUnionScheduleDto> contractUnionScheduleDtoList = new ArrayList<ContractUnionScheduleDto>();
		/*for(Object[] obj : resultList){
			ContractUnionScheduleDto contractUnionScheduleDtoObj = new ContractUnionScheduleDto();
			contractUnionScheduleDtoObj.setUnionScheduleId((BigInteger) obj[0]);
			contractUnionScheduleDtoObj.setUnionContractId((BigInteger) obj[1]);
			contractUnionScheduleDtoObj.setScheduleCode((String) obj[2]);
			contractUnionScheduleDtoObj.setScheduleName((String) obj[3]);
			contractUnionScheduleDtoObj.setDescription((String) obj[4]);
			contractUnionScheduleDtoObj.setIsExemptInd((Integer) obj[5]);
			contractUnionScheduleDtoObj.setIsOnCallInd((Integer) obj[6]);
			contractUnionScheduleDtoObj.setIsOnCallPaySameAsNonExempt((Integer) obj[7]);
			contractUnionScheduleDtoObj.setIsPayGoldOTOnly((Integer) obj[8]);
			contractUnionScheduleDtoObj.setIsOnCallPayMealPenalty((Integer) obj[9]);
			contractUnionScheduleDtoObj.setIsOnCallPayNP((Integer) obj[10]);
			contractUnionScheduleDtoObj.setIsOnCallPayRV((Integer) obj[11]);
			contractUnionScheduleDtoObj.setIsOnCallPayLD((Integer) obj[11]);
			contractUnionScheduleDtoObj.setScaleOtInd(scaleOtInd);
			contractUnionScheduleDtoObj.setMinimumCallHours(minimumCallHours);
			contractUnionScheduleDtoObj.setGuaranteeDays(guaranteeDays);
			contractUnionScheduleDtoObj.setGuaranteeHours(guaranteeHours);
			contractUnionScheduleDtoObj.setDistantGuaranteeHours(distantGuaranteeHours);
			contractUnionScheduleDtoObj.setGuaranteeDays(guaranteeDays);
			contractUnionScheduleDtoObj.setTimeCardType(timeCardType);
			contractUnionScheduleDtoObj.setIsWaive2Of150(isWaive2Of150);
			contractUnionScheduleDtoObj.setIsWeeklyOT(isWeeklyOT);
			contractUnionScheduleDtoObj.setHourlyOTRateCap(hourlyOTRateCap);
			contractUnionScheduleDtoObj.setMaximumMultiplierWhenOTCapReached(maximumMultiplierWhenOTCapReached);
			contractUnionScheduleDtoObj.setPremiumCapForDay6(premiumCapForDay6);
			contractUnionScheduleDtoObj.setPremiumCapForDay7(premiumCapForDay6);
			contractUnionScheduleDtoObj.setWeeklyCap(weeklyCap);
			contractUnionScheduleDtoObj.setMaximumBasicHourlyRate(maximumBasicHourlyRate);
			contractUnionScheduleDtoObj.setSumToTotal(sumToTotal);
			contractUnionScheduleDtoObj.setGoldTimePaidGap(goldTimePaidGap);
			contractUnionScheduleDtoObj.set*/
		for(ContractUnionSchedule contractUnionScheduleObj : contractUnionScheduleList){
			ContractUnionScheduleDto contractUnionScheduleDtoObj = new ContractUnionScheduleDto();
			BeanUtils.copyProperties(contractUnionScheduleObj, contractUnionScheduleDtoObj);
			contractUnionScheduleDtoList.add(contractUnionScheduleDtoObj);
		}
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
		if(contractUnionSchedule.getUnionScheduleId().equals("")||contractUnionSchedule.getUnionScheduleId()<=0) {
			contractUnionSchedule.setUnionScheduleId(null);
			contractUnionSchedule.setUpdateCount(0);
		}else{
			contractUnionSchedule.setUpdateCount(contractUnionScheduleDto.getUpdateCount());
		}
		contractUnionSchedule.setUpdateDateTime(new Date());
		
		contractUnionSchedule = this.contractUnionScheduleDao.saveOrUpdateContractUnionSchedule(contractUnionSchedule);
		BeanUtils.copyProperties(contractUnionSchedule, contractUnionScheduleDto);
		return contractUnionScheduleDto;
	}

}
