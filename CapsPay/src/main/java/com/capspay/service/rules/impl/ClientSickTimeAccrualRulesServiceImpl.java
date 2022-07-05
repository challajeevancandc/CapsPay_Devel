package com.capspay.service.rules.impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.rules.ClientSickTimeAccrualRulesDao;
import com.capspay.dto.rules.ClientSickTimeAccrualRulesDto;
import com.capspay.model.rules.ClientSickTimeAccrualRules;
import com.capspay.service.rules.ClientSickTimeAccrualRulesService;

/**
 * This service class performs CRUD operation for the
 * (ClientSickTimeAccrualRules) table
 * 
 * @author svangara
 * 
 */

@Service(value = "clientSickTimeAccrualRulesService")
@Transactional
public class ClientSickTimeAccrualRulesServiceImpl implements ClientSickTimeAccrualRulesService {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientSickTimeAccrualRulesServiceImpl.class);

	@Autowired
	ClientSickTimeAccrualRulesDao clientSickTimeAccrualRulesDao;

	/**
	 * get all SickTimeAccrualRules values from database and assign it to list of
	 * SickTimeAccrualRules dtos.
	 */
	@Override
	public List<ClientSickTimeAccrualRulesDto> getClientSickTimeAccrualRulesList(Integer clientId) throws Exception {
		logger.info("ClientSickTimeAccrualRulesServiceImpl -> getClientSickTimeAccrualRulesList");
		try {
			List<ClientSickTimeAccrualRulesDto> clientSickTimeAccrualRulesList = clientSickTimeAccrualRulesDao.getClientSickTimeAccrualRulesList(clientId);
			return clientSickTimeAccrualRulesList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	/**
	 * adding/updating setup SickTimeAccrualRules values to database.
	 */
	@Override
	public ClientSickTimeAccrualRulesDto saveOrUpdateClientSickTimeAccrualRules(ClientSickTimeAccrualRulesDto clientSickTimeAccrualRulesDto) throws Exception {
		logger.info("ClientSickTimeAccrualRulesServiceImpl -> saveOrUpdateClientSickTimeAccrualRules");
		try {
			ClientSickTimeAccrualRules clientSickTimeAccrualRules = new ClientSickTimeAccrualRules();
			BeanUtils.copyProperties(clientSickTimeAccrualRulesDto, clientSickTimeAccrualRules);
			if (clientSickTimeAccrualRules.getClientSickTimeAccrualRuleId() == null || clientSickTimeAccrualRules.getClientSickTimeAccrualRuleId() < 1) {
				clientSickTimeAccrualRules.setClientSickTimeAccrualRuleId(null);
				clientSickTimeAccrualRules.setUpdateCount(0);
			} else {
				clientSickTimeAccrualRules.setUpdateCount(clientSickTimeAccrualRulesDto.getUpdateCount() + 1);
			}
			clientSickTimeAccrualRules.setUpdateDatetime(new Date());
			clientSickTimeAccrualRules = this.clientSickTimeAccrualRulesDao.saveOrUpdateClientSickTimeAccrualRules(clientSickTimeAccrualRules);
			BeanUtils.copyProperties(clientSickTimeAccrualRules, clientSickTimeAccrualRulesDto);
			return clientSickTimeAccrualRulesDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	public void setClientSickTimeAccrualRulesDao(ClientSickTimeAccrualRulesDao clientSickTimeAccrualRulesDao) {
		this.clientSickTimeAccrualRulesDao = clientSickTimeAccrualRulesDao;
	}	

}
