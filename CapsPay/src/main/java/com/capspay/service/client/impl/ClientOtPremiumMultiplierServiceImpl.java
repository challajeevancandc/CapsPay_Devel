package com.capspay.service.client.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.client.ClientOtPremiumMultiplierDao;
import com.capspay.dto.client.ClientOtPremiumMultiplierDto;
import com.capspay.model.client.ClientOtPremiumMultiplier;
import com.capspay.service.client.ClientOtPremiumMultiplierService;

/**
 * This service class performs CRUD operation for the
 * cl_client_ot_prem_mult(ClientOtPremiumMultiplier) table
 * 
 * @author svangara
 * 
 */

@Service(value = "clientOtPremiumMultiplierService")
@Transactional
public class ClientOtPremiumMultiplierServiceImpl implements ClientOtPremiumMultiplierService {

	private static final Logger logger = LoggerFactory.getLogger(ClientOtPremiumMultiplierServiceImpl.class);

	@Autowired
	ClientOtPremiumMultiplierDao clientOtPremiumMultiplierDao;

	/**
	 * get all Client Ot Premium Multiplier values from database and assign it to list of
	 * ClientOtPremiumMultiplier dtos.
	 */
	@Override
	public List<ClientOtPremiumMultiplierDto> getClientOtPremiumMultiplierList(Long clientId, Integer otPremiumBasedOn) {
		List<ClientOtPremiumMultiplier> clientOtPremiumMultiplierList = clientOtPremiumMultiplierDao.getClientOtPremiumMultiplierList(clientId, otPremiumBasedOn);
		logger.info("ClientOtPremiumMultiplierServiceImpl -> getClientOtPremiumMultiplierList");
		List<ClientOtPremiumMultiplierDto> result = new ArrayList<ClientOtPremiumMultiplierDto>();
		for (ClientOtPremiumMultiplier clientOtPremiumMultiplier : clientOtPremiumMultiplierList) {
			ClientOtPremiumMultiplierDto clientOtPremiumMultiplierDto = new ClientOtPremiumMultiplierDto();
			BeanUtils.copyProperties(clientOtPremiumMultiplier, clientOtPremiumMultiplierDto);
			result.add(clientOtPremiumMultiplierDto);
		}
		return result;
	}

	/**
	 * adding/updating setup Client Ot Premium Multiplier values to database.
	 */

	@Override
	public ClientOtPremiumMultiplierDto saveOrUpdateClientOtPremiumMultiplier(ClientOtPremiumMultiplierDto clientOtPremiumMultiplierDto) {
		ClientOtPremiumMultiplier clientOtPremiumMultiplier = new ClientOtPremiumMultiplier();
		BeanUtils.copyProperties(clientOtPremiumMultiplierDto, clientOtPremiumMultiplier);
		if (clientOtPremiumMultiplier.getClientOtPremiumMultiplierId() <= 0) {
			clientOtPremiumMultiplier.setClientOtPremiumMultiplierId(null);
		}
		clientOtPremiumMultiplier = this.clientOtPremiumMultiplierDao.saveOrUpdateClientOtPremiumMultiplier(clientOtPremiumMultiplier);
		logger.info("ClientOtPremiumMultiplierServiceImpl -> saveOrUpdateClientOtPremiumMultiplier");
		BeanUtils.copyProperties(clientOtPremiumMultiplier, clientOtPremiumMultiplierDto);
		return clientOtPremiumMultiplierDto;
	}

	public void setClientOtPremiumMultiplierDao(ClientOtPremiumMultiplierDao clientOtPremiumMultiplierDao) {
		this.clientOtPremiumMultiplierDao = clientOtPremiumMultiplierDao;
	}
	
}
