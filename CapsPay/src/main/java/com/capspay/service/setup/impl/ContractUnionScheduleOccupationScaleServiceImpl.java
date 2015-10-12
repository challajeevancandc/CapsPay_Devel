package com.capspay.service.setup.impl;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.setup.ContractUnionScheduleOccupationScaleDao;
import com.capspay.dto.setup.ContractUnionScheduleOccupationScaleDto;
import com.capspay.model.setup.ContractUnionScheduleOccupationScale;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.ContractUnionScheduleOccupationScaleService;

/**
 * This service class performs CRUD operation for the hg_scale_rate(setup ContractUnionScheduleOccupationScale)
 * table
 * 
 * @author svangara
 * 
 */
@Service(value = "contractUnionScheduleOccupationScaleService")
@Transactional
public class ContractUnionScheduleOccupationScaleServiceImpl extends ConcurrencyControllServiceUtility implements ContractUnionScheduleOccupationScaleService {

	private static final Logger logger = LoggerFactory.getLogger(ContractUnionScheduleOccupationScaleServiceImpl.class);

	@Autowired
	ContractUnionScheduleOccupationScaleDao occupationScaleDao;

	/**
	 * get all ContractUnionScheduleOccupationScale values from database and assign it to list of 
	 * ContractUnionScheduleOccupationScale dtos.
	 */
	@Override
	public List<ContractUnionScheduleOccupationScaleDto> getContractUnionScheduleOccupationScaleList(Long contractUnionScheduleOccupationId) throws Exception {
		logger.info("ContractUnionScheduleOccupationScaleServiceImpl -> getContractUnionScheduleOccupationScaleList");
		try {
			List<ContractUnionScheduleOccupationScale> occupationScaleList = occupationScaleDao.getContractUnionScheduleOccupationScaleList(contractUnionScheduleOccupationId);
			List<ContractUnionScheduleOccupationScaleDto> result = new ArrayList<ContractUnionScheduleOccupationScaleDto>();
			for (ContractUnionScheduleOccupationScale occupationScale : occupationScaleList) {
				ContractUnionScheduleOccupationScaleDto occupationScaleDto = new ContractUnionScheduleOccupationScaleDto();
				BeanUtils.copyProperties(occupationScale, occupationScaleDto);
				result.add(occupationScaleDto);
			}
			return result;
		} catch (Exception e) {
			throw e;
		}
	}


	/**
	 * adding/updating setup ContractUnionScheduleOccupationScale values to database.
	 */

	@Override
	public ContractUnionScheduleOccupationScaleDto saveOrUpdateContractUnionScheduleOccupationScale(ContractUnionScheduleOccupationScaleDto occupationScaleDto) throws Exception {
		logger.info("ContractUnionScheduleOccupationScaleServiceImpl -> saveOrUpdateContractUnionScheduleOccupationScale");
		try {
			ContractUnionScheduleOccupationScale occupationScale = new ContractUnionScheduleOccupationScale();
			if (occupationScaleDto.getContractUnionScheduleOccupationScaleId() != null && occupationScaleDto.getContractUnionScheduleOccupationScaleId() > 0) {
				occupationScale = getEntityById(ContractUnionScheduleOccupationScale.class,occupationScaleDto.getContractUnionScheduleOccupationScaleId());
				checkConcurrencyControl(occupationScale.getUpdateCount(),occupationScaleDto.getUpdateCount());
			}
			BeanUtils.copyProperties(occupationScaleDto, occupationScale);
			if (occupationScale.getContractUnionScheduleOccupationScaleId() == null || occupationScale.getContractUnionScheduleOccupationScaleId() < 1) {
				occupationScale.setContractUnionScheduleOccupationScaleId(null);
				occupationScale.setUpdateCount(0);
			}
			else{
				occupationScale.setUpdateCount(occupationScaleDto.getUpdateCount()+1);
			}
			occupationScale.setUpdateDatetime(new Date());
			if (occupationScale.getContractType() == null) {
				occupationScale.setContractType("");
			}
			if (occupationScale.getHourlyScaleOtRate() == null) {
				occupationScale.setHourlyScaleOtRate(new BigDecimal(0.00));
			}
			if (occupationScale.getScaleProdFee() == null) {
				occupationScale.setScaleProdFee(new BigDecimal(0.00));
			}
			if (occupationScale.getScaleProdFeeUnits() == null) {
				occupationScale.setScaleProdFeeUnits("");
			}
			occupationScale = this.occupationScaleDao.saveOrUpdateContractUnionScheduleOccupationScale(occupationScale);
			BeanUtils.copyProperties(occupationScale, occupationScaleDto);
			return occupationScaleDto;
		} catch (Exception e) {
			throw e;
		}
		
	}

	public void setOccupationScaleDao(ContractUnionScheduleOccupationScaleDao occupationScaleDao) {
		this.occupationScaleDao = occupationScaleDao;
	}
	
}
