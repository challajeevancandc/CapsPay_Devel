package com.capspay.service.system.impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.system.StateMinimumWageDao;
import com.capspay.dto.system.StateMinimumWageDto;
import com.capspay.model.system.StateMinimumWage;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.system.StateMinimumWageService;

/**
 * 
 * @author pdevi
 * 
 */
@Service(value = "StateMinimumWageService")
@Transactional
public class StateMinimumWageServiceImpl extends ConcurrencyControllServiceUtility implements StateMinimumWageService {
	
	private static final Logger logger = LoggerFactory.getLogger(StateMinimumWageServiceImpl.class);

	@Autowired
	StateMinimumWageDao stateMinimumWageDao;

	@Override
	@Transactional(readOnly = true)
	public List<StateMinimumWageDto> getStateMinimumWageList() throws Exception {
		logger.info("StateMinimumWageServiceImpl -> getStateMinimumWageList");
		try {
			return stateMinimumWageDao.getStateMinimumWageList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public StateMinimumWageDto saveOrUpdateStateMinimumWage(StateMinimumWageDto stateMinimumWageDto) throws Exception {
		logger.info("StateMinimumWageServiceImpl -> saveOrUpdateStateMinimumWage");
		try {
			StateMinimumWage stateMinimumWage = new StateMinimumWage();
			if (stateMinimumWageDto.getStateMinimumWageId() != null && stateMinimumWageDto.getStateMinimumWageId() > 0) {
				stateMinimumWage = getEntityById(StateMinimumWage.class, stateMinimumWageDto.getStateMinimumWageId());
				checkConcurrencyControl(stateMinimumWage.getUpdateCount(), stateMinimumWageDto.getUpdateCount());
			}
			BeanUtils.copyProperties(stateMinimumWageDto, stateMinimumWage);
			if (stateMinimumWage.getStateMinimumWageId() == null || stateMinimumWage.getStateMinimumWageId() < 1) {
				stateMinimumWage.setStateMinimumWageId(null);
				stateMinimumWage.setUpdateCount(0);
			} else {
				stateMinimumWage.setUpdateCount(stateMinimumWageDto.getUpdateCount() + 1);
			}
			stateMinimumWage.setUpdateDatetime(new Date());
			if (stateMinimumWage.getLocationId() == null || stateMinimumWage.getLocationId() == 0) {
				stateMinimumWage.setLocationId(null);
			}
			stateMinimumWage = this.stateMinimumWageDao.saveOrUpdateStateMinimumWage(stateMinimumWage);
			BeanUtils.copyProperties(stateMinimumWage, stateMinimumWageDto);
			return stateMinimumWageDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setStateMinimumWageDao(StateMinimumWageDao stateMinimumWageDao) {
		this.stateMinimumWageDao = stateMinimumWageDao;
	}

}
