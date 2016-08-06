package com.capspay.service.client.impl;

import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.client.ClientOtPremiumMultiplierDao;
import com.capspay.dto.client.ClientOtPremiumMultiplierDto;
import com.capspay.model.client.ClientOtPremiumMultiplier;
import com.capspay.service.client.ClientOtPremiumMultiplierService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;

/**
 * This service class performs CRUD operation for the
 * cl_client_ot_prem_mult(ClientOtPremiumMultiplier) table
 * 
 * @author svangara
 */
@Service(value = "clientOtPremiumMultiplierService")
@Transactional
public class ClientOtPremiumMultiplierServiceImpl extends ConcurrencyControllServiceUtility implements ClientOtPremiumMultiplierService {

	private static final Logger logger = LoggerFactory.getLogger(ClientOtPremiumMultiplierServiceImpl.class);

	@Autowired
	ClientOtPremiumMultiplierDao clientOtPremiumMultiplierDao;

	@Override
	public List<ClientOtPremiumMultiplierDto> getClientOtPremiumMultiplierList(final Integer clientId, final Integer otPremiumBasedOn) throws Exception {
		logger.info("ClientOtPremiumMultiplierServiceImpl -> getClientOtPremiumMultiplierList");
		try {
			return clientOtPremiumMultiplierDao.getClientOtPremiumMultiplierList(clientId, otPremiumBasedOn);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public ClientOtPremiumMultiplierDto saveOrUpdateClientOtPremiumMultiplier(ClientOtPremiumMultiplierDto clientOtPremiumMultiplierDto) throws Exception {
		logger.info("ClientOtPremiumMultiplierServiceImpl -> saveOrUpdateClientOtPremiumMultiplier");
		try {
			ClientOtPremiumMultiplier clientOtPremiumMultiplier = new ClientOtPremiumMultiplier();
			//Concurrency Control
			if (clientOtPremiumMultiplierDto.getClientOtPremiumMultiplierId() != null && clientOtPremiumMultiplierDto.getClientOtPremiumMultiplierId() > 0) {
				clientOtPremiumMultiplier = getEntityById(ClientOtPremiumMultiplier.class, clientOtPremiumMultiplierDto.getClientOtPremiumMultiplierId());
				checkConcurrencyControl(clientOtPremiumMultiplier.getUpdateCount(), clientOtPremiumMultiplierDto.getUpdateCount());
			}
			BeanUtils.copyProperties(clientOtPremiumMultiplierDto, clientOtPremiumMultiplier);
			//Save/Update
			if (clientOtPremiumMultiplier.getClientOtPremiumMultiplierId() == null || clientOtPremiumMultiplier.getClientOtPremiumMultiplierId() <= 0) {
				clientOtPremiumMultiplier.setClientOtPremiumMultiplierId(null);
				clientOtPremiumMultiplier.setUpdateCount(0);
			} else {
				clientOtPremiumMultiplier.setUpdateCount(clientOtPremiumMultiplierDto.getUpdateCount() + 1);
			}
			clientOtPremiumMultiplier.setUpdateDatetime(new Date());
			clientOtPremiumMultiplier.setClientId(clientOtPremiumMultiplier.getClientId() == null || clientOtPremiumMultiplier.getClientId() == 0 ? null : clientOtPremiumMultiplier.getClientId());
			clientOtPremiumMultiplier = this.clientOtPremiumMultiplierDao.saveOrUpdateClientOtPremiumMultiplier(clientOtPremiumMultiplier);
			BeanUtils.copyProperties(clientOtPremiumMultiplier, clientOtPremiumMultiplierDto);
			return clientOtPremiumMultiplierDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	public void setClientOtPremiumMultiplierDao(ClientOtPremiumMultiplierDao clientOtPremiumMultiplierDao) {
		this.clientOtPremiumMultiplierDao = clientOtPremiumMultiplierDao;
	}

}
