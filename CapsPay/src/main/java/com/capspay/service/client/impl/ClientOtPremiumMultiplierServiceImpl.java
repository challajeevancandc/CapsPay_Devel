package com.capspay.service.client.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.BeansException;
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
 * 
 */

@Service(value = "clientOtPremiumMultiplierService")
@Transactional
public class ClientOtPremiumMultiplierServiceImpl extends ConcurrencyControllServiceUtility implements ClientOtPremiumMultiplierService {

	private static final Logger logger = LoggerFactory.getLogger(ClientOtPremiumMultiplierServiceImpl.class);

	@Autowired
	ClientOtPremiumMultiplierDao clientOtPremiumMultiplierDao;

	/**
	 * get all Client Ot Premium Multiplier values from database and assign it to list of
	 * ClientOtPremiumMultiplier dtos.
	 */
	@Override
	public List<ClientOtPremiumMultiplierDto> getClientOtPremiumMultiplierList(Long clientId, Integer otPremiumBasedOn) throws Exception {
		logger.info("ClientOtPremiumMultiplierServiceImpl -> getClientOtPremiumMultiplierList");
		try {
			List<ClientOtPremiumMultiplier> clientOtPremiumMultiplierList = clientOtPremiumMultiplierDao.getClientOtPremiumMultiplierList(clientId, otPremiumBasedOn);

			List<ClientOtPremiumMultiplierDto> result = new ArrayList<ClientOtPremiumMultiplierDto>();
			for (ClientOtPremiumMultiplier clientOtPremiumMultiplier : clientOtPremiumMultiplierList) {
				ClientOtPremiumMultiplierDto clientOtPremiumMultiplierDto = new ClientOtPremiumMultiplierDto();
				BeanUtils.copyProperties(clientOtPremiumMultiplier, clientOtPremiumMultiplierDto);
				result.add(clientOtPremiumMultiplierDto);
			}
			return result;
		} catch (BeansException e) {
			throw e;
		}
	}

	/**
	 * adding/updating setup Client Ot Premium Multiplier values to database.
	 */

	@Override
	public ClientOtPremiumMultiplierDto saveOrUpdateClientOtPremiumMultiplier(ClientOtPremiumMultiplierDto clientOtPremiumMultiplierDto) throws Exception {
		logger.info("ClientOtPremiumMultiplierServiceImpl -> saveOrUpdateClientOtPremiumMultiplier");
		try {
			ClientOtPremiumMultiplier clientOtPremiumMultiplier = new ClientOtPremiumMultiplier();
			if (clientOtPremiumMultiplierDto.getClientOtPremiumMultiplierId() != null && clientOtPremiumMultiplierDto.getClientOtPremiumMultiplierId() > 0) {
				clientOtPremiumMultiplier = getEntityById(ClientOtPremiumMultiplier.class,clientOtPremiumMultiplierDto.getClientOtPremiumMultiplierId());
				checkConcurrencyControl(clientOtPremiumMultiplier.getUpdateCount(),clientOtPremiumMultiplierDto.getUpdateCount());
			}
			BeanUtils.copyProperties(clientOtPremiumMultiplierDto, clientOtPremiumMultiplier);
			if (clientOtPremiumMultiplier.getClientOtPremiumMultiplierId() <= 0) {
				clientOtPremiumMultiplier.setClientOtPremiumMultiplierId(null);
			}
			clientOtPremiumMultiplier = this.clientOtPremiumMultiplierDao.saveOrUpdateClientOtPremiumMultiplier(clientOtPremiumMultiplier);
			BeanUtils.copyProperties(clientOtPremiumMultiplier, clientOtPremiumMultiplierDto);
			return clientOtPremiumMultiplierDto;
		} catch (BeansException e) {
			throw e;
		}
	}

	public void setClientOtPremiumMultiplierDao(ClientOtPremiumMultiplierDao clientOtPremiumMultiplierDao) {
		this.clientOtPremiumMultiplierDao = clientOtPremiumMultiplierDao;
	}
	
}
