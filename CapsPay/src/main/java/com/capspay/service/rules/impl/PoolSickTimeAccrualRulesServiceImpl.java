package com.capspay.service.rules.impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.rules.PoolSickTimeAccrualRulesDao;
import com.capspay.dto.rules.PoolSickTimeAccrualRulesDto;
import com.capspay.model.rules.PoolSickTimeAccrualRules;
import com.capspay.service.rules.PoolSickTimeAccrualRulesService;

/**
 * This service class performs CRUD operation for the
 * (PoolSickTimeAccrualRules) table
 * 
 * @author svangara
 * 
 */

@Service(value = "poolSickTimeAccrualRulesService")
@Transactional
public class PoolSickTimeAccrualRulesServiceImpl implements PoolSickTimeAccrualRulesService {
	
	private static final Logger logger = LoggerFactory.getLogger(PoolSickTimeAccrualRulesServiceImpl.class);

	@Autowired
	PoolSickTimeAccrualRulesDao poolSickTimeAccrualRulesDao;

	/**
	 * get all SickTimeAccrualRules values from database and assign it to list of
	 * SickTimeAccrualRules dtos.
	 */
	@Override
	public List<PoolSickTimeAccrualRulesDto> getPoolSickTimeAccrualRulesList(Integer eorId) throws Exception {
		logger.info("PoolSickTimeAccrualRulesServiceImpl -> getPoolSickTimeAccrualRulesList");
		try {
			List<PoolSickTimeAccrualRulesDto> PoolSickTimeAccrualRulesList = poolSickTimeAccrualRulesDao.getPoolSickTimeAccrualRulesList(eorId);
			return PoolSickTimeAccrualRulesList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	/**
	 * adding/updating setup SickTimeAccrualRules values to database.
	 */
	@Override
	public PoolSickTimeAccrualRulesDto saveOrUpdatePoolSickTimeAccrualRules(PoolSickTimeAccrualRulesDto poolSickTimeAccrualRulesDto) throws Exception {
		logger.info("PoolSickTimeAccrualRulesServiceImpl -> saveOrUpdatePoolSickTimeAccrualRules");
		try {
			PoolSickTimeAccrualRules poolSickTimeAccrualRules = new PoolSickTimeAccrualRules();
			BeanUtils.copyProperties(poolSickTimeAccrualRulesDto, poolSickTimeAccrualRules);
			if (poolSickTimeAccrualRules.getPoolSickTimeAccrualRuleId() == null || poolSickTimeAccrualRules.getPoolSickTimeAccrualRuleId() < 1) {
				poolSickTimeAccrualRules.setPoolSickTimeAccrualRuleId(null);
				poolSickTimeAccrualRules.setUpdateCount(0);
			} else {
				poolSickTimeAccrualRules.setUpdateCount(poolSickTimeAccrualRulesDto.getUpdateCount() + 1);
			}
			poolSickTimeAccrualRules.setUpdateDatetime(new Date());
			poolSickTimeAccrualRules = this.poolSickTimeAccrualRulesDao.saveOrUpdatePoolSickTimeAccrualRules(poolSickTimeAccrualRules);
			BeanUtils.copyProperties(poolSickTimeAccrualRules, poolSickTimeAccrualRulesDto);
			return poolSickTimeAccrualRulesDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	public void setPoolSickTimeAccrualRulesDao(PoolSickTimeAccrualRulesDao poolSickTimeAccrualRulesDao) {
		this.poolSickTimeAccrualRulesDao = poolSickTimeAccrualRulesDao;
	}	

}
