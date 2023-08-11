package com.capspay.service.setup.impl;

import java.math.BigDecimal;
import java.text.DateFormat;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.setup.ContractUnionScheduleOccupationScaleDao;
import com.capspay.dto.setup.ContractUnionScheduleOccupationScaleDto;
import com.capspay.dto.setup.UnionOccupationDetailsComboDto;
import com.capspay.model.setup.ContractUnionScheduleOccupationScale;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.ContractUnionScheduleOccupationScaleService;
import com.capspay.utils.ApplicationConstants;

/**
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
	
	@Autowired
	CommonDao commonDao;

	@Override
	public List<ContractUnionScheduleOccupationScaleDto> getContractUnionScheduleOccupationScaleList(Integer contractUnionScheduleOccupationId) throws Exception {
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
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public ContractUnionScheduleOccupationScaleDto saveOrUpdateContractUnionScheduleOccupationScale(ContractUnionScheduleOccupationScaleDto occupationScaleDto) throws Exception {
		logger.info("ContractUnionScheduleOccupationScaleServiceImpl -> saveOrUpdateContractUnionScheduleOccupationScale");
		try {
			ContractUnionScheduleOccupationScale occupationScale = new ContractUnionScheduleOccupationScale();
			
			//Concurrency Control
			if (occupationScaleDto.getContractUnionScheduleOccupationScaleId() != null && occupationScaleDto.getContractUnionScheduleOccupationScaleId() > 0) {
				occupationScale = getEntityById(ContractUnionScheduleOccupationScale.class, occupationScaleDto.getContractUnionScheduleOccupationScaleId());
				checkConcurrencyControl(occupationScale.getUpdateCount(), occupationScaleDto.getUpdateCount());
			}
			BeanUtils.copyProperties(occupationScaleDto, occupationScale);
			
			//Save/Update/Delete occupation Scale
			if (occupationScale.getContractUnionScheduleOccupationScaleId() == null || occupationScale.getContractUnionScheduleOccupationScaleId() < 1) {
				occupationScale.setContractUnionScheduleOccupationScaleId(null);
				occupationScale.setUpdateCount(0);
			} else {
				occupationScale.setUpdateCount(occupationScaleDto.getUpdateCount() + 1);
			}
			occupationScale.setUpdateDatetime(new Date());
			/*if (occupationScale.getContractType() == null) {
				occupationScale.setContractType(ApplicationConstants.EMPTY_STRING);
			}*/
			if (occupationScale.getHourlyScaleOtRate() == null) {
				occupationScale.setHourlyScaleOtRate(new BigDecimal(0.00));
			}
			if (occupationScale.getScaleProdFee() == null) {
				occupationScale.setScaleProdFee(new BigDecimal(0.00));
			}
			if (occupationScale.getScaleProdFeeUnits() == null) {
				occupationScale.setScaleProdFeeUnits(ApplicationConstants.EMPTY_STRING);
			}
			if (occupationScale.getContractTypeId() == null || occupationScale.getContractTypeId() == 0) {
				occupationScale.setContractTypeId(null);
			}
			
			occupationScale = this.occupationScaleDao.saveOrUpdateContractUnionScheduleOccupationScale(occupationScale);
			BeanUtils.copyProperties(occupationScale, occupationScaleDto);
			return occupationScaleDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public void saveImportedScaleRates(List<ContractUnionScheduleOccupationScaleDto> occupationScaleDtoList) throws Exception {
		logger.info("ContractUnionScheduleOccupationScaleServiceImpl -> saveImportedScaleRates");
		try {
			
			for (ContractUnionScheduleOccupationScaleDto occupationScaleDto : occupationScaleDtoList) {
				ContractUnionScheduleOccupationScale occupationScale = new ContractUnionScheduleOccupationScale();
				occupationScaleDto.setDeleted(0);
				//Concurrency Control
				if (occupationScaleDto.getContractUnionScheduleOccupationScaleId() != null && occupationScaleDto.getContractUnionScheduleOccupationScaleId() > 0) {
					occupationScale = getEntityById(ContractUnionScheduleOccupationScale.class, occupationScaleDto.getContractUnionScheduleOccupationScaleId());
					
					if (!occupationScale.getEffectiveDate().equals(occupationScaleDto.getEffectiveDate())) {
						occupationScaleDto.setContractUnionScheduleOccupationScaleId(null);
						occupationScale = new ContractUnionScheduleOccupationScale(); 
					}
				}
				BeanUtils.copyProperties(occupationScaleDto, occupationScale);
				
				//Save/Update/Delete occupation Scale
				if (occupationScale.getContractUnionScheduleOccupationScaleId() == null || occupationScale.getContractUnionScheduleOccupationScaleId() < 1) {
					occupationScale.setContractUnionScheduleOccupationScaleId(null);
					occupationScale.setUpdateCount(0);
				} else {
					occupationScale.setUpdateCount(occupationScaleDto.getUpdateCount() + 1);
				}
				occupationScale.setUpdateDatetime(new Date());
				if (occupationScale.getHourlyScaleOtRate() == null) {
					occupationScale.setHourlyScaleOtRate(new BigDecimal(0.00));
				}
				if (occupationScale.getScaleProdFee() == null) {
					occupationScale.setScaleProdFee(new BigDecimal(0.00));
				}
				if (occupationScale.getScaleProdFeeUnits() == null) {
					occupationScale.setScaleProdFeeUnits(ApplicationConstants.EMPTY_STRING);
				}
				if (occupationScale.getContractTypeId() == null || occupationScale.getContractTypeId() == 0) {
					occupationScale.setContractTypeId(null);
				}
				this.occupationScaleDao.saveOrUpdateContractUnionScheduleOccupationScale(occupationScale);
			}
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	
	@Override
	public List<ContractUnionScheduleOccupationScaleDto> getContractScheduleRateByContractId(Integer contractId) {
		logger.info("ContractUnionScheduleOccupationScaleServiceImpl -> getContractScheduleRateByContractId");
		return occupationScaleDao.getContractScheduleRateByContractId(contractId);
	}
	
	@Override
	public List<UnionOccupationDetailsComboDto> getUnionOccupationDetails(UnionOccupationDetailsComboDto unionOccupationDetailsComboDto) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			for (Map<String, Object> map : unionOccupationDetailsComboDto.getWorkDates()) {
				DateFormat format = new SimpleDateFormat("yyyy-MM-dd");
				format.setLenient(false);
				String date = map.get("workDate").toString();
				map.replace("workDate", format.parse(date));
			}
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "parseDate", "Exception - " + e.getMessage(), null);
			throw new Exception("workDate should be in 'yyyy-MM-dd' format");
		}
		return occupationScaleDao.getUnionOccupationDetails(unionOccupationDetailsComboDto);
	}
	

	public void setOccupationScaleDao(ContractUnionScheduleOccupationScaleDao occupationScaleDao) {
		this.occupationScaleDao = occupationScaleDao;
	}

}
