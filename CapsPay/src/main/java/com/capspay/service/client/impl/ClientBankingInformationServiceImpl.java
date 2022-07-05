package com.capspay.service.client.impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.client.ClientBankingInformationDao;
import com.capspay.dto.client.ClientBankingInformationDto;
import com.capspay.model.client.ClientBankingInformation;
import com.capspay.service.client.ClientBankingInformationService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.utils.CommonUtil;

/**
 * This service class performs CRUD operation for the
 * cl_client_bank(ClientBankingInformation) table
 * 
 * @author svangara
 * 
 */

@Service(value = "clientBankingInformationService")
@Transactional
public class ClientBankingInformationServiceImpl extends ConcurrencyControllServiceUtility implements ClientBankingInformationService {

	private static final Logger logger = LoggerFactory.getLogger(ClientBankingInformationServiceImpl.class);

	@Autowired
	ClientBankingInformationDao clientBankingInformationDao;

	@Override
	public List<ClientBankingInformationDto> getClientBankingInformationList(Integer clientId) throws Exception {
		logger.info("ClientBankingInformationServiceImpl -> getClientBankingInformationList");
		try {
			List<ClientBankingInformationDto> clientBankingInformationList = clientBankingInformationDao.getClientBankingInformationList(clientId);
			return clientBankingInformationList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public ClientBankingInformationDto saveOrUpdateClientBankingInformation(ClientBankingInformationDto clientBankingInformationDto) throws Exception {
		logger.info("ClientBankingInformationServiceImpl -> saveOrUpdateClientBankingInformation");
		try {
			ClientBankingInformation clientBankingInformation = new ClientBankingInformation();
			clientBankingInformationDto.setBankAccount(clientBankingInformationDto.getBankAccount().trim());
			if(clientBankingInformationDto.getBankRoute() != null) {
				boolean validation = CommonUtil.validateBankRoutingNumber(clientBankingInformationDto.getBankRoute().trim());
				if(!validation) {
					throw new Exception("Invalid bank routing number. Please verify.");
				}
			}
			
			//Concurrency Control
			if (clientBankingInformationDto.getClientBankingInformationId() != null && clientBankingInformationDto.getClientBankingInformationId() > 0) {
				clientBankingInformation = getEntityById(ClientBankingInformation.class, clientBankingInformationDto.getClientBankingInformationId());
				checkConcurrencyControl(clientBankingInformation.getUpdateCount(), clientBankingInformationDto.getUpdateCount());
			}
			BeanUtils.copyProperties(clientBankingInformationDto, clientBankingInformation);
			//Save/Update
			if (clientBankingInformation.getClientBankingInformationId() == null || clientBankingInformation.getClientBankingInformationId() <= 0) {
				clientBankingInformation.setClientBankingInformationId(null);
				clientBankingInformation.setUpdateCount(0);
				clientBankingInformation.setCreateDatetime(new Date());
			} else {
				clientBankingInformation.setUpdateCount(clientBankingInformationDto.getUpdateCount() + 1);
			}
			clientBankingInformation.setUpdateDatetime(new Date());
			clientBankingInformation = this.clientBankingInformationDao.saveOrUpdateClientBankingInformation(clientBankingInformation);
			BeanUtils.copyProperties(clientBankingInformation, clientBankingInformationDto);
			return clientBankingInformationDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public Integer clientACHDebitUpdate(Integer clientId, Integer isACHDebitConsolidateToOneTransaction, Integer isACHDebitSpecialRequirements, String achDebitNotes) {
		logger.info("ClientBankingInformationServiceImpl -> clientACHDebitUpdate");
		try {
			return clientBankingInformationDao.clientACHDebitUpdate(clientId, isACHDebitConsolidateToOneTransaction, isACHDebitSpecialRequirements, achDebitNotes);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}		
	}

	public void setClientBankingInformationDao(ClientBankingInformationDao clientBankingInformationDao) {
		this.clientBankingInformationDao = clientBankingInformationDao;
	}

}
