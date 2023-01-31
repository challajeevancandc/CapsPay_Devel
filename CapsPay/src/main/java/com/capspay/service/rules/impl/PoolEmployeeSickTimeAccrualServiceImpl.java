package com.capspay.service.rules.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.rules.PoolEmployeeSickTimeAccrualDao;
import com.capspay.dto.rules.PoolEmployeeSickTimeAccrualDto;
import com.capspay.dto.rules.SickTimeAccrualRulesDto;
import com.capspay.model.rules.PoolEmployeeSickTimeAccrual;
import com.capspay.model.rules.PoolSickTimeAccrualRules;
import com.capspay.service.rules.PoolEmployeeSickTimeAccrualService;

/**
 * This service class performs CRUD operation for the
 * (PoolSickTimeAccrualRules) table
 * 
 * @author svangara
 * 
 */

@Service(value = "poolEmployeeSickTimeAccrualService")
@Transactional
public class PoolEmployeeSickTimeAccrualServiceImpl implements PoolEmployeeSickTimeAccrualService {
	
	private static final Logger logger = LoggerFactory.getLogger(PoolEmployeeSickTimeAccrualServiceImpl.class);

	@Autowired
	PoolEmployeeSickTimeAccrualDao poolEmployeeSickTimeAccrualDao;

	/**
	 * get all SickTimeAccrualRules values from database and assign it to list of
	 * SickTimeAccrualRules dtos.
	 */
	
	@Override
	public List<PoolEmployeeSickTimeAccrualDto> getPoolEmployeeSickTimeAccrualList(Integer sickTimeAccrualRuleId, Integer clientSickTimePoolId) throws Exception {
		logger.info("PoolEmployeeSickTimeAccrualServiceImpl -> getPoolEmployeeSickTimeAccrualList");
		List<PoolEmployeeSickTimeAccrualDto> PoolEmployeeSickTimeAccrualList = new ArrayList<PoolEmployeeSickTimeAccrualDto>();
		try {					
			PoolEmployeeSickTimeAccrualList = poolEmployeeSickTimeAccrualDao.getPoolEmployeeSickTimeAccrualList(sickTimeAccrualRuleId, clientSickTimePoolId);			
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return PoolEmployeeSickTimeAccrualList;
	}
	
	@Override
	public List<SickTimeAccrualRulesDto> getRuleNameByPoolId(Integer clientSickTimePoolId) throws Exception {
		logger.info("PoolEmployeeSickTimeAccrualServiceImpl -> getRuleNameByPoolId");
		List<SickTimeAccrualRulesDto> RuleNameByPoolIdList = new ArrayList<SickTimeAccrualRulesDto>();
		try {			
			RuleNameByPoolIdList = this.poolEmployeeSickTimeAccrualDao.getRuleNameByPoolId(clientSickTimePoolId);			
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return RuleNameByPoolIdList;		
	}

	@Override
	public PoolEmployeeSickTimeAccrualDto saveOrUpdatePoolEmployeeSickTimeAccrual(PoolEmployeeSickTimeAccrualDto poolEmployeeSickTimeAccrualDto) throws Exception {
		logger.info("PoolEmployeeSickTimeAccrualServiceImpl -> saveOrUpdatePoolEmployeeSickTimeAccrual");
		try {
			PoolEmployeeSickTimeAccrual poolEmployeeSickTimeAccrual = new PoolEmployeeSickTimeAccrual();
			BeanUtils.copyProperties(poolEmployeeSickTimeAccrualDto, poolEmployeeSickTimeAccrual);
			if (poolEmployeeSickTimeAccrual.getPoolEmployeeSickTimeAccrualId() == null || poolEmployeeSickTimeAccrual.getPoolEmployeeSickTimeAccrualId() < 1) {
				poolEmployeeSickTimeAccrual.setPoolEmployeeSickTimeAccrualId(null);
				poolEmployeeSickTimeAccrual.setUpdateCount(0);
			} else {
				poolEmployeeSickTimeAccrual.setUpdateCount(poolEmployeeSickTimeAccrualDto.getUpdateCount() + 1);
			}
			poolEmployeeSickTimeAccrual.setUpdateDatetime(new Date());
			poolEmployeeSickTimeAccrual = this.poolEmployeeSickTimeAccrualDao.saveOrUpdatePoolEmployeeSickTimeAccrual(poolEmployeeSickTimeAccrual);
			BeanUtils.copyProperties(poolEmployeeSickTimeAccrual, poolEmployeeSickTimeAccrualDto);
			return poolEmployeeSickTimeAccrualDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}	
	}
}
