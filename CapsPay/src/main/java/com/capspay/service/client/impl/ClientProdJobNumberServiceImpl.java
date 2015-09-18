package com.capspay.service.client.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.client.ClientProdJobNumberDao;
import com.capspay.dto.client.ClientProdJobNumberDto;
import com.capspay.model.client.ClientProdJobNumber;
import com.capspay.service.client.ClientProdJobNumberService;
/**
 * This service class performs CRUD operation for the cl_client_prod_job_num(client
 * clientProdJobNum) table
 * 
 * @author pdevi
 * 
 */
@Service(value = "clientProdJobNumberService")
@Transactional
public class ClientProdJobNumberServiceImpl implements ClientProdJobNumberService{

	private static final Logger logger = LoggerFactory.getLogger(ClientProdJobNumberServiceImpl.class);

	@Autowired
	ClientProdJobNumberDao clientProdJobNumberDao;

	/**
	 * get all ClientProdJobNumber values from database and assign it to list of
	 * ClientProdJobNumber dtos.
	 */
	@Override
	public List<ClientProdJobNumberDto> getClientProdJobNumberList(final Long clientId) {
		List<ClientProdJobNumber> ClientProdJobNumberList = clientProdJobNumberDao.getClientProdJobNumberList(clientId);
		logger.info("ClientProdJobNumberServiceImpl -> getClientProdJobNumberList");
		List<ClientProdJobNumberDto> result = new ArrayList<ClientProdJobNumberDto>();
		for (ClientProdJobNumber ClientProdJobNumber : ClientProdJobNumberList) {
			ClientProdJobNumberDto ClientProdJobNumberDto = new ClientProdJobNumberDto();
			BeanUtils.copyProperties(ClientProdJobNumber, ClientProdJobNumberDto);
			result.add(ClientProdJobNumberDto);
		}
		return result;
	}

	/**
	 * adding/updating  ClientProdJobNumber values to database.
	 */

	@Override
	public ClientProdJobNumberDto saveOrUpdateClientProdJobNumber(ClientProdJobNumberDto ClientProdJobNumberDto) {
		ClientProdJobNumber ClientProdJobNumber = new ClientProdJobNumber();
		BeanUtils.copyProperties(ClientProdJobNumberDto, ClientProdJobNumber);
		if (ClientProdJobNumber.getClientProductionJobNumberId() == null || ClientProdJobNumber.getClientProductionJobNumberId() < 1) {
			ClientProdJobNumber.setClientProductionJobNumberId(null);
			ClientProdJobNumber.setUpdateCount(0);
			ClientProdJobNumber.setCreateDatetime(new Date());
		}
		else{
			ClientProdJobNumber.setUpdateCount(ClientProdJobNumberDto.getUpdateCount()+1);
		}
		ClientProdJobNumber.setUpdateDatetime(new Date());
		ClientProdJobNumber = this.clientProdJobNumberDao.saveOrUpdateClientProdJobNumber(ClientProdJobNumber);
		logger.info("ClientProdJobNumberServiceImpl -> saveOrUpdateClientProdJobNumber");
		BeanUtils.copyProperties(ClientProdJobNumber, ClientProdJobNumberDto);
		return ClientProdJobNumberDto;
	}

	public void setClientProdJobNumberDao(ClientProdJobNumberDao clientProdJobNumberDao) {
		this.clientProdJobNumberDao = clientProdJobNumberDao;
	}

	
	
}
