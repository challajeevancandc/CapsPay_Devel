package com.capspay.service.client.impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.client.ClientRebatesDao;
import com.capspay.dto.client.ClientRebatesDto;
import com.capspay.model.client.ClientRebates;
import com.capspay.service.client.ClientRebatesService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;

@Service(value = "clientRebatesService")
@Transactional
public class ClientRebatesServiceImpl extends ConcurrencyControllServiceUtility implements ClientRebatesService {

	private static final Logger logger = LoggerFactory.getLogger(ClientRebatesServiceImpl.class);
	
	@Autowired
	ClientRebatesDao clientRebatesDao;
	
	@Override
	public List<ClientRebatesDto> getClientRebatesList(Integer clientId) throws Exception {
		logger.info("ClientRebatesServiceImpl -> getClientRebatesList");
		try {
			return clientRebatesDao.getClientRebatesList(clientId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public ClientRebatesDto saveOrUpdateClientRebates(ClientRebatesDto clientRebatesDto) throws Exception {
		logger.info("ClientRebatesServiceImpl -> saveOrUpdateClientRebates");
		try {
			ClientRebates clientRebates = new ClientRebates();
			//Concurrency control
			if (clientRebatesDto.getClientRebatesId() != null && clientRebatesDto.getClientRebatesId() > 0) {
				clientRebates = getEntityById(ClientRebates.class, clientRebatesDto.getClientRebatesId());
				checkConcurrencyControl(clientRebates.getUpdateCount(), clientRebatesDto.getUpdateCount());
			}
			BeanUtils.copyProperties(clientRebatesDto, clientRebates);
			if (clientRebates.getClientRebatesId() == null || clientRebates.getClientRebatesId() < 1) {
				clientRebates.setClientRebatesId(null);
				clientRebates.setUpdateCount(0);
			} else {
				clientRebates.setUpdateCount(clientRebatesDto.getUpdateCount() + 1);
			}
			clientRebates.setUpdateDatetime(new Date());
			clientRebates = clientRebatesDao.saveOrUpdateClientRebates(clientRebates);
			BeanUtils.copyProperties(clientRebates, clientRebatesDto);
			return clientRebatesDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setClientRebatesDao(ClientRebatesDao clientRebatesDao) {
		this.clientRebatesDao = clientRebatesDao;
	}
	
}
