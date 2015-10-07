package com.capspay.service.client.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.client.ClientFeesDao;
import com.capspay.dto.client.ClientFeesDto;
import com.capspay.service.client.ClientFeesService;

@Service(value = "clientFeesService")
@Transactional
public class ClientFeesServiceImpl implements ClientFeesService {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientFeesServiceImpl.class);
	
	@Autowired
	ClientFeesDao clientFeesDao;
	
	/**
	 * gets all Client Fees list of client section(admin)
	 */
	@Override
	public List<ClientFeesDto> getClientFeesList(final Long clientId) {
		List<ClientFeesDto> clientFeesDtoList = new ArrayList<ClientFeesDto>();
		logger.info("ClientFeesServiceImpl -> getClientFeesList");
		return clientFeesDtoList;
	}
	
	
	/**
	 * For adding/Updating/Deleting Client Fees
	 * 
	 */
	@Override
	public ClientFeesDto saveOrUpdateClientFees(ClientFeesDto clientFeesDto) {
		return null;
	}

	
	
	
	
	

	
}
