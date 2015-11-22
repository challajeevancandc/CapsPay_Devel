package com.capspay.service.client.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.client.ClientTruckLoadingDateDao;
import com.capspay.dto.client.ClientTruckLoadingDateDto;
import com.capspay.model.client.ClientTruckLoadingDate;
import com.capspay.service.client.ClientTruckLoadingDateService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;

/**
 * This service class performs CRUD operation for the
 * cl_client_venue_load_date(ClientTruckLoadingDate) table
 * 
 * @author svangara
 * 
 */

@Service(value = "clientTruckLoadingDateService")
@Transactional
public class ClientTruckLoadingDateServiceImpl extends ConcurrencyControllServiceUtility implements ClientTruckLoadingDateService {

	private static final Logger logger = LoggerFactory.getLogger(ClientTruckLoadingDateServiceImpl.class);

	@Autowired
	ClientTruckLoadingDateDao clientTruckLoadingDateDao;

	/**
	 * get all Client Truck Loading Date values from database and assign it to list of
	 * ClientTruckLoadingDate dtos.
	 */
	@Override
	public List<ClientTruckLoadingDateDto> getClientTruckLoadingDateList(Long clientId, Integer yearKey) throws Exception {
		logger.info("ClientTruckLoadingDateServiceImpl -> getClientTruckLoadingDateList");
		try {
			List<ClientTruckLoadingDate> clientTruckLoadingDateList = clientTruckLoadingDateDao.getClientTruckLoadingDateList(clientId, yearKey);
			List<ClientTruckLoadingDateDto> result = new ArrayList<ClientTruckLoadingDateDto>();
			for (ClientTruckLoadingDate clientTruckLoadingDate : clientTruckLoadingDateList) {
				ClientTruckLoadingDateDto clientTruckLoadingDateDto = new ClientTruckLoadingDateDto();
				BeanUtils.copyProperties(clientTruckLoadingDate, clientTruckLoadingDateDto);
				result.add(clientTruckLoadingDateDto);
			}
			return result;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	/**
	 * adding/updating setup Client Truck Loading Date values to database.
	 */
	@Override
	public ClientTruckLoadingDateDto saveOrUpdateClientTruckLoadingDate(ClientTruckLoadingDateDto clientTruckLoadingDateDto) throws Exception {
		logger.info("ClientTruckLoadingDateServiceImpl -> saveOrUpdateClientTruckLoadingDate");
		try {
			ClientTruckLoadingDate clientTruckLoadingDate = new ClientTruckLoadingDate();
			if (clientTruckLoadingDateDto.getClientTruckLoadingDateId() != null && clientTruckLoadingDateDto.getClientTruckLoadingDateId() > 0) {
				clientTruckLoadingDate = getEntityById(ClientTruckLoadingDate.class,clientTruckLoadingDateDto.getClientTruckLoadingDateId());
				checkConcurrencyControl(clientTruckLoadingDate.getUpdateCount(),clientTruckLoadingDateDto.getUpdateCount());
			}
			BeanUtils.copyProperties(clientTruckLoadingDateDto, clientTruckLoadingDate);
			if (clientTruckLoadingDate.getClientTruckLoadingDateId() == null || clientTruckLoadingDate.getClientTruckLoadingDateId() <= 0) {
				clientTruckLoadingDate.setClientTruckLoadingDateId(null);
				clientTruckLoadingDate.setUpdateCount(0);
			} else {
				clientTruckLoadingDate.setUpdateCount(clientTruckLoadingDateDto.getUpdateCount() + 1);
			}
			clientTruckLoadingDate.setUpdateDatetime(new Date());
			clientTruckLoadingDate = this.clientTruckLoadingDateDao.saveOrUpdateClientTruckLoadingDate(clientTruckLoadingDate);
			BeanUtils.copyProperties(clientTruckLoadingDate, clientTruckLoadingDateDto);
			return clientTruckLoadingDateDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	public void setClientTruckLoadingDateDao(ClientTruckLoadingDateDao clientTruckLoadingDateDao) {
		this.clientTruckLoadingDateDao = clientTruckLoadingDateDao;
	}
	
}
