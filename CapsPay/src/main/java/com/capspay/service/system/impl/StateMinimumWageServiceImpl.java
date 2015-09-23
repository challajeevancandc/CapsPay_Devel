package com.capspay.service.system.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.capspay.dao.system.StateMinimumWageDao;
import com.capspay.dto.system.StateMinimumWageDto;
import com.capspay.model.system.Location;
import com.capspay.model.system.StateMinimumWage;
import com.capspay.service.system.StateMinimumWageService;

/**
 * This service class performs CRUD operation for the State Minimum Wages table
 * 
 * @author pdevi
 * 
 */
@Service(value = "StateMinimumWageService")
@Transactional
public class StateMinimumWageServiceImpl implements StateMinimumWageService {
	private static final Logger logger = LoggerFactory.getLogger(StateMinimumWageServiceImpl.class);

	@Autowired
	StateMinimumWageDao stateMinimumWageDao;

	/**
	 * get all State Minimum Wage values from database and assign it to list of
	 * StateMinimumWage dtos.
	 */
	
	@Override
	public List<StateMinimumWageDto> getStateMinimumWageList() {
		List<StateMinimumWage> stateMinimumWageList = stateMinimumWageDao.getStateMinimumWageList();
		logger.info("StateMinimumWageServiceImpl -> getStateMinimumWageList");
		List<StateMinimumWageDto> result = new ArrayList<StateMinimumWageDto>();
		for (StateMinimumWage stateMinimumWage : stateMinimumWageList) {
			StateMinimumWageDto stateMinimumWageDto = new StateMinimumWageDto();
			BeanUtils.copyProperties(stateMinimumWage, stateMinimumWageDto);
			Location location = stateMinimumWage.getLocationObj();
			stateMinimumWageDto.setLocationCode(location.getLocationCode());

			result.add(stateMinimumWageDto);
		}
		return result;

	}

	/**
	 * adding State Minimum Wage values to database.
	 */
	@Override
	public StateMinimumWageDto saveOrUpdateStateMinimumWage(StateMinimumWageDto stateMinimumWageDto) {
		
		StateMinimumWage stateMinimumWage = new StateMinimumWage();
		BeanUtils.copyProperties(stateMinimumWageDto, stateMinimumWage);
		if (stateMinimumWage.getStateMinimumWageId() == null || stateMinimumWage.getStateMinimumWageId() < 1) {
			stateMinimumWage.setStateMinimumWageId(null);
			stateMinimumWage.setUpdateCount(0);
		}
		else{
			stateMinimumWage.setUpdateCount(stateMinimumWageDto.getUpdateCount()+1);
		}
		stateMinimumWage.setUpdateDatetime(new Date());
		stateMinimumWage = this.stateMinimumWageDao.saveOrUpdateStateMinimumWage(stateMinimumWage);
		logger.info("StateMinimumWageServiceImpl -> saveOrUpdateStateMinimumWage");
		BeanUtils.copyProperties(stateMinimumWage, stateMinimumWageDto);
		return stateMinimumWageDto;
		
	}

	public void setStateMinimumWageDao(StateMinimumWageDao stateMinimumWageDao) {
		this.stateMinimumWageDao = stateMinimumWageDao;
	}

	}
