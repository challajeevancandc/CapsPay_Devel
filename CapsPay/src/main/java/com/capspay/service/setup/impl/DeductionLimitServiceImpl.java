package com.capspay.service.setup.impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.setup.DeductionLimitDao;
import com.capspay.dto.setup.DeductionLimitDto;
import com.capspay.model.setup.DeductionLimit;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.DeductionLimitService;

@Service(value = "deductionLimitService")
@Transactional
public class DeductionLimitServiceImpl extends ConcurrencyControllServiceUtility implements DeductionLimitService {

	private static final Logger logger = LoggerFactory.getLogger(DeductionLimitServiceImpl.class);

	@Autowired
	DeductionLimitDao deductionLimitDao;

	@Override
	public List<DeductionLimitDto> getDeductionLimitList() throws Exception {
		logger.info("DeductionLimitServiceImpl -> getDeductionLimitList");
		try {
			return deductionLimitDao.getDeductionLimitList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public DeductionLimitDto saveOrUpateDeductionLimit(DeductionLimitDto deductionLimitDto) throws Exception {
		logger.info("DeductionLimitServiceImpl -> saveOrUpateDeductionLimit");
		try {
			DeductionLimit deductionLimit = new DeductionLimit();
			
			//Concurrency Control
			if (deductionLimitDto.getDeductionLimitId() != null && deductionLimitDto.getDeductionLimitId() > 0) {
				deductionLimit = getEntityById(DeductionLimit.class, deductionLimitDto.getDeductionLimitId());
				checkConcurrencyControl(deductionLimit.getUpdateCount(), deductionLimitDto.getUpdateCount());
			}
			BeanUtils.copyProperties(deductionLimitDto, deductionLimit);
			
			//Save/Update/Delete
			if (deductionLimit.getDeductionLimitId() == null || deductionLimit.getDeductionLimitId() <= 0) {
				deductionLimit.setDeductionLimitId(null);
				deductionLimit.setUpdateCount(0);
				deductionLimit.setCreateDatetime(new Date());
			} else {
				deductionLimit.setUpdateCount(deductionLimitDto.getUpdateCount() + 1);
			}
			deductionLimit.setUpdateDatetime(new Date());
			deductionLimit = this.deductionLimitDao.saveOrUpateDeductionLimit(deductionLimit);
			BeanUtils.copyProperties(deductionLimit, deductionLimitDto);
			return deductionLimitDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setDeductionLimitDao(DeductionLimitDao deductionLimitDao) {
		this.deductionLimitDao = deductionLimitDao;
	}

}
