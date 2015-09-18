package com.capspay.service.client.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.client.ClientTruckLoadingDateDao;
import com.capspay.dto.client.ClientTruckLoadingDateDto;
import com.capspay.model.client.ClientTruckLoadingDate;
import com.capspay.service.client.ClientTruckLoadingDateService;

/**
 * This service class performs CRUD operation for the
 * cl_client_venue_load_date(ClientTruckLoadingDate) table
 * 
 * @author svangara
 * 
 */

@Service(value = "clientTruckLoadingDateService")
@Transactional
public class ClientTruckLoadingDateServiceImpl implements ClientTruckLoadingDateService {

	private static final Logger logger = LoggerFactory.getLogger(ClientTruckLoadingDateServiceImpl.class);

	@Autowired
	ClientTruckLoadingDateDao clientTruckLoadingDateDao;

	/**
	 * get all Client Truck Loading Date values from database and assign it to list of
	 * ClientTruckLoadingDate dtos.
	 */
	@Override
	public List<ClientTruckLoadingDateDto> getClientTruckLoadingDateList(Long clientId, Integer yearKey) {
		List<ClientTruckLoadingDate> clientTruckLoadingDateList = clientTruckLoadingDateDao.getClientTruckLoadingDateList(clientId, yearKey);
		logger.info("ClientTruckLoadingDateServiceImpl -> saveOrUpdateClientTruckLoadingDate");
		List<ClientTruckLoadingDateDto> result = new ArrayList<ClientTruckLoadingDateDto>();
		for (ClientTruckLoadingDate clientTruckLoadingDate : clientTruckLoadingDateList) {
			ClientTruckLoadingDateDto clientTruckLoadingDateDto = new ClientTruckLoadingDateDto();
			BeanUtils.copyProperties(clientTruckLoadingDate, clientTruckLoadingDateDto);
			result.add(clientTruckLoadingDateDto);
		}
		return result;
	}

	/**
	 * adding/updating setup Client Truck Loading Date values to database.
	 */

	@Override
	public ClientTruckLoadingDateDto saveOrUpdateClientTruckLoadingDate(ClientTruckLoadingDateDto clientTruckLoadingDateDto) {
		ClientTruckLoadingDate clientTruckLoadingDate = new ClientTruckLoadingDate();
		BeanUtils.copyProperties(clientTruckLoadingDateDto, clientTruckLoadingDate);
		if (clientTruckLoadingDate.getClientTruckLoadingDateId() <= 0) {
			clientTruckLoadingDate.setClientTruckLoadingDateId(null);
		}
		clientTruckLoadingDate = this.clientTruckLoadingDateDao.saveOrUpdateClientTruckLoadingDate(clientTruckLoadingDate);
		logger.info("ClientTruckLoadingDateServiceImpl -> saveOrUpdateClientTruckLoadingDate");
		BeanUtils.copyProperties(clientTruckLoadingDate, clientTruckLoadingDateDto);
		return clientTruckLoadingDateDto;
	}

	public void setClientTruckLoadingDateDao(ClientTruckLoadingDateDao clientTruckLoadingDateDao) {
		this.clientTruckLoadingDateDao = clientTruckLoadingDateDao;
	}
	
}
